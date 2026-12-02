#!/usr/bin/env python3
"""
Benson TRSI in 2025 , inspired by https://gitlab.com/trs-eric/lst2cmt

Parse a DASM .lst file and produce comments/channelf.cmt XML with <comment> entries.

- Reads "list.lst" (or path given with -i)
- For each non-zero address (address in the lst is hex) it collects all 2-digit hex bytes
        that appear on lines with that address (in appearance order) and concatenates them.
- For each address writes a <comment address="..." color="16711680" crc="...">text</comment>
        where crc is the CRC32 of the concatenated binary content (8 uppercase hex digits).
- Comments found on lines (text after the bytes) are joined with " / " for the same address.

Use it in Mame with "-comment_directory ./comments"
"""

import argparse
import logging
import os
import re
import binascii
from collections import OrderedDict
from xml.sax.saxutils import escape

logger = logging.getLogger(__name__)

bp_list = []

def parse_lst(path):
                logger.debug("Starting parse_lst(%s)", path)
                # addr -> bytearray
                data = OrderedDict()
                # addr -> list of comment strings (in order encountered)
                comments = {}
                addr_re = re.compile(r'^\s*\d+\s+([0-9A-Fa-f]{4})\b')
                token_re = re.compile(r'\S+')
                hexbyte_re = re.compile(r'^[0-9A-Fa-f]{2}$')

                with open(path, 'r', encoding='utf-8', errors='replace') as f:
                                for lineno, line in enumerate(f, start=1):
                                                m = addr_re.match(line)
                                                if not m:
                                                                logger.debug("Line %d: no address match", lineno)
                                                                continue
                                                addr_hex = m.group(1)
                                                try:
                                                                addr = int(addr_hex, 16)
                                                except ValueError:
                                                                logger.debug("Line %d: invalid hex address %r", lineno, addr_hex)
                                                                continue
                                                logger.debug("Line %d: parsed address %s -> %d", lineno, addr_hex, addr)
                                                if addr == 0:
                                                                logger.debug("Line %d: skipping address 0", lineno)
                                                                continue

                                                # iterate tokens after the address match
                                                start_pos = m.end()
                                                bytes_here = []
                                                comment_here = ''
                                                for tk_m in token_re.finditer(line, start_pos):
                                                                tok = tk_m.group(0)
                                                                if hexbyte_re.match(tok):
                                                                                bytes_here.append(tok)
                                                                                # continue scanning for further bytes
                                                                else:
                                                                                # first non-hex token -> rest of line beginning here is comment
                                                                                comment_here = line[tk_m.start():].rstrip('\n').strip()
                                                                                break

                                                if bytes_here:
                                                                ba = data.setdefault(addr, bytearray())
                                                                # append bytes in appearance order
                                                                ba.extend(binascii.unhexlify(''.join(bytes_here)))
                                                                logger.debug("Line %d: addr 0x%04X appended %d bytes", lineno, addr, len(bytes_here))
                                                                logger.debug("bytes: %r", bytes_here)
                                                # record comment if present (strip leading separators)
                                                if comment_here:
                                                                # remove leading comment markers if present (e.g., ';' or ';' preceded by spaces)
                                                                c = comment_here.lstrip()
                                                                if c.startswith(';'):
                                                                                c = c.lstrip(';').strip()
                                                                # collect
                                                                comments.setdefault(addr, []).append(c)
                                                                logger.debug("Line %d: addr 0x%04X appended comment: %r", lineno, addr, c)
                                                                # Check comment for "bpset" to add to bp_list
                                                                if 'bpset' in c.lower():
                                                                                bp_list.append(addr)
                                                                                logger.info("Line %d: addr 0x%04X added to bp_list (bpset)", lineno, addr)

                logger.info("Parsed %d addresses (with data); %d addresses with comments",
                                        len(data), len(comments))
                return data, comments

def crc32_hex(barr):
                crc = binascii.crc32(bytes(barr)) & 0xFFFFFFFF
                return '{:08X}'.format(crc)

def write_xml(outpath, data, systemname, comments, color=16711680):

                logger.info("Writing wrapped XML to %s (%d entries)", outpath, len(data))
                os.makedirs(os.path.dirname(outpath), exist_ok=True)
                with open(outpath, 'w', encoding='utf-8') as fo:
                        fo.write('<?xml version="1.0" encoding="utf-8"?>\n')
                        fo.write('<mamecommentfile version="1">\n')
                        fo.write(f'  <system name="{systemname}">\n')
                        fo.write('    <cpu tag=":maincpu">\n')
                        for addr, barr in data.items():
                                addr_dec = str(addr)
                                crc = crc32_hex(barr)
                                comm_list = comments.get(addr, [])
                                comment_text = ' / '.join([c for c in comm_list if c])
                                comment_text = comment_text.replace('&lt', '<')
                                comment_text = comment_text.replace('&gt', '>')
                                comment_text = comment_text.replace('&', ' ')
                                comment_text = escape(comment_text)
                                logger.debug("Writing wrapped entry addr=%s crc=%s bytes=%d %r comments=%d", addr_dec, crc, len(barr), barr, len(comm_list))
                                fo.write(f'        <comment address="{addr_dec}" color="{color}" crc="{crc}">\n')
                                if comment_text:

                                        fo.write(f'          {comment_text}\n')
                                fo.write('        </comment>\n')
                        fo.write('    </cpu>\n')
                        fo.write('  </system>\n')
                        fo.write('</mamecommentfile>\n')
                logger.info("Finished writing %s", outpath)


def main():
                ap = argparse.ArgumentParser(description='Generate comments/channelf.cmt from list.lst')
                ap.add_argument('-i', '--input', default='list.lst', help='input .lst file (default list.lst)')
                ap.add_argument('-o', '--output', default=os.path.join('comments','channelf.cmt'),
                                                                                help='output xml file (default comments/channelf.cmt)')
                ap.add_argument('-v', '--verbose', action='store_true', help='enable debug logging')
                ap.add_argument('-d', '--debug', default='build/debug_cmd.txt', help='debug script output file (default build/debug_cmd.txt)')
                args = ap.parse_args()

                logging.basicConfig(level=logging.DEBUG if args.verbose else logging.INFO,
                                                        format='%(levelname)s: %(message)s', force=True)

                logger.info("Input: %s, Output: %s, Verbose: %s", args.input, args.output, args.verbose)

                data, comments = parse_lst(args.input)
                systemname = os.path.splitext(os.path.basename(args.output))[0]
                write_xml(args.output, data, systemname, comments, color=16711680)
                logger.info('Wrote %s (%d comment entries)', args.output, len(data))
                if hasattr(args, 'debug'):
                    logger.info('Debug script output file: %s', args.debug)
                    with open(args.debug, 'w', encoding='utf-8') as debug_file:
                        for addr in bp_list:
                            debug_file.write(f'bpset {addr:04X}\n')
                        debug_file.write(f'bpset 0802\n')
                        debug_file.write(f'go\n')


if __name__ == '__main__':
                main()