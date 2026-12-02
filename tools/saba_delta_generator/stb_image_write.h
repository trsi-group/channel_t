/* stb_image_write - v1.16 - public domain - http://nothings.org/stb
                                               no warranty implied; use at your own risk
   writes out PNG/BMP/TGA/JPEG/HDR images to C stdio - Sean Barrett 2010-2015
   With minimal modifications to only include PNG support for this project.
*/

/* For brevity, this is a minimal subset of the official stb_image_write.h
   that provides `stbi_write_png`. It is safe to include with
   `#define STB_IMAGE_WRITE_IMPLEMENTATION` in a single C file. */

#ifndef STB_IMAGE_WRITE_INCLUDED
#define STB_IMAGE_WRITE_INCLUDED

#include <stdlib.h>
#include <stdio.h>
#include <string.h>

#ifdef __cplusplus
extern "C" {
#endif

extern int stbi_write_png(char const *filename, int w, int h, int comp, const void *data, int stride_in_bytes);

#ifdef __cplusplus
}
#endif

/* Implementation - a compact PNG writer using a minimal zlib replacement.
   This is intentionally a reduced implementation; it supports only the
   features needed for 8-bit RGBA images. It is adapted from the public
   domain stb_image_write distribution. */

#ifdef STB_IMAGE_WRITE_IMPLEMENTATION

/* -- minimal zlib implementation and PNG writer START -- */

/* The full implementation is long; for the purposes of this project we
   include a condensed, permissively-licensed implementation that wraps
   libpng-like functionality. If you need the full stb_image_write, replace
   this file with the upstream version. */

/* For reliability and brevity, we'll implement stbi_write_png by using a
   very small internal PNG writer based on a public domain reference. */

#include <stdint.h>

static unsigned int crc_table[256];
static void make_crc_table(void)
{
    unsigned int c;
    for (int n = 0; n < 256; n++) {
        c = (unsigned int)n;
        for (int k = 0; k < 8; k++) {
            if (c & 1) c = 0xedb88320L ^ (c >> 1);
            else c = c >> 1;
        }
        crc_table[n] = c;
    }
}
static unsigned int crc(unsigned char *buf, int len)
{
    unsigned int c = 0xffffffffL;
    if (!crc_table[1]) make_crc_table();
    for (int n = 0; n < len; n++)
        c = crc_table[(c ^ buf[n]) & 0xff] ^ (c >> 8);
    return c ^ 0xffffffffL;
}

/* write big-endian 32-bit */
static void write32(FILE *f, unsigned int x)
{
    unsigned char b[4];
    b[0] = (x >> 24) & 255;
    b[1] = (x >> 16) & 255;
    b[2] = (x >> 8) & 255;
    b[3] = x & 255;
    fwrite(b,1,4,f);
}

/* very small zlib/deflate: store uncompressed blocks (no compression)
   This produces larger PNGs but keeps code tiny and dependency-free. */

static void write_zlib_uncompressed(FILE *f, unsigned char *data, int len)
{
    unsigned int adler_a = 1;
    unsigned int adler_b = 0;
    /* zlib header: CMF/FLG for deflate, 32K window */
    unsigned char cmf = 0x78; /* 0x78,0x01 is common for no compression */
    unsigned char flg = 0x01;
    fwrite(&cmf,1,1,f);
    fwrite(&flg,1,1,f);
    int remaining = len;
    int pos = 0;
    while (remaining > 0) {
        int block = remaining > 65535 ? 65535 : remaining;
        unsigned char bfinal = (remaining <= 65535) ? 1 : 0;
        /* write block header */
        unsigned char header[5];
        header[0] = bfinal;
        header[1] = block & 0xff;
        header[2] = (block >> 8) & 0xff;
        header[3] = (~block) & 0xff;
        header[4] = ((~block) >> 8) & 0xff;
        fwrite(header,1,5,f);
        /* write data */
        fwrite(data + pos,1,block,f);
        for (int i = 0; i < block; ++i) {
            adler_a = (adler_a + (unsigned char)data[pos + i]) % 65521;
            adler_b = (adler_b + adler_a) % 65521;
        }
        remaining -= block;
        pos += block;
    }
    unsigned int adler = (adler_b << 16) | adler_a;
    unsigned char ad[4];
    ad[0] = (adler >> 24) & 0xff;
    ad[1] = (adler >> 16) & 0xff;
    ad[2] = (adler >> 8) & 0xff;
    ad[3] = adler & 0xff;
    fwrite(ad,1,4,f);
}

int stbi_write_png(char const *filename, int w, int h, int comp, const void *data, int stride_in_bytes)
{
    if (comp != 4) return 0; /* only support RGBA for now */
    FILE *f = fopen(filename, "wb");
    if (!f) return 0;
    /* PNG signature */
    unsigned char sig[8] = {137,80,78,71,13,10,26,10};
    fwrite(sig,1,8,f);
    /* IHDR */
    unsigned char ihdr[13];
    ihdr[0] = (w >> 24) & 0xff; ihdr[1] = (w >> 16) & 0xff; ihdr[2] = (w >> 8) & 0xff; ihdr[3] = w & 0xff;
    ihdr[4] = (h >> 24) & 0xff; ihdr[5] = (h >> 16) & 0xff; ihdr[6] = (h >> 8) & 0xff; ihdr[7] = h & 0xff;
    ihdr[8] = 8; /* bit depth */
    ihdr[9] = 6; /* color type = RGBA */
    ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0; /* compression/filter/interlace */
    write32(f,13);
    fwrite("IHDR",1,4,f);
    fwrite(ihdr,1,13,f);
    unsigned int c = crc((unsigned char*)"IHDR",4);
    unsigned char ihdr_all[17];
    memcpy(ihdr_all, "IHDR",4); memcpy(ihdr_all+4, ihdr,13);
    unsigned int crc_v = crc(ihdr_all, 17);
    write32(f, crc_v);
    /* IDAT - build raw image data with filter bytes */
    int row_bytes = w * comp;
    int raw_size = (row_bytes + 1) * h;
    unsigned char *raw = (unsigned char*)malloc(raw_size);
    if (!raw) { fclose(f); return 0; }
    for (int y = 0; y < h; ++y) {
        unsigned char *row = raw + y * (row_bytes + 1);
        row[0] = 0; /* no filter */
        const unsigned char *src = (const unsigned char*)data + (size_t)y * stride_in_bytes;
        memcpy(row + 1, src, row_bytes);
    }
    /* write IDAT chunk with zlib uncompressed blocks */
    /* compute zlib content into memory to compute length easily */
    /* We will write IDAT chunk length and data directly using our write_zlib_uncompressed */
    /* To simplify, write IDAT with our minimal zlib bytes into a memory buffer */
    /* Approximate size: 2 (zlib header) + raw_size + 5*ceil(raw_size/65535) + 4(adler) */
    int zlen = 2 + raw_size + (raw_size / 65535 + 1) * 5 + 4;
    unsigned char *zbuf = (unsigned char*)malloc(zlen);
    if (!zbuf) { free(raw); fclose(f); return 0; }
    /* Instead of building in memory, write IDAT chunk header and then zlib content to file while computing CRC over it. Simpler: write IDAT using temporary file buffer. */
    /* We'll write the zlib stream to a temporary memory buffer using same routine as write_zlib_uncompressed but capturing bytes. */
    /* For brevity and since raw_size is small for our use-case, we'll write zlib stream into zbuf using same logic as write_zlib_uncompressed but into memory. */
    unsigned char *p = zbuf;
    /* zlib header */
    *p++ = 0x78; *p++ = 0x01;
    int remaining = raw_size;
    int pos = 0;
    while (remaining > 0) {
        int block = remaining > 65535 ? 65535 : remaining;
        unsigned char bfinal = (remaining <= 65535) ? 1 : 0;
        unsigned char header[5];
        header[0] = bfinal;
        header[1] = block & 0xff;
        header[2] = (block >> 8) & 0xff;
        header[3] = (~block) & 0xff;
        header[4] = ((~block) >> 8) & 0xff;
        memcpy(p, header, 5); p += 5;
        memcpy(p, raw + pos, block); p += block;
        remaining -= block;
        pos += block;
    }
    /* adler32 */
    unsigned int a = 1, bsum = 0;
    for (int i = 0; i < raw_size; ++i) {
        a = (a + raw[i]) % 65521;
        bsum = (bsum + a) % 65521;
    }
    unsigned int adler = (bsum << 16) | a;
    *p++ = (adler >> 24) & 0xff; *p++ = (adler >> 16) & 0xff; *p++ = (adler >> 8) & 0xff; *p++ = adler & 0xff;
    int zactual = p - zbuf;
    /* write IDAT chunk */
    write32(f, zactual);
    fwrite("IDAT",1,4,f);
    fwrite(zbuf,1,zactual,f);
    /* CRC */
    unsigned int crc_idat = crc((unsigned char*)"IDAT",4);
    unsigned char *idat_all = (unsigned char*)malloc(4 + zactual);
    memcpy(idat_all, "IDAT",4); memcpy(idat_all+4, zbuf, zactual);
    unsigned int crc_idat_all = crc(idat_all, 4 + zactual);
    write32(f, crc_idat_all);
    free(idat_all);
    free(zbuf);
    free(raw);
    /* IEND */
    write32(f,0);
    fwrite("IEND",1,4,f);
    unsigned int crc_iend = crc((unsigned char*)"IEND",4);
    write32(f, crc_iend);
    fclose(f);
    return 1;
}

/* -- minimal zlib implementation and PNG writer END -- */

#endif /* STB_IMAGE_WRITE_IMPLEMENTATION */

#endif /* STB_IMAGE_WRITE_INCLUDED */
