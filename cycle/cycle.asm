; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

cycle_repeat   = 150    ; repeat cycle_effect befor back to main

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
	jmp cycle_main

	include "irq.inc"
        include "register.inc"


cycle_main:
	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer   
cycle_endless
    JSR cycle_effect
	jmp cycle_endless

  ENDIF


cycle_effect:
    SUBFUNC
	dci repeat
	li cycle_repeat
	st

    dci cycle1
	JSR	paint_picture



cycle_low_bar0 = 32
cycle_end_bar0 = 14
cycle_low_bar1 = 40
cycle_end_bar1 = 36
cycle_low_bar2 = 39
cycle_end_bar2 = 51
cycle_low_bar3 = 50
cycle_end_bar3 = 57

cycle_period = 12; after this , mover will repeat

cycle_start_effect:

    lis cycle_period
    lr R4,A    ; cycle mover

cycle_effect_next_row:	
	dci cycle_tab2 ; Load adress of colortab into DC0
	lr Q,DC
	lr A,QL   ; assuming we aligning on page
	as R4   ; add mover
    lr QL,a
	lr DC,Q

	li cycle_low_bar3	; Start from this row
	lr R3,a
cycle_up_bar_row3:	
	lm ; Load color from tab
	;li $80
	lr R1,a	
	set_color
	lr a,R3
	inc
	lr R3,a  ; down one row
	ci cycle_end_bar3
	;bz cycle_delay
	bz cycle_effect_row2

	br cycle_up_bar_row3

cycle_effect_row2:
	dci cycle_tab3 ; Load adress of colortab into DC0
	lr Q,DC
	lr A,QL   ; assuming we aligning on page
	as R4   ; add mover
    lr QL,a
	lr DC,Q

	li cycle_low_bar2	; Start from this row
	lr R3,a
cycle_up_bar_row2:	
	lm ; Load color from tab
	lr R1,a
	set_color
	lr a,R3
	inc
	lr R3,a  ; down one row
	ci cycle_end_bar2
	bz cycle_effect_row1

	br cycle_up_bar_row2

cycle_effect_row1:
	dci cycle_tab0 ; Load adress of colortab into DC0
	lr Q,DC
	lr A,QL   ; assuming we aligning on page
	as R4   ; add mover
    lr QL,a
	lr DC,Q

	li cycle_low_bar1	; Start from this row
	lr R3,a
cycle_up_bar_row1:	
	lm ; Load color from tab
	lr R1,a 
	set_color 
	ds R3 ; up one row
	lr a,R3
	ci cycle_end_bar1
	bz cycle_effect_row0

	br cycle_up_bar_row1

cycle_effect_row0:
	dci cycle_tab1 ; Load adress of colortab into DC0
	lr Q,DC
	lr A,QL   ; assuming we aligning on page
	as R4   ; add mover
    lr QL,a
	lr DC,Q

	li cycle_low_bar0	; Start from this row
	lr R3,a
cycle_up_bar_row0:	
	lm ; Load color from tab
	lr 1,a
	set_color
	ds R3 ; up one row
	lr a,R3
	ci cycle_end_bar0
	bz cycle_delay

	br cycle_up_bar_row0



	
cycle_delay	
	DELAY 40
	
	ds R4 
	bnz cycle_next 
	li cycle_period
	lr R4,A
cycle_next:	
	IFCONST STANDALONE
	ELSE
	dci repeat
	lm
	ai $ff
	dci repeat
	st
	bnz cycle_repeat_effect
	RTS
	ENDIF
cycle_repeat_effect:

	jmp cycle_effect_next_row

;| Grau | `$40` | Graue Hintergrundfarbe |
;| Hellblau | `$80` | Hellblaue Hintergrundfarbe |
;| Hellgrün | `$00` | Hellgrüne Hintergrundfarbe |

 .align 256 
cycle_tab0:
    ; 15
   .byte $40,$40,$40,$40,$80,$80,$80,$80,$00,$00,$00,$00
   .byte $40,$40,$40,$40,$80,$80,$80,$80,$00,$00,$00,$00
   .byte $40,$40,$40,$40,$80,$80,$80,$80,$00,$00,$00,$00

cycle_tab1:
    ; 11
   .byte $40,$40,$40,$80,$80,$80,$00,$00,$00
   .byte $40,$40,$40,$80,$80,$80,$00,$00,$00
   .byte $40,$40,$40,$80,$80,$80,$00,$00,$00
   .byte $40,$40,$40,$80,$80,$80,$00,$00,$00
   .byte $40,$40,$40,$80,$80,$80,$00,$00,$00

cycle_tab2:
    ; 8
   .byte $40,$40,$80,$80,$00,$00
   .byte $40,$40,$80,$80,$00,$00
   .byte $40,$40,$80,$80,$00,$00
   .byte $40,$40,$80,$80,$00,$00
   .byte $40,$40,$80,$80,$00,$00

cycle_tab3:
    ; 13
   .byte $40,$80,$00,$40,$80,$00,$40,$80,$00,$40,$80,$00
   .byte $40,$80,$00,$40,$80,$00,$40,$80,$00,$40,$80,$00
   .byte $40,$80,$00,$40,$80,$00,$40,$80,$00,$40,$80,$00
   .byte $40,$80,$00,$40,$80,$00,$40,$80,$00,$40,$80,$00
   .byte $40,$80,$00,$40,$80,$00,$40,$80,$00,$40,$80,$00
   .byte $40,$80,$00,$40,$80,$00,$40,$80,$00,$40,$80,$00
   .byte $40,$80,$00,$40,$80,$00,$40,$80,$00,$40,$80,$00
   .byte $40,$80,$00,$40,$80,$00,$40,$80,$00,$40,$80,$00

       
	IFCONST STANDALONE
	; increment is done by 2
	align $02
	include "../music/music_data.asm"
cycle1:	
	include "logo_cycle.asm"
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
