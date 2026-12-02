#!/bin/bash
 
if [ -n "$1" ]; then
  CART="$1"
  ../tools/mame/channelf_dos.exe sabavdpl -cart build/"$CART".bin -r 640x480 -debug -debugscript build/debug_cmd.txt -comment_directory ./comments  -rompath ../tools/mame/roms/

else
  CART="$(basename "$(pwd)")"
  ../tools/mame/channelf_dos.exe sabavdpl -cart build/"$CART".bin -r 640x480 -debug -debugscript build/debug_cmd.txt -comment_directory ./comments  -rompath ../tools/mame/roms/

fi
 
