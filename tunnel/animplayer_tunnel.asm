; TRSIs Channel F Cartridge Demo
; Displays tunnel
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

PORT_5_COPY = 8     ;register 8


        include "register.inc"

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
tunnel_anim:
        JSR animplayer_tunnel
	jmp tunnel_anim

  ENDIF



animplayer_tunnel:
        SUBFUNC
        ;li $c0
        ;lr 0,a
        ;li $c0
        ;lr 1,a
        ;JSR save_clear_screen
        dci tunnel_bg
        JSR paint_picture
        lis 8
        lr 7,a
animplayer_tunnel_rerun:
        dci tunnel
        JSR animplayer_tunnel_sub
        ds 7
        bnz animplayer_tunnel_rerun
animplayer_tunnel_end:        
        RTS

animplayer_tunnel_sub:
        SUBFUNC
animplayer_tunnel_loop:
        lm
        lr 0,a
        ci $ff
        bz animplayer_tunnel_end
        ni $ff
        bp animplayer_tunnel_no_sleep
        JSR wait_for_interrupt
        lr a,0
animplayer_tunnel_no_sleep:
        li 125
	com
        outs	4

	di
	lr a,PORT_5_COPY
	ni $c0 
	lr PORT_5_COPY,a
        lr a,0
        inc
	com
	ni $1f					; remove sound higher-bits
        oi $20
	xs PORT_5_COPY					; put into shadow register
	lr PORT_5_COPY,a		
	outs	5					; place inverted coordinate for y on port 5 (bit 6, 7 not used, those are for sound)
	ei
        
        lr a,0
        ni $20
        sl 1
        sl 1
        outs    1                           ;put color
                
        
	; transfer data to the screen memory by toggling ARM
	lis	6
	sl	4
	outs	0					; %01100000, no controller inputs, set b5 ARM to 1
	sl	1
	outs	0					; %11000000, no controller inputs, b5 ARM = 0, b7 (N/C) is set to 1

        plotwait

        li 126
	com
        outs	4

        lr a,0
        ni $40
        sl 1
        outs    1                           ;put color

	; transfer data to the screen memory by toggling ARM
	lis	6
	sl	4
	outs	0					; %01100000, no controller inputs, set b5 ARM to 1
	sl	1
	outs	0					; %11000000, no controller inputs, b5 ARM = 0, b7 (N/C) is set to 1

        plotwait
        plotwait

;;;;;;;;;;;;;;;;;;;;;;;


        li 125
	com
        outs	4

	di
	lr a,PORT_5_COPY
	ni $c0 
	lr PORT_5_COPY,a
        lr a,0
        ai $21
	ni $1f					; remove sound higher-bits
	xs PORT_5_COPY					; put into shadow register
	lr PORT_5_COPY,a		
	outs	5					; place inverted coordinate for y on port 5 (bit 6, 7 not used, those are for sound)
	ei
        
        lr a,0
        ni $20
        sl 1
        sl 1
        outs    1                           ;put color
                
        
	; transfer data to the screen memory by toggling ARM
	lis	6
	sl	4
	outs	0					; %01100000, no controller inputs, set b5 ARM to 1
	sl	1
	outs	0					; %11000000, no controller inputs, b5 ARM = 0, b7 (N/C) is set to 1

        plotwait

        li 126
	com
        outs	4

        lr a,0
        ni $40
        sl 1
        outs    1                           ;put color

	; transfer data to the screen memory by toggling ARM
	lis	6
	sl	4
	outs	0					; %01100000, no controller inputs, set b5 ARM to 1
	sl	1
	outs	0					; %11000000, no controller inputs, b5 ARM = 0, b7 (N/C) is set to 1

        plotwait
        plotwait

        jmp     animplayer_tunnel_loop
        
        
	IFCONST STANDALONE
	include	"Ves.h"	
	include "mem.inc"
        include "save_jsr.inc"
        include "plot.inc"
	include "helper.inc"
	; increment is done by 2
	align $02
	include "../music/music_data.asm"
tunnel:	
	include "tunnel.asm"
tunnel_bg:
	include "tunnel_bg.asm"	
	ENDIF
	
;===========================================================================
; Signature 
;===========================================================================

  IFCONST STANDALONE

signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature

  ENDIF
