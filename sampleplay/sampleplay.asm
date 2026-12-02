
; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

reapeat_part_count = 4 ; how often the bar will go up-down, before part ends

  IFCONST STANDALONE


;===========================================================================
; VES Header
;===========================================================================

	include	"Ves.h"	
    include "save_jsr.inc"
	include "mem.inc"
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

  ENDIF

	jmp sampleplay_in

   IFCONST STANDALONE
	
	include "irq.inc"
music_data: ; dummy	
	include "helper.inc"
	include "plot.inc"
   ENDIF	







;---------------------------------------------------------------------------
; Main Program 
;---------------------------------------------------------------------------
 ;org $3000
sampleplay_in:
	dci repeat		; clear repeat
	li 0
	st

	; clear to B&W 
 	IFCONST STANDALONE
	INIT_ISAR			   ; Setup Stackpointer
         
	JSR save_clear_screen ; we do full screen bitmap copy

	ENDIF

replay:
	dci sample_data
	li 10
	lr 2,a
next_note:	
	lm
	lr 0,A

	li $80
	outs 5
tone_out:
	ds 0
	bnz tone_out

	lm
	lr 1,a

	li $00
	outs 5

silence_out:
	ds 1
	bnz silence_out

	ds 2
	bnz next_note
	jmp replay

	include "tsampledata.asm"

  IFCONST STANDALONE

;===========================================================================
; Signature 
;===========================================================================


signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature

  ENDIF
