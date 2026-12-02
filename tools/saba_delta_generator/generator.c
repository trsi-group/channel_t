#include <inttypes.h>
#include <limits.h>
#include <stdarg.h>
#include <string.h>
#include <stdlib.h>
#include <SDL/SDL.h>
#include <SDL/SDL_image.h>
#include "generator.h"
#include "c64chars.h"

// embed tiny PNG writer (stb) to avoid extra libpng dependency
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

#define Y_SIZE 4

#define ZOOM

#ifdef ZOOM
    #define ZOOM_SIZE 4
#else
    #define ZOOM_SIZE 1
#endif

#define YCS 1
#define CHARSET_SIZE 0x1000

#define MAX(a,b) (((a) < (b)) ? (b) : (a))

static unsigned int width;
static unsigned int height;
static unsigned int pitch;
static uint32_t *pixels;
static SDL_PixelFormat *format;
static int y_pos_to_print;
static int x_pos_to_print;
static SDL_Surface *mainscreen;

int frameflag;

#define SCREEN_X_SIZE 102
#define SCREEN_Y_SIZE 58

uint8_t screen[SCREEN_X_SIZE * SCREEN_Y_SIZE];
uint8_t screen_old[SCREEN_X_SIZE * SCREEN_Y_SIZE];
uint8_t screen_palette[SCREEN_Y_SIZE];
uint8_t screen_palette_old[SCREEN_Y_SIZE];

int line = 0;

FILE *output = NULL;

/* optional: save first frame to PNG when set via --save-first-frame=filename */
static char *save_first_frame_filename = NULL;
static int saved_first_frame = 0;

// extern variable defined in effect4.c to control single-step behavior
extern int single_step_mode;

void calc_delta()
{
    for(int j=0; j < screen_y_size; ++j)
    {
        if (screen_palette_old[j] != screen_palette[j])
        {
            if (color_only_upper)
            {
                printf("    .byte $%02x + %d*$20 + %d  ;   %d\n",  j+2, screen_palette[j], frameflag, line);
                fprintf(output,
                       "    .byte $%02x + %d*$20 + %d  ;   %d\n",  j+2, screen_palette[j], frameflag, line);
            }
            else
            {
                printf("    .byte $%02x, $%02x + %d*$40  ;   %d\n",  125 | frameflag, j+4, screen_palette[j], line);
                fprintf(output,
                       "    .byte $%02x, $%02x + %d*$40  ;   %d\n",  125 | frameflag, j+4, screen_palette[j], line);
            }
            ++line;
            frameflag = 0;              
        }
        for(int i=0; i < screen_x_size; ++i)
        {
            int offset = i + SCREEN_X_SIZE * j;
            if (screen_old[offset] != screen[offset])
            {
                printf("    .byte $%02x, $%02x + %d*$40  ;   %d\n",  (i+4) | frameflag, j+4, screen[offset], line);
                fprintf(output,
                       "    .byte $%02x, $%02x + %d*$40  ;   %d\n",  (i+4) | frameflag, j+4, screen[offset], line);
                ++line;
                frameflag = 0;              
            }
        }
    }
}

typedef struct _boxes {
	int x;
	int y;
	int x2;
	int y2;
	int clash;
	struct _boxes *next;
} Boxes;

static Boxes *clashes = NULL;

#define KILL { char *a = NULL; *a = 0; }

#define INDEX_BACKGROUND_GREY  3
#define INDEX_BACKGROUND_BLACK  1
#define INDEX_BACKGROUND_GREEN  2
#define INDEX_BACKGROUND_BLUE  3
#define INDEX_FOREGROUND_WHITE  4
#define INDEX_FOREGROUND_RED  5
#define INDEX_FOREGROUND_GREEN  6
#define INDEX_FOREGROUND_BLUE  7

#define INDEX_FOREGROUND_START  4

static uint8_t palette_data[9][3] = {
	{0xe0,  0xe0,  0xe0},   // background = %11 light grey
	{0x10,  0x10,  0x10},   // background = %11 black
	{0x91,  0xff,  0xa6},   // background = %11 light green
	{0xce,  0xd0,  0xff},   // background = %11 light blue

	{0xfc,  0xfc,  0xfc},   // forground = %00, %01 or %10 white
	{0x02,  0xcc,  0x5d},   // forground = %01  green
	{0xff,  0x31,  0x53},   // forground = %00  red
	{0x4b,  0x3f,  0xf3},   // forground = %10  blue
	{255,  0,255}
};

static uint8_t palette_for_picture[4] = {
    0x40,               // lightgrey
    0xc0,               // black
    0x00,               // light green
    0x80                // light blue
};

static const char *text_for_palette[4] = {
    "light grey",
    "black",
    "light green",
    "light blue"
};

static void set_pixel_rgb(SDL_Surface *pic, int x, int y, unsigned char r, unsigned char g, unsigned char b)
{
	uint32_t data;
	uint32_t *pointer;
	if ((x < 0) || x >= pic->w) {
		return;
	}
	if ((y < 0) || y >= pic->h) {
		return;
	}
	data = ((uint32_t)r) << pic->format->Rshift;
	data |= ((uint32_t)g) << pic->format->Gshift;
	data |= ((uint32_t)b) << pic->format->Bshift;
	pointer = (uint32_t *)(((char *)pic->pixels) + y*pic->pitch) + x;
	*pointer = data;
}

static void set_pixel_rgb_4x4(SDL_Surface *pic, int x, int y, unsigned char r, unsigned char g, unsigned char b)
{
        int i,j;
        for(i=0; i < 4; ++i)
        {
            for(j=0; j < 4; ++j)
            {
	        set_pixel_rgb(pic, x*4+i, y*4+j, r,g,b);
            }
        }    
}

static void print_char(SDL_Surface *pic, unsigned char ch)
{
	int i;
	int j;
	unsigned char c;
	unsigned char *ptr = charset_c64 + ((int)ch)*8;
	for(j=0; j < 8; ++j) {
		c = *ptr++;
		for(i=0; i < 8; ++i) {
			if (c & 0x80) {
				set_pixel_rgb(pic, x_pos_to_print+i,
					y_pos_to_print+j*2, 0xff, 0xff, 0xff);
			#if Y_SIZE > 1
				set_pixel_rgb(pic, x_pos_to_print+i,
					y_pos_to_print+j*2+1, 0xff, 0xff, 0xff);
			#endif
			}
			c <<=1;
		}
	}
	x_pos_to_print += 8;
}

static void gprintf(const char *format, ...)
{
	int i;
	char str[256];
	char c;
	va_list ap;
	va_start(ap, format);
	vsnprintf(str, 256, format, ap);
	va_end(ap);
	for(i=0; i < 256; ++i) {
		c = str[i];
		if (!c) {
			break;
		}
		if (c >= 'a' && c <= 'z') {
			c-= 'a'-1;
		} else  if (c == '\n') {
			continue;
		} else if (c == '@') {
			c = 0;
		}
		print_char(mainscreen, c); 
	}
	x_pos_to_print = 8;
	y_pos_to_print += 8*2;
}


static Uint32 timer_callback(Uint32 interval, void *param)
{
	SDL_Event event;
	SDL_UserEvent userevent;
	userevent.type = SDL_USEREVENT;
	userevent.code = 0;
	userevent.data1 = NULL;
	userevent.data2 = NULL;
	event.type = SDL_USEREVENT;
	event.user = userevent;
	SDL_PushEvent(&event);
	return (interval);
}

static int get_color_index(uint8_t pixel, uint8_t palette)
{
    int color_index;
    switch(pixel)
    {
        case 0x3:
            switch (palette)
            {
                case 0x0:
                    color_index = 2;
                    break;
                case 0x1:
                    color_index = 0;
                    break;
                case 0x2:
                    color_index = 3;
                    break;
                default:
                    color_index = 1;
                    break;
            }
            break;                    
        case 0x0:
            switch (palette)
            {
                case 0x3:
                    color_index = 4;
                    break;
                default:
                    color_index = 5;
                    break;
            }
            break;
        case 0x1:
            switch (palette)
            {
                case 0x3:
                    color_index = 4;
                    break;
                default:
                    color_index = 6;
                    break;
            }
            break;
        case 0x2:
            switch (palette)
            {
                case 0x3:
                    color_index = 4;
                    break;
                default:
                    color_index = 7;
                    break;
            }
            break;
    }
    return color_index;
}

static void repaint(void)
{
    SDL_LockSurface(mainscreen);
    for(int j=0; j < SCREEN_Y_SIZE; ++j)
    {
        uint8_t palette = screen_palette[j];
        int color_index;
        for(int i=0; i < SCREEN_X_SIZE; ++i)
        {
            uint8_t pixel = screen[j * SCREEN_X_SIZE + i];
            color_index = get_color_index(pixel, palette);
        	set_pixel_rgb_4x4(mainscreen, i, j, 
	            palette_data[color_index][0],
		    palette_data[color_index][1],
		    palette_data[color_index][2]);
        }
    }
    SDL_UnlockSurface(mainscreen);
    SDL_Flip(mainscreen);
}

void set_pixel(int x, int y, int color)
{
    if ((x < 0) || (x >= SCREEN_X_SIZE))
    {
        return;
    }
    if ((y < 0) || (y >= SCREEN_Y_SIZE))
    {
        return;
    }
    screen[y * SCREEN_X_SIZE + x] = color;
}

static int save_surface_png(SDL_Surface *surf, const char *filename)
{
    int w = surf->w;
    int h = surf->h;
    /* target logical size dividing by ZOOM_SIZE so result becomes SCREEN_X_SIZE x SCREEN_Y_SIZE */
    int out_w = w / ZOOM_SIZE;
    int out_h = h / ZOOM_SIZE;
    if (out_w <= 0 || out_h <= 0) return -1;
    uint8_t *data = (uint8_t*)malloc(out_w * out_h * 4);
    if (!data) return -1;
    for (int oy = 0; oy < out_h; ++oy) {
        for (int ox = 0; ox < out_w; ++ox) {
            /* sample center pixel of the zoom block */
            int src_x = ox * ZOOM_SIZE + (ZOOM_SIZE / 2);
            int src_y = oy * ZOOM_SIZE + (ZOOM_SIZE / 2);
            if (src_x < 0) src_x = 0;
            if (src_x >= w) src_x = w - 1;
            if (src_y < 0) src_y = 0;
            if (src_y >= h) src_y = h - 1;
            uint32_t *pixels_row = (uint32_t*)(((char*)surf->pixels) + src_y * surf->pitch);
            uint32_t p = pixels_row[src_x];
            uint8_t r, g, b, a;
            SDL_GetRGBA(p, surf->format, &r, &g, &b, &a);
            int idx = (oy * out_w + ox) * 4;
            data[idx + 0] = r;
            data[idx + 1] = g;
            data[idx + 2] = b;
            data[idx + 3] = a ? a : 255;
        }
    }
    int res = stbi_write_png(filename, out_w, out_h, 4, data, out_w * 4);
    free(data);
    return res == 1 ? 0 : -1;
}

void set_background(int y, int color)
{
    if ((y < 0) || (y >= SCREEN_Y_SIZE))
    {
        return;
    }
    screen_palette[y] = color;
}

int main(int argc, char **argv)
{
        char *level_filename = "level.asm";
	SDL_Surface *pic, *pic2;
	FILE *f;
	int blt_format = 0;
    bool generate = true;


        // Parse command-line options controlling single-step mode
        for (int i = 1; i < argc; ++i)
        {
            if (strcmp(argv[i], "--single-step") == 0)
            {
                single_step_mode = 1;
            }
            else if (strncmp(argv[i], "--save-first-frame=", 19) == 0)
            {
                save_first_frame_filename = argv[i] + 19;
                generate = false;  // disable generation when saving first frame, start at second frame
            }
        }
	
	SDL_Init(SDL_INIT_VIDEO | SDL_INIT_TIMER);
	mainscreen = SDL_SetVideoMode(SCREEN_X_SIZE*4,SCREEN_Y_SIZE*4, 32, 
			SDL_DOUBLEBUF | SDL_HWSURFACE);
	SDL_AddTimer(50, timer_callback, NULL);
        memset(screen_palette, bg_color_at_start, sizeof(screen_palette));
        memset(screen, bg_pixel_at_start, sizeof(screen));
	repaint();
	if (argc >= 7 ) {
		SDL_Quit();
		return 0;
	}
        output = fopen(filename, "w");
        int framenumber = update_frame(return_last());
	for (;;) {
		SDL_Event event;
		if (SDL_WaitEvent(&event)) {
			if (event.type == SDL_QUIT || event.type == SDL_KEYDOWN) {
				exit(0);
			}
			if (event.type == SDL_USEREVENT) {
                int old_frame_number = framenumber;
                memcpy(screen_old, screen, sizeof(screen));
                memcpy(screen_palette_old, screen_palette, sizeof(screen_palette));
                framenumber = update_frame(framenumber);
                if (generate)
                {
                    printf("    ; frame %d\n", old_frame_number);
                    fprintf(output,
                            "    ; frame %d\n", old_frame_number);
                    frameflag = 0x80;
                    calc_delta();
                }
                if (framenumber < old_frame_number)
                {
                    generate = false;
                    if (output)
                    {
                        fprintf(output,"    .byte $ff\n");
                        fclose(output);
                        output = NULL;
                    }
                }
                repaint();
                /* if requested, save the first rendered frame as PNG */
                if (save_first_frame_filename && !saved_first_frame) {
                    if (save_surface_png(mainscreen, save_first_frame_filename) == 0) {
                        printf("Saved first frame to %s\n", save_first_frame_filename);
                    } else {
                        fprintf(stderr, "Failed to save first frame to %s\n", save_first_frame_filename);
                    }
                    saved_first_frame = 1;
                    generate = true;  // start generation after saving first frame
                }
			}
		}
	}
	SDL_Quit();
	return 0;
}
