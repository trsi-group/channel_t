SHELL := /bin/bash
# some globals
DASM = dasm 
MAME = ../tools/mame/channelf -rompath ../tools/mame/roms
PYTHON = python3
STANDALONE = 
BUILD_TOOL_DIR = ../build/tools
XMODEM_UPLOAD = $(BUILD_TOOL_DIR)/xmodem_upload/xmodem_upload

all: build/$(PROGRAM).bin

all: STANDALONE += -DSTANDALONE
go: STANDALONE += -DSTANDALONE
god: STANDALONE += -DSTANDALONE
upload: STANDALONE += -DSTANDALONE


release: build/$(PROGRAM).bin

$(XMODEM_UPLOAD): ../tools/xmodem_upload/xmodem_upload.cpp
	cmake -S ../tools/xmodem_upload -B $(BUILD_TOOL_DIR)/xmodem_upload
	make -C $(BUILD_TOOL_DIR)/xmodem_upload -j$(JOBS)


build/$(PROGRAM).bin: $(ASM) *.asm ../include/*.inc $(EXTRA_FILES)
	-mkdir -p build
	-mkdir -p comments	
	$(DASM) $< -obuild/$(PROGRAM).bin $(STANDALONE) -I../include -I/opt/dasm/Machines/CHANNEL-F -f3 -sbuild/lab.lab -lbuild/list.lst -IIbuild
	$(PYTHON) ../tools/lst2cmt.py -i build/list.lst -o comments/sabavdpl.cmt -d build/debug_cmd.txt
	#$(F8TOOL) asm $< $@

clean::
	rm -f build/$(PROGRAM).bin build/lab.lab build/list.lst comments/sabavdpl.cmt

go: build/$(PROGRAM).bin
	$(MAME) sabavdpl -cart build/$(PROGRAM).bin #-sound pulse

god: build/$(PROGRAM).bin
	$(MAME) sabavdpl -cart build/$(PROGRAM).bin -r 640x480 -debug -debugscript build/debug_cmd.txt -comment_directory ./comments -sound pulse

god_dos: build/$(PROGRAM).bin
	./tools/mame/channelf_dos.exe sabavdpl -cart build/$(PROGRAM).bin -r 640x480 -debug -debugscript build/debug_cmd.txt -comment_directory ./comments -sound pulse -rompath tools/mame/roms/


upload: $(XMODEM_UPLOAD) build/$(PROGRAM).bin
	$(XMODEM_UPLOAD) -f build/$(PROGRAM).bin -d /dev/ttyACM0 -p "u" -b 115200