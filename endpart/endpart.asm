
; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

PORT_5_COPY = 8     ;register 8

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
	INIT_ISAR

  ENDIF

		; now draw with the multiblit version, two bits per pixel
	dci	logo_endpart
	JSR	paint_picture

	di
	JSR disable_timer
	

	jmp main_music  ; never returns

    include "main_music.asm"


	align 2
logo_endpart:
    include "logo_endpart.asm"   

  IFCONST STANDALONE

	ORG $3000
  ENDIF	
musicData
 	include	"music.asm"		;song data


  IFCONST STANDALONE
    include "register.inc"
	include "plot.inc"
 	include "helper.inc"	
	include "irq.inc"  ; only for "disable_timer"
music_data:  ; dummy
;===========================================================================
; Signature 
;===========================================================================


signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature

  ENDIF
