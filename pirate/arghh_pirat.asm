; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

pirate_delay = 140   ; how much irqs should we wait for each picture ?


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
	jmp pirate_main

	include "irq.inc"
        include "register.inc"


pirate_main:
	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer   
pirate_endless
	clr
	lr R1,a
    JSR pirate_animation
	lis 2
	lr R1,a
    JSR pirate_animation
	lis 3
	lr R1,a
    JSR pirate_animation
	jmp pirate_endless

  ENDIF


pirate_animation:
    SUBFUNC
	lr a,R1    
	ci 2
	bz pirate_pic2
	ci 3
	bz pirate_pic3

pirate_pic1:
        dci pirate1
	JSR	paint_picture

	li pirate_delay 
	lr R5,a
pirate_loop1:
	JSR wait_for_interrupt
        ds R5
	bnz pirate_loop1  
	RTS

pirate_pic2:
        dci pirate2
	JSR	paint_picture

	li pirate_delay
	lr R5,a
pirate_loop2:
	JSR wait_for_interrupt
        ds R5
	bnz pirate_loop2  
	RTS

pirate_pic3:
        dci pirate3
	JSR	paint_picture

	li pirate_delay
	lr R5,a
pirate_loop3:
	JSR wait_for_interrupt
        ds R5
	bnz pirate_loop3  
	RTS

        
	IFCONST STANDALONE
	; increment is done by 2
	align $02
	include "../music/music_data.asm"
pirate1:	
	include "logo_pirate1.asm"
pirate2:	
	include "logo_pirate2.asm"
pirate3:	
	include "logo_pirate3.asm"
	ENDIF
	
;===========================================================================
; Signature 
;===========================================================================

  IFCONST STANDALONE

	include	"Ves.h"	
    include "save_jsr.inc"
    include "mem.inc"
    include "plot.inc"
    include "helper.inc"


signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature

  ENDIF
