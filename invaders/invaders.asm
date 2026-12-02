; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

invaders_delay = 5    ; how much irqs should we wait for each animstep ?
invaders_delay2 = 20    ; how much irqs should we wait for each picture ?

invaders_repeat = _ship_anim_vals-ship_anim_vals    ; how many animation steps should we play
 
ship_shot_start_y = 49
ship_shot_end_y = 32
ship_shot_end_y2 = 20
ship_shot_end_y3 = 10
ship_shot_start_x1 = 70
ship_shot_start_x2 = 31
ship_shot_start_x3 = 67

alien_shot_start_y1 = 32
alien_shot_start_y2 = 20
alien_shot_end_y = 48
alien_shot_end_y2 = 40
alien_shot_start_x1 = 68
alien_shot_start_x2 = 30
alien_shot_start_x3 = 72
alien_shot_start_x4 = 58



alien1_2_pos = 22
alien1_explode = $20
second_shoot_ship = 19
third_shoot_ship = 23
fourth_shoot_ship = 30
second_shoot_alien = 8
third_shoot_alien = 18
fourth_shoot_alien = 24


alien2_5_pos = 62
alien2_explode = $8

score_x = 28
score_y = 2

  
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
	jmp invaders_main

	include "irq.inc"
    include "register.inc"


invaders_main:
	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer   
invaders_endless
    JSR invaders_animation
	jmp invaders_endless

  ENDIF


invaders_animation:
    SUBFUNC

    dci invaders1
	JSR	paint_picture
	;JSR invaders_delay_func

	li <ship_anim_vals
	dci move1
	st
	li <inv1_anim_vals
	st
	li <inv2_anim_vals
	st
	li ship_shot_start_x1
	st
	li ship_shot_start_y
	st
	li ship_shot_end_y
	st
	li ship_shot_start_x2
	st
	li ship_shot_start_y
	st
	li ship_shot_end_y2
	st
	li alien_shot_start_x1
	st
	li alien_shot_start_y1
	st
	li alien_shot_end_y
	st
	li alien_shot_start_x2
	st
	li alien_shot_start_y2
	st
	li alien_shot_end_y
	st
	li alien_shot_start_x3
	st
	li alien_shot_start_y1
	st
	li alien_shot_end_y
	st
	li alien_shot_start_x4
	st
	li alien_shot_start_y1
	st
	li alien_shot_end_y2
	st
	li ship_shot_start_x3
	st
	li ship_shot_start_y
	st
	li ship_shot_end_y3
	st
	li ship_shot_start_x2
	st
	li ship_shot_start_y
	st
	li ship_shot_end_y2
	st
	clr
	dci repeat
	st

invaders_loop:
	JSR ship_change 
	JSR inv1b_change
	JSR ship_change
	dci move1+3
	JSR shoot_up_clear
	dci move1+6
	JSR shoot_up_clear
	dci move1+9 
	JSR shoot_down_clear
	dci move1+12 
	JSR shoot_down_clear
	dci move1+15 
	JSR shoot_down_clear
	dci move1+18 
	JSR shoot_down_clear
	dci move1+21
	JSR shoot_up_clear
	dci move1+24
	JSR shoot_up_clear
	JSR inv2b_change
	dci move1+3
	JSR shoot_up_paint
	dci move1+9 
	JSR shoot_down_paint
	dci repeat
	lm
	ci second_shoot_ship 
	bc no_second_shoot_ship
    dci move1+6  
	JSR shoot_up_paint
no_second_shoot_ship:
	dci repeat
	lm
	ci third_shoot_ship
	bc no_third_shoot_ship
    dci move1+21 
	JSR shoot_up_paint
no_third_shoot_ship:
	dci repeat
	lm
	ci fourth_shoot_ship
	bc no_fourth_shoot_ship
    dci move1+24
	JSR shoot_up_paint
no_fourth_shoot_ship:
	dci repeat
	lm
	ci second_shoot_alien 
	bc no_second_shoot_alien
    dci move1+12 
	JSR shoot_down_paint
no_second_shoot_alien:	
	dci repeat
	lm
	ci third_shoot_alien 
	bc no_third_shoot_alien
    dci move1+15 
	JSR shoot_down_paint
no_third_shoot_alien:	
	dci repeat
	lm
	ci fourth_shoot_alien 
	bc no_fourth_shoot_alien
    dci move1+18
	JSR shoot_down_paint
no_fourth_shoot_alien:	
	JSR ship_change
	JSR inv1a_change
	JSR ship_change
	JSR inv2a_change

	dci repeat			; increment repeat counter
	lm
	inc
	dci repeat
	st

	ci 5	
	bnz no_explo	
	; clear explosion from screen 
	li 18
	lr R7,A
	li 22
	lr R3,A   ; y of clear space
	dci blank_green
	JSR paint_picture_clip	
    jmp invaders_loop
no_explo:	
    ci alien2_explode+8
	bnz no_score1
	li score_x
	lr R7,a
	li score_y
	lr R3,a
	dci score1
	JSR paint_picture_clip	
    jmp invaders_loop
no_score1:
    ci alien1_explode+8
	bnz no_score2
	li score_x
	lr R7,a
	li score_y
	lr R3,a
	dci score2
	JSR paint_picture_clip	
    jmp invaders_loop
no_score2:
	ci invaders_repeat
	bz invaders_end
	jmp invaders_loop

invaders_end
	RTS

;-------------------------------------------------------------
ship_change:
	SUBFUNC
	dci move1 
    INC_MEM R4
	ci <_ship_anim_vals
	bz ship_change_end
	dci ship_anim_vals 
	lr h,dc			 
	lr R11,a  ; lower-byte of H 
	lr dc,H
	lm
	lr R7,A
	li 50
	lr R3,A   ; y of ship
	dci ship
	JSR paint_picture_clip	
	RTS


ship_change_end:	; should never get here
	li <ship_anim_vals
	dci move1
	st

	RTS

;-------------------------------------------------------------
inv1a_change_end:	
	li <inv1_anim_vals
	dci move2
	st
	RTS

inv1a_change:
	SUBFUNC
	li 11
	lr R3,A   ; y of alien1
	dci move2 
    INC_MEM R4
	ci <_inv1_anim_vals
	bz inv1a_change_end
	dci inv1_anim_vals 
	lr h,dc			 
	lr R11,a  ; lower-byte of H 
	lr dc,H
	lm
	lr R7,A
	ci alien1_2_pos
	bc no_alien1a_explode
	ci alien1_2_pos+15
	bm no_alien1a_explode		
	dci repeat
	lm 
	ci alien1_explode     
	bc no_alien1a_explode
	dci explode_grey    
	ci alien1_explode+15
	li alien1_2_pos+1
	lr R7,a
	bc show_alien1a_explode
	dci blank_grey
	br show_alien1a_explode
no_alien1a_explode:	
	dci alien1a
show_alien1a_explode:	
	JSR paint_picture_clip	
	RTS

inv1b_change_end:	
	li <inv1_anim_vals
	dci move2
	st
	RTS

inv1b_change:
	SUBFUNC
	li 11
	lr R3,A   ; y of alien1
	dci move2 
    INC_MEM R4
	ci <_inv1_anim_vals
	bz inv1b_change_end
	dci inv1_anim_vals 
	lr h,dc			 
	lr R11,a  ; lower-byte of H 
	lr dc,H
	lm
	lr R7,A
	
	ci alien1_2_pos
	bc no_alien1b_explode
	ci alien1_2_pos+15
	bm no_alien1b_explode		
	dci repeat
	lm 
	ci alien1_explode     
	bc no_alien1b_explode
	dci explode_grey   
	ci alien1_explode+15
	li alien1_2_pos+1
	lr R7,a
	bc show_alien1b_explode
	dci blank_grey
	br show_alien1b_explode
no_alien1b_explode:	
	dci alien1b
show_alien1b_explode:
	JSR paint_picture_clip	
	RTS

;-------------------------------------------------------------
inv2a_change_end:	
	li <inv2_anim_vals
	dci move3
	st
	RTS

inv2a_change:
	SUBFUNC
	li 22
	lr R3,A   ; y of alien2
	dci move3 
    INC_MEM R4
	ci <_inv2_anim_vals
	bz inv2a_change_end
	dci inv2_anim_vals 
	lr h,dc			 
	lr R11,a  ; lower-byte of H 
	lr dc,H
	lm
	lr R7,A
	ci alien2_5_pos  
	bc no_alien2a_explode
	ci alien2_5_pos+15
	bm no_alien2a_explode		
	dci repeat  
	lm 
	ci alien2_explode     
	bc no_alien2a_explode
	dci explode_green   
	ci alien2_explode+15
	li alien2_5_pos+5
	lr R7,a
	bc show_alien2a_explode
	dci blank_green
	br show_alien2a_explode

no_alien2a_explode:

	dci alien2a
show_alien2a_explode:	
	JSR paint_picture_clip	
	RTS

;-------------------------------------------------------------
inv2b_change_end:	
	li <inv2_anim_vals
	dci move3
	st
	RTS

inv2b_change:
	SUBFUNC
	li 22
	lr R3,A   ; y of alien2
	dci move3 
    INC_MEM R4 
	ci <_inv2_anim_vals
	bz inv2b_change_end
	dci inv2_anim_vals 
	lr h,dc			 
	lr R11,a  ; lower-byte of H 
	lr dc,H
	lm
	lr R7,A
	ci alien2_5_pos
	bc no_alien2b_explode
	ci alien2_5_pos+15
	bm no_alien2b_explode		
	dci repeat
	lm 
	ci alien2_explode     
	bc no_alien2b_explode
	dci explode_green     
	ci alien2_explode+15
	li alien2_5_pos+5
	lr R7,a
	bc show_alien2b_explode
	dci blank_green
	br show_alien2b_explode
no_alien2b_explode:	
	dci alien2b
show_alien2b_explode:
	JSR paint_picture_clip	
	RTS


invaders_out:
    RTS

;-------------------------------------------------------------
shoot_up_paint:   ; Takes DC0 with x/y coords for the shoot
	SUBFUNC
	lm	
	lr R0,A	
	DEC_MEM_HOLD R1 
	DEC_MEM R1
	lm
	lr R4,A
	com
	as R1 
	bc shot_up_run
	; revert dec of y.
	lr a,R1
	inc
	inc
	lr R1,A
	li $fe
	adc
	lr A,R1
	st
	RTS

shot_up_run:	
	li $40 ; RED
	lr R4,A
shot_up_draw:	
	plot_fast_save R4,R0,R1,PORT_5_COPY
	plotwait
	ds R1	
	plot_fast_save R4,R0,R1,PORT_5_COPY

	RTS

shoot_up_clear:   ; Takes DC0 with x/y coords for the shoot
	SUBFUNC
	lm	
	lr R0,A	
	lm
	lr R1,a
	li $80 ; BLue 
	lr R4,A
    br shot_up_draw	

;-------------------------------------------------------------
shoot_down_paint:   ; Takes DC0 with x/y coords for the shoot
	SUBFUNC
	lm	
	lr R0,A	
	INC_MEM_HOLD R1 
	INC_MEM R1
	lm
	lr R4,A
	com
	as R1 
	bm shot_down_run
	; revert inc of y.
	ds R1
	ds R1
	li $fe
	adc
	lr A,R1
	st
	RTS

shot_down_run:	
	li $0 ; GREEN
	lr R4,A
shot_down_draw:	
	plot_fast_save R4,R0,R1,PORT_5_COPY
	plotwait
	lr a,R1
	inc
	lr R1,a	
	plot_fast_save R4,R0,R1,PORT_5_COPY

	RTS

shoot_down_clear:   ; Takes DC0 with x/y coords for the shoot
	SUBFUNC
	lm	
	lr R0,A	
	lm
	lr R1,a
	li $80 ; BLue 
	lr R4,A
    br shot_down_draw	 	


 	


	.align 32
inv1_anim_vals:
	.byte 10,25,40,55,70,85, 9,24,39,54,69,84,84, 8,23,38,53,68,83, 9,24,39,54,69,84,84
_inv1_anim_vals:

	.align 32
inv2_anim_vals:
	.byte 5,34,49,64,79, 4,35,50,65,80,80, 5,36,51,66,81, 6,35,50,65,80,80
_inv2_anim_vals:


	.align 64
ship_anim_vals:
    .byte 62,60,58,56,54,52,50,49,48,49,50,51,50,49,47,45,43
	.byte 41,39,37,35,33,31,29,27,25	
	.byte 24,22,20,22,24,26,28,30,33,36,39,41,43,41,39,37,39,41,44,47,50,53,55,57
	;.byte 59,61,63,64,64,64,63
_ship_anim_vals:


	IFCONST STANDALONE
	; increment is done by 2
	align $02
	include "../music/music_data.asm"
invaders1:	
	include "logo_invaders1.asm"
alien1a:	
	include "logo_invaders_alien1a.asm"
alien1b:	
	include "logo_invaders_alien1b.asm"
alien2a:	
	include "logo_invaders_alien2a.asm"
alien2b:	
	include "logo_invaders_alien2b.asm"
explode_green:	
	include "logo_invaders_explode_green.asm"
explode_grey:	
	include "logo_invaders_explode_grey.asm"
ship:	
	include "logo_invaders_ship.asm"
blank_green:	
	include "logo_invaders_blank_green.asm"
blank_grey:	
	include "logo_invaders_blank_grey.asm"
score1:	
	include "logo_invaders_score1.asm"
score2:	
	include "logo_invaders_score2.asm"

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
