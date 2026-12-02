
; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

reapeat_part_count = 8 ; how often the bar will go up-down, before part ends

  IFCONST STANDALONE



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

	jmp bareffect_in
	
	include "irq.inc"

;---------------------------------------------------------------------------
; Main Program 
;---------------------------------------------------------------------------
 ;org $3000

bareffect_in:

	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer   
bareffect_endless
    JSR bareffect_effect
	jmp bareffect_endless

   ENDIF	


bareffect_effect:
	SUBFUNC
	dci repeat		; clear repeat
	clr
	st

    dci barlogo
	JSR	paint_picture
	

lowest_bar = 48
upper_bar  = 9
; ---------------------------------------------
; load pointer to music into register r10 and r11 , this is used in IRQ

bar_effect:
 
	li $40
	lr 4,a  ; Color value $80 = blue ( with add of $40 below)

bar_effect_repeat:

	lr a,4  ; fetch color value
	ai $40   ; next color
	ci $c0
	bnz no_bw1
	clr
no_bw1:
    lr 4,a ; store it in r4


	li lowest_bar	; Start from this row
	lr 3,A
up_bar:	
	lr a,4  ; get stored color
	lr 1,a
	set_color
	ds 3 ; up one row
	lr a,3
	ci upper_bar
	bz down_bar_s
	li $c0 ; Load black/white as Color
	lr 1,a
	set_color
	DELAY 5
	;JSR wait_for_interrupt
	jmp up_bar


down_bar_s

	lr a,4  ; fetch color value
	ai $40   ; next color
	ci $c0
	bnz no_bw2
	clr
no_bw2:
    lr 4,a ; store it in r4

    li 1 ; for incrementing
	lr 0,a
	li upper_bar	; Start from this row
	lr 3,A
down_bar:	
	;li $00 ; Load lightgreen as Color 
	lr a,4 ; get stored color
	lr 1,a
	set_color
	lr a,3
	as 0
	lr 3,a
	 ; down one row
	ci lowest_bar
	bz end_bar
	li $c0 ; Load black/white as Color
	lr 1,a
	set_color
	DELAY 5
	jmp down_bar

end_bar:
   IFCONST STANDALONE

	jmp bar_effect_repeat

  ELSE
	dci repeat
	li 1
	am
	dci repeat
	st
	ci reapeat_part_count
	bz  now_out
	jmp bar_effect_repeat
now_out
	RTS

  ENDIF	

;---------------------------------------------------------------------------
	


;---------------------------------------------------------------------------

	; gfx drawing routines



  IFCONST STANDALONE

	; increment is done by 2
	align $02
	include "../music/music_data.asm"

barlogo:
	include "barlogo.asm"

	include	"Ves.h"	
    include "save_jsr.inc"
    include "mem.inc"
    include "plot.inc"
    include "helper.inc"
	include "register.inc"

;===========================================================================
; Signature 
;===========================================================================


signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature

  ENDIF
