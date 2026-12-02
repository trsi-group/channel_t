; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes



  IFCONST STANDALONE

;===========================================================================
; VES Header
;===========================================================================


;===========================================================================
; Program Entry
;===========================================================================

;---------------------------------------------------------------------------
; Cartridge Initalization unsing macros from ves.h
;---------------------------------------------------------------------------

	org	$800

cartridge.init:
	; initalize the system
	CARTRIDGE_START
	CARTRIDGE_INIT
	jmp anim_main

	include "irq.inc"
        include "register.inc"

anim_main:
	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer   
startfield_anim:
    dci starfield
    JSR animplayer_starfield
	jmp startfield_anim

  ENDIF


animplayer_starfield:
        SUBFUNC
        li $c0
        lr 0,a
        li $c0
        lr 1,a
        JSR save_clear_screen

        lis 4
        lr R7,a
animplayer_starfield_turn_loop
        dci starfield
        JSR animplayer_starfield_turn
        ds R7
        bnz animplayer_starfield_turn_loop
        RTS


animplayer_starfield_turn:
        SUBFUNC
animplayer_starfield_loop:
        lm
        ci $ff
        bz animplayer_starfield_end
        ni $ff
        bp animplayer_starfield_no_sleep
        lr 0,a
        JSR wait_for_interrupt
        lr a,0
animplayer_starfield_no_sleep:
        lr 1,a
        ni $7f
	com
        outs	4

	di
	lr a,PORT_5_COPY
	ni $c0 
	lr PORT_5_COPY,a
	lm
        lr 0,a
	com
	ni $3f					; remove sound higher-bits
	xs PORT_5_COPY					; put into shadow register
	lr PORT_5_COPY,a		
	outs	5					; place inverted coordinate for y on port 5 (bit 6, 7 not used, those are for sound)
	ei
        
        lr a,0
        ni $c0
        outs    1                           ;put color
        
        
	; transfer data to the screen memory by toggling ARM
	lis	6
	sl	4
	outs	0					; %01100000, no controller inputs, set b5 ARM to 1
	sl	1
	outs	0					; %11000000, no controller inputs, b5 ARM = 0, b7 (N/C) is set to 1

        plotwait

        lr a,1
        ai $12
        outs	4

	di
	lr a,PORT_5_COPY
	ni $c0 
	lr PORT_5_COPY,a
        lr a,0
        ai $3d
	ni $3f					; remove sound higher-bits
	xs PORT_5_COPY					; put into shadow register
	lr PORT_5_COPY,a		
	outs	5					; place inverted coordinate for y on port 5 (bit 6, 7 not used, those are for sound)
	ei
        
        lr a,0
        ni $c0
        outs    1                           ;put color
        
        
	; transfer data to the screen memory by toggling ARM
	lis	6
	sl	4
	outs	0					; %01100000, no controller inputs, set b5 ARM to 1
	sl	1
	outs	0					; %11000000, no controller inputs, b5 ARM = 0, b7 (N/C) is set to 1

        plotwait



        jmp     animplayer_starfield_loop
        
animplayer_starfield_end:        
    RTS
        
	IFCONST STANDALONE
	include	"Ves.h"	
        include "save_jsr.inc"
        include "plot.inc"
	include "mem.inc"
	include "helper.inc"
	; increment is done by 2
	align $02
	include "../music/music_data.asm"
starfield:	
	include "starfield.asm"
	ENDIF
	
;===========================================================================
; Signature 
;===========================================================================

  IFCONST STANDALONE

signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature

  ENDIF
