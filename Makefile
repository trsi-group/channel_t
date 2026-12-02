# Makefile to build out.rom from test1.asm using f8tool
OUT = build/trsi.bin
ASM = channelt.asm
ASM_INC=include/*.inc
F8TOOL = ../tools/f8tool/f8tool
DASM = dasm 
MAME = ./tools/mame/channelf -rompath ./tools/mame/roms
PYTHON = python3
SINEGEN = build/sinegen
SINTAB = build/sintab.asm
SINCOSTAB = build/sincostab.asm
BUILD_TOOL_DIR = build/tools
XMODEM_UPLOAD = $(BUILD_TOOL_DIR)/xmodem_upload/xmodem_upload
INCPATH = -Iinclude -Ibuild $(addprefix -I,$(DIRS))
# add all the subdirectories with parts here 
DIRS = bareffect pirate credits endpart starfield music cycle intro werner tunnel halloween cube invaders
DIR_ASM = $(foreach d,$(DIRS),$(wildcard $(d)/*.asm))
GFX_ASM = ./pirate/logo_pirate1.asm ./pirate/logo_pirate2.asm ./pirate/logo_pirate3.asm \
	./credits/logo_credits1.asm ./credits/logo_credits2.asm ./credits/logo_credits3.asm \
	./credits/logo_credits4.asm ./credits/logo_credits5.asm ./credits/logo_credits6.asm \
	./endpart/logo_endpart.asm ./intro/logo_intro.asm ./intro/logo_intro2.asm ./werner/werner_bg.asm \
	./cube/cube_dots.asm ./tunnel/tunnel_bg.asm \
	./halloween/logo_halloween1.asm ./halloween/logo_halloween2.asm ./halloween/logo_halloween3.asm \
	./halloween/logo_halloween4.asm ./halloween/logo_halloween5.asm ./halloween/logo_halloween6.asm \
	./halloween/logo_halloween7.asm ./logo_greetz.asm ./logo_chicken.asm \
	./cycle/logo_cycle.asm \
	./bareffect/barlogo.asm \
	./invaders/logo_invaders1.asm ./invaders/logo_invaders_alien1a.asm \
    ./invaders/logo_invaders_alien1b.asm ./invaders/logo_invaders_alien2a.asm \
	./invaders/logo_invaders_alien2b.asm ./invaders/logo_invaders_explode_green.asm \
	./invaders/logo_invaders_ship.asm ./invaders/logo_invaders_blank_green.asm ./invaders/logo_invaders_blank_grey.asm  \
	./invaders/logo_invaders_explode_grey.asm ./invaders/logo_invaders_score1.asm ./invaders/logo_invaders_score2.asm \
	./endpart/music.asm

.PHONY: all clean upload

all: $(OUT)

$(OUT): $(ASM) $(ASM_INC) $(SINTAB) $(SINCOSTAB) *.asm  $(DIR_ASM) $(GFX_ASM)
	-mkdir -p build
	-mkdir -p comments
	$(DASM) $< -o$(OUT) -I/opt/dasm/Machines/CHANNEL-F -f3 -sbuild/lab.lab -lbuild/list.lst $(INCPATH)
	$(PYTHON) ./tools/lst2cmt.py -i build/list.lst -o comments/sabavdpl.cmt -d build/debug_cmd.txt
	#$(F8TOOL) asm $< $@

go: $(OUT)
	$(MAME) sabavdpl -cart $(OUT) #-sound pulse

god: $(OUT)
	$(MAME) sabavdpl -cart $(OUT) -r 640x480 -debug -debugscript build/debug_cmd.txt -comment_directory ./comments -sound pulse

$(XMODEM_UPLOAD): tools/xmodem_upload/xmodem_upload.cpp
	cmake -S tools/xmodem_upload -B $(BUILD_TOOL_DIR)/xmodem_upload
	make -C $(BUILD_TOOL_DIR)/xmodem_upload -j$(JOBS)

upload: $(XMODEM_UPLOAD) $(OUT)
	$(XMODEM_UPLOAD) -f $(OUT) -d /dev/ttyACM0 -p "u" -b 115200

flash: $(XMODEM_UPLOAD) $(OUT)
	$(XMODEM_UPLOAD) -f $(OUT) -d /dev/ttyACM0 -p "w00\\n'TRSI CHANNEL T 2026'\\n" -b 115200

$(SINEGEN): tools/sinegen/sinegen.c
	-mkdir -p build
	gcc tools/sinegen/sinegen.c -o $(SINEGEN) -lm

$(SINTAB): $(SINEGEN)
	# Sinus von 5-25 mit 40 Schritten
	$(SINEGEN) -o build/sintab.asm -k"    .byte" -i5 -a18 -n40 -o10  -ldelaytab: > $(SINTAB)

$(SINCOSTAB): $(SINEGEN)
	# Sinus von -127 bis 127 in 256 schritten
	$(SINEGEN) -o build/sincostab.asm -k"    .byte" -i-127 -a127 -n256  -lsintab_base: > $(SINCOSTAB)

clean:
	rm -rf $(OUT) build/ comments/*.cmt
	-rm -rf logo_greetz.asm logo_chicken.asm
	@for i in $(DIRS) ; do \
		make -C $$i clean; \
	done

include tools/rules/gfx.mak
