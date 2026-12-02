; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

intro_delay = 100   ; how much irqs should we wait for first picture ?
intro_delay2 = 50   ; how much irqs should we wait for each picture ?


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
	jmp intro_main

	include "irq.inc"
        include "register.inc"


intro_main:
	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer   
intro_endless
    JSR intro_picture
	jmp intro_endless

  ENDIF


intro_picture:
    SUBFUNC

    dci intro1
	JSR	paint_picture

	li intro_delay 
	lr R5,a
intro_loop1:
	JSR wait_for_interrupt
    ds R5
	bnz intro_loop1  

    dci intro2
	JSR	paint_picture

	li intro_delay2 
	lr R5,a
intro_loop2:
	JSR wait_for_interrupt
    ds R5
	bnz intro_loop2  

    dci intro1
	JSR	paint_picture

	li intro_delay2 
	lr R5,a
intro_loop3:
	JSR wait_for_interrupt
    ds R5
	bnz intro_loop3

    dci intro2
	JSR	paint_picture

	li intro_delay2 
	lr R5,a
intro_loop4:
	JSR wait_for_interrupt
    ds R5
	bnz intro_loop4



    RTS
        
	IFCONST STANDALONE
	; increment is done by 2
	align $02
	include "../music/music_data.asm"
intro1:	
	include "logo_intro.asm"
intro2:	
	include "logo_intro2.asm"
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
