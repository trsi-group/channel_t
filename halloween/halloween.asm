; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

halloween_delay = 5    ; how much irqs should we wait for each animstep ?
halloween_delay2 = 20    ; how much irqs should we wait for each picture ?
 
  MAC INC_LOAD_MOVE1
	dci move1
	lm
	inc
	dci move1
	st
	lr R7,a
  ENDM
  MAC INC_LOAD_MOVE2
	xdc
	lm
	xdc
	lr R7,a
  ENDM
 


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
	jmp halloween_main

	include "irq.inc"
    include "register.inc"


halloween_main:
	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer   
halloween_endless
    JSR halloween_animation
	jmp halloween_endless

  ENDIF


halloween_animation:
    SUBFUNC

    dci halloween1
	JSR	paint_picture
	;JSR halloween_delay_func

halloween_change:
	dci move1       ; start Mario at 0
	li $ff
	st
	xdc
	dci move2_values ;start in col 68 Toad 
	xdc
mario_move:	
	INC_LOAD_MOVE2
	dci halloween7
	JSR halloween_paint_anim_clip
	INC_LOAD_MOVE1
    dci halloween2	
	JSR halloween_paint_anim_clip
	INC_LOAD_MOVE2
	dci halloween7
	JSR halloween_paint_anim_clip
	INC_LOAD_MOVE1
	dci halloween3
	JSR halloween_paint_anim_clip
	INC_LOAD_MOVE2
	dci halloween7
	JSR halloween_paint_anim_clip
	INC_LOAD_MOVE1
	dci halloween4
	JSR halloween_paint_anim_clip
	lr a,R7
	ci 12   
	bnz mario_move


	dci halloween5 	
	JSR halloween_paint_clip

	dci halloween6
	JSR halloween_paint_clip

	dci halloween5
	JSR halloween_paint_clip

	dci halloween6
	JSR halloween_paint_clip

	dci halloween5
	JSR halloween_paint_clip

	dci halloween5
	JSR halloween_paint_clip

	dci halloween5
	JSR halloween_paint_clip

	dci halloween5
	JSR halloween_paint_clip

	dci halloween5
	JSR halloween_paint_clip

halloween_out:
    RTS

move2_values:
	.byte 68,69,70,71,72,72,71,70,69,68,67,67,68,69,70,71,72,72,71,70,69,68,67
	.byte 68,69,70,71,72,72,71,70,69,68,67,67,68,69,70,71,72,72,71,70,69,68,67

halloween_paint_anim_clip:
	SUBFUNC
	lr a,R7
	inc
	lr R7,a
	li 41		; start in row 41
	lr R3,a	
	JSR	paint_picture_clip
	JSR wait_for_interrupt

	;li halloween_delay
	;lr R5,a
	;JSR halloween_delay_func
	RTS		

halloween_paint_clip:
	SUBFUNC
	li 12		   ; start in col 12
	lr R7,a
	li 41		; start in row 41
	lr R3,a	
	JSR	paint_picture_clip
	JSR wait_for_interrupt
	INC_LOAD_MOVE2
	dci halloween7
	li 41		; start in row 41
	lr R3,a	
	JSR	paint_picture_clip
	JSR wait_for_interrupt
	INC_LOAD_MOVE2
	dci halloween7
	li 41		; start in row 41
	lr R3,a	
	JSR	paint_picture_clip
	JSR wait_for_interrupt
	INC_LOAD_MOVE2
	dci halloween7
	li 41		; start in row 41
	lr R3,a	
	JSR	paint_picture_clip
	RTS		





	IFCONST STANDALONE
	; increment is done by 2
	align $02
	include "../music/music_data.asm"
halloween1:	
	include "logo_halloween1.asm"
halloween2:	
	include "logo_halloween2.asm"
halloween3:	
	include "logo_halloween3.asm"
halloween4:	
	include "logo_halloween4.asm"
halloween5:	
	include "logo_halloween5.asm"
halloween6:	
	include "logo_halloween6.asm"
halloween7:	
	include "logo_halloween7.asm"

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
