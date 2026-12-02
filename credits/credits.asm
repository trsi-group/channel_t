; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

credits_delay = 40    ; how much irqs should we wait for each picture ?
credits_repeat = 2    ; how often should we repeat the change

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
	jmp credits_main

	include "irq.inc"
    include "register.inc"


credits_main:
	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer   
credits_endless
    JSR credits_animation
	jmp credits_endless

  ENDIF

credits_delay_func:
	SUBFUNC

	li credits_delay 
	lr R5,a
credits_loop1:
	JSR wait_for_interrupt
    ds R5
	bnz credits_loop1  

	RTS

credits_animation:
    SUBFUNC

	dci repeat
	li credits_repeat
	st

    dci credits1
	JSR	paint_picture
	JSR credits_delay_func

credits_change:
    dci credits2
	JSR paint_clip
    
	dci credits3
	JSR paint_clip

	dci credits4
	JSR paint_clip

	;dci credits5
	;JSR paint_clip

	dci repeat
	lm
	ai $ff
	bz credits_out
	dci repeat
	st

	dci credits6
	JSR paint_clip

	jmp credits_change

	; dec and jump for 5 times
credits_out:
    RTS
        
paint_clip:
	SUBFUNC
	li 40		   ; start in col 40
	lr R7,a
	li 24		; start in row 24
	lr R3,a	
	JSR	paint_picture_clip
	JSR credits_delay_func
	RTS		

	IFCONST STANDALONE
	; increment is done by 2
	align $02
	include "../music/music_data.asm"
credits1:	
	include "logo_credits1.asm"
credits2:	
	include "logo_credits2.asm"
credits3:	
	include "logo_credits3.asm"
credits4:	
	include "logo_credits4.asm"
;credits5:	
;	include "logo_credits5.asm"
credits6:	
	include "logo_credits6.asm"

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
