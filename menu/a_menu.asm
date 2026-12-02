; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

DEBUG = 1		; set this, to have text from memory, if you want to run in emu

game_size		=	64			; game size in kilobytes

menu_delay = 150   ; how much should we wait for first picture ?
menu_delay2 = 250
joystick_delay = 10   ; how much should we wait for next joy action ?

menu_area1_x = 37
menu_area1_y = 0
menu_area1_x2 = 102-menu_area1_x  ; delta to X1
menu_area1_y2 = 16
menu_area1_color = $c0

menu_area1a_x = 40
menu_area1a_y = 17
menu_area1a_x2 = 102-menu_area1a_x  ; delta to X1a
menu_area1a_y2 = 27
menu_area1a_color = $c0

menu_area2_x = 63
menu_area2_y = 20
menu_area2_x2 = 102-menu_area2_x  ; delta to X1
menu_area2_y2 = 40-menu_area2_y ; delta to y1
menu_area2_color = $C0

menu_area3_x = 60
menu_area3_y = 41
menu_area3_x2 = 102-menu_area3_x  ; delta to X1
menu_area3_y2 = 56-menu_area3_y ; delta to y1
menu_area3_color = $20

menu_text1_start_x = 8
menu_text1_start_y = 8

menu_pointer_start_x = 0

max_x_text_pos = 96   ; maxmimum position to write
menu_row_height = 6

arrow_left= "("
arrow_right= ")"
arrow_up= "%"
arrow_down= "&"
arrow_menu= "#"


joy_right = %00000001  
joy_left =  %00000010  
joy_backward = %00000100  
joy_forward = %00001000 
joy_rot_right = %00010000 
joy_rot_left= %00100000  
joy_pull = %01000000  
joy_push = %10000000  

cart_text_no = $2807
cart_page_no = $2808
pointer_pos = $2809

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
	jmp menu_main

	;include "irq.inc"
        include "register.inc"


menu_main:
	INIT_ISAR			   ; Setup Stackpointer
	;INIT_MUSIC_POINTER
	;JSR enable_timer   
menu_endless
    jmp menu_picture

 
fill_area:
	SUBFUNC
	lm 
	lr R7,a
	lm 
	lr R2,a
	lm 
	lr R6,a
	lm 
	lr R5,a
	lm 
	lr R3,a

fill_row:
	lr a,R6
	lr R4,a
	lr a,R7
	lr R1,a

fill_line:
	plot_fast R3,R1,R2
	plotwait
	lr a,R1
	inc
	lr R1,a
	ds R4
	bnz fill_line
	lr a,R2
	inc
	lr R2,a
	ds R5
	bnz fill_row

	RTS

	MAC INC_ROW    ; adds 27 to DC0 to go to the next row	
	li 27		   ; converter spits out 26 bytes + 1 byte palette per row		
	adc 
	ENDM

	MAC INC_REG 
	lr a,{1}
	inc
	lr {1},a

	ENDM

next_pixel:	
	SUBFUNC
	lm	
	lr R4,a  ; Store pixels in R4
	plot_fast R4,R1,R2
	plotwait
	INC_REG R1
	lr a,R4
	sl 1
	sl 1
	lr R4,a
	plot_fast R4,R1,R2
	plotwait
	INC_REG R1
	lr a,R4
	sl 1
	sl 1
	lr R4,a
	plot_fast R4,R1,R2
	plotwait
	INC_REG R1
	lr a,R4
	sl 1
	sl 1
	lr R4,a
	plot_fast R4,R1,R2
	plotwait	
	RTS

	; takes DC0 = pointer to char bitmap , R4 = xoff in source, R5 = yoff in source , R1 = xoff in dest , R2 = yoff in dest, R3=color
blit_char:
	SUBFUNC
	lr a,R1    ; save x-off
	lr R6,a
	dci charset 
 	lr a,R5
	ci 0
	bz no_row_inc
inc_one_row:	
	INC_ROW
	ds R5 
	bnz inc_one_row
no_row_inc:
	li 6	; char height in R5 ( y-off not needed anymore)
	lr R5,a	
	lr a,R4  ; add x-offset to dc0
	adc
next_col:	
	lr h,dc  ; save dc0 
	JSR next_pixel
	INC_REG R1
	JSR next_pixel
	lr dc,h	 ; get orignal dc
	INC_ROW
	lr a,R6  
	lr R1,a   ; Restore x-off
	INC_REG R2   ; inc y_off
	ds R5
	bnz next_col

	RTS


text_out_upper: ; Awaits x-pos in R1 , y-pos in R2
	SUBFUNC
	lr a,R2  
	lr R7,a  ; save y_pos
textloop:	
	lm			   ; get next char  TODO: store DC0	
	ci 0
	bz text_end    ; is string end ?
	
	xdc            
	ai $e0         ; sub $20
	sl 1           ; offset is stored in 4 bytes
	sl 1
	dci char_offset	 
	lr h,dc			
	lr HL,a		   ; offset is 256-byte aligned	
	lr dc,h

	lr a,R1
	lr R3,a       ; store current x-position

	lm
	lr R4,a
	lm
	lr R5,a
	lm
	as R3	; add char width to x-pos
	lr R3,a 
 IFCONST TEXTWRAP_ON
	ci max_x_text_pos   
	bc no_text_wrap
	li menu_text1_start_x 
	lr R3,a
	lr a,R7
	ai menu_row_height   ; row height
	lr R7,a

no_text_wrap:
 ENDIF 
	JSR blit_char
	lr a,R3  ; move X to old pos + char width
	lr R1,a
	lr a,R7  ; move Y to old pos
	lr R2,a

	xdc
	br textloop

text_end:
	RTS

menu_clear:
	SUBFUNC
	li $ff		; request cart directory
	outs $d    ; Write to Port $0D
	dci fill1 
	JSR fill_area
	;dci fill1a 
	;JSR fill_area
	dci fill2 
	JSR fill_area
	dci fill3 
	JSR fill_area
	RTS

wait_a_while:
	SUBFUNC

	li menu_delay 
	lr R2,a
	li $ff
	lr R5,a
menu_loop1:
	DELAY R5
    ds R2
	bnz menu_loop1  

	RTS

wait_a_while_joy:
	SUBFUNC

	li menu_delay2 
	lr R2,a
	li $ff
	lr R5,a
menu_loop1b:
    JSR get_joystick_no_wait	; check for joystick button
	lr a,R0
	ni joy_push
	bz menu_loop1bb
	jmp exit_menuloop1b
menu_loop1bb:
	DELAY R5

    ds R2
	bnz menu_loop1b  
	
exit_menuloop1b:
	
	JSR get_joystick_no_wait ; check for joystick button still pressed
	lr a,R0
	ni joy_push
	bnz exit_menuloop1b

	RTS


wait_short:
	SUBFUNC

	li joystick_delay 
	lr R2,a
	li $ff
	lr R5,a
menu_loop1a:
	DELAY R5
    ds R2
	bnz menu_loop1a  

	RTS



menu_picture:
    

    dci menu1 
	JSR	paint_picture
	JSR wait_a_while

    JSR menu_clear
	dci menu_text1
	li menu_area1_x+8
	lr R1,a
	li menu_area1_y+2
	lr R2,a
	JSR text_out_upper
	dci menu_text1a
	li menu_area1_x+8
	lr R1,a
	li menu_area1_y+10
	lr R2,a
	JSR text_out_upper
	dci menu_text2
	li menu_area1_x+8
	lr R1,a
	li menu_area1_y+16
	lr R2,a
	JSR text_out_upper
	dci menu_text3
	li menu_area1_x+8
	lr R1,a
	li menu_area1_y+22
	lr R2,a
	JSR text_out_upper

	JSR wait_a_while_joy

		; counting text entries per page, start at 0 
	clr 
	dci cart_text_no 
	st
	st  ; clear cart_page_no also
	st  ; and pointer_pos

next_page:
	li $40 ; light grey
	lr R1,a
	li $c0  ; Only bkg
	lr R0,a  
	JSR save_clear_screen

	clr     ; pointer at top of screen
	dci pointer_pos 
	st

	JSR draw_pointer

	dci cart_page_no  ; copy page_no to text_no, as we increment and overwrite it
	lm
	dci cart_text_no
	st

text_print:
    dci cart_text_no
	lm
    lr R2,a        ; y-pos
	sl 4           ;32 
	sl 1  
	lr HL,a		   ; offset is 256-byte aligned
	lr a,R2        ; div 8 as page offset
	sr 1
	sr 1
	sr 1
	ai >cart_text
	lr HU,a	
	lr dc,h 
    lr a,R2     ; multply y-pos with 8
	ni 7
	sl 1
	sl 1
	sl 1
	ai menu_text1_start_y
    lr R2,a 
	li menu_text1_start_x
	lr R1,a

	JSR text_out_upper
	dci cart_text_no
	INC_MEM R0
	ni 7     ; 6 Texte per screen
	ci 6
	bnz text_print



user_input:
	JSR wait_short
	JSR get_joystick

	lr a,R0
	ni joy_push
	bz j0
	jmp start_game
j0:	
	lr a,R0
	ni joy_left
	bz j1
	dci cart_page_no
	lm
	ci 0	; check if we are at the lowest page
	bz j1
	dci cart_page_no
	li $f8   ; complement of 8
	am
	dci cart_page_no
	st
	jmp next_page
j1:
	lr a,R0
	ni joy_right
	bz j2
	dci cart_page_no 
	lm
	dci cart_text +(6*32) ; we store max pagenumber in first free textslot
	cm	; check if we are at the highest page 
	bz j2
	dci cart_page_no
	li $8   ; add 8 , as we skip the last text
	am
	dci cart_page_no
	st
	jmp next_page
j2:
	lr a,R0
	ni joy_forward
	bz j3
	dci pointer_pos
	lm
	ci 0	; check if we are at the highest point 
	bz j3
	JSR clear_pointer
	dci pointer_pos 
	DEC_MEM R0
	JSR draw_pointer
	jmp user_input
j3:
	lr a,R0
	ni joy_backward
	bz j4
	dci pointer_pos
	lm
	ci 5	; check if we are at the lowest point 
	bz j4
	JSR clear_pointer
	dci pointer_pos    
	INC_MEM R0
	JSR draw_pointer
	jmp user_input
j4:

	jmp user_input


start_game:
	; Fetch game number , as page number + pointer
	dci cart_page_no
	lm	
	dci pointer_pos
	am
	inc		; to avoid 0 as slotnumber
	outs $d    ; Write to Port $0D

	li $20 ; light green
	lr R1,a
	li $c0  ; Only bkg
	lr R0,a  
	JSR save_clear_screen

	dci menu_text4
	li menu_text1_start_x
	lr R1,a
	li menu_text1_start_y
	lr R2,a
	JSR text_out_upper
	dci menu_text4a
	li menu_text1_start_x
	lr R1,a
	li menu_text1_start_y+8
	lr R2,a
	JSR text_out_upper

	dci menu_text5
	li menu_text1_start_x
	lr R1,a
	li menu_text1_start_y+20
	lr R2,a
	JSR text_out_upper
	dci menu_text5a
	li menu_text1_start_x
	lr R1,a
	li menu_text1_start_y+28
	lr R2,a
	JSR text_out_upper

	dci menu_text6
	li menu_text1_start_x
	lr R1,a
	li menu_text1_start_y+40
	lr R2,a
	JSR text_out_upper

endless:
	DELAY 1
	jmp endless


draw_pointer:
	SUBFUNC
	li menu_pointer_start_x
	lr R1,a
	dci pointer_pos
	lm
	sl 1
	sl 1
	sl 1
	ai menu_text1_start_y
	lr R2,a
   	dci pointer_text
	JSR text_out_upper
	RTS

clear_pointer:
	SUBFUNC
	li menu_pointer_start_x
	lr R1,a
	dci pointer_pos
	lm
	sl 1
	sl 1
	sl 1
	ai menu_text1_start_y
	lr R2,a
   	dci pointer_clear
	JSR text_out_upper
	RTS


get_joystick:
	SUBFUNC
	; Taken from VesWiki
wait.4.controller.input:
	; see if one of the hand controllers has moved
	clr						; clear accumulator 
	outs	0					; enable input from both hand controllers
	outs	1					; clear latch of port of right hand controller
	outs	4					; clear latch of port of left hand controller
	ins	1			 		; fetch inverted data from right hand controller
	com						; invert controller data (a %1 now means active)
	bnz	wait.4.controller.input.end		; if no movement then input is 0 -> no branch
	; check the other controller
	ins	4					; fetch inverted data from left hand controller
	com						; invert controller data (if bit is 1 it means active)
	bz	wait.4.controller.input			; if there's no indata repeat

wait.4.controller.input.end:

	lr R0,a		; store it R0

	RTS

get_joystick_no_wait:
	SUBFUNC
	; Taken from VesWiki
wait.4.controller.input2:
	; see if one of the hand controllers has moved
	clr						; clear accumulator 
	outs	0					; enable input from both hand controllers
	outs	1					; clear latch of port of right hand controller
	outs	4					; clear latch of port of left hand controller
	ins	1			 		; fetch inverted data from right hand controller
	com						; invert controller data (a %1 now means active)
	bnz	wait.4.controller.input2.end		; if no movement then input is 0 -> no branch
	; check the other controller
	ins	4					; fetch inverted data from left hand controller
	com						; invert controller data (if bit is 1 it means active)

wait.4.controller.input2.end:

	lr R0,a		; store it R0

	RTS


fill1:
	.byte menu_area1_x,menu_area1_y,menu_area1_x2,menu_area1_y2,menu_area1_color

fill1a:
	.byte menu_area1a_x,menu_area1a_y,menu_area1a_x2,menu_area1a_y2,menu_area1a_color

fill2:
	.byte menu_area2_x,menu_area2_y,menu_area2_x2,menu_area2_y2,menu_area2_color

fill3:
	.byte menu_area3_x,menu_area3_y,menu_area3_x2,menu_area3_y2,menu_area3_color

	; increment is done by 2
	;align $02
	;include "../music/music_data.asm"
menu1:	
	include "logo_menu.asm"
charset:	
	include "logo_charset.asm"
	
	align 256
char_offset:
	    ; x-off,y-off,size,color
		; x-off is 3+(x-pos/8)
space_off:
	.byte 23,18,4,$80
excl_off:
	.byte 7,18,2,$80
qoute_off:
	.byte 9,18,4,$80

hash_off:				; menu-arrow
	.byte 17,24,7,$80
dollar_off:
	.byte 23,18,4,$80
percent_off:      ; up arrow
	.byte 11,24,6,$80
and_off:         ;  down arrow   
	.byte 13,24,6,$80
single_qoute_off:
	.byte 23,18,4,$80
para_open_off:   ; left arrow
	.byte 7,24,4,$80
para_close_off:  ; right arrow
	.byte 9,24,4,$80

aster_off:
	.byte 11,18,6,$80
plus_off:
	.byte 5,18,4,$80
colon_off:
	.byte 19,18,4,$80
minus_off:
	.byte 3,18,4,$80
dot_off:
	.byte 17,18,4,$80
slash_off:
	.byte 23,18,4,$80


0_off:
	.byte 7,12,4,$80
1_off:
	.byte 9,12,4,$80
2_off:
	.byte 11,12,5,$80
3_off:
	.byte 13,12,5,$80
4_off:
	.byte 15,12,4,$80
5_off:
	.byte 17,12,4,$80
6_off:
	.byte 19,12,4,$80
7_off:
	.byte 21,12,4,$80
8_off:
	.byte 23,12,4,$80
9_off:
	.byte 25,12,4,$80
doedot_off:
	.byte 21,18,4,$80

semicol_off:			;empty
	.byte 23,18,4,$80 
less_off:			
	.byte 5,24,4,$80 
equal_off:			
	.byte 3,24,4,$80 
greater_off:			
	.byte 14,18,4,$80 

quest_off:
	.byte 13,18,4,$80

alph_off:  ; empty
	.byte 23,18,4,$80

a_off:
	.byte 3,0,4,$80
b_off:
	.byte 5,0,4,$80
c_off:
	.byte 7,0,4,$80
d_off:
	.byte 9,0,4,$80
e_off:
	.byte 11,0,4,$80
f_off:
	.byte 13,0,4,$80
g_off:
	.byte 15,0,5,$80
h_off:
	.byte 17,0,4,$80
i_off:
	.byte 19,0,4,$80
j_off:
	.byte 21,0,4,$80
k_off:
	.byte 23,0,4,$80
l_off:
	.byte 25,0,4,$80
m_off:
	.byte 3,6,6,$80
n_off:
	.byte 5,6,5,$80
o_off:
	.byte 7,6,5,$80
p_off:
	.byte 9,6,4,$80
q_off:
	.byte 11,6,5,$80
r_off:
	.byte 13,6,4,$80
s_off:
	.byte 15,6,4,$80
t_off:
	.byte 17,6,4,$80
u_off:
	.byte 19,6,5,$80
v_off:
	.byte 21,6,4,$80
w_off:
	.byte 23,6,6,$80
x_off:
	.byte 25,6,4,$80
y_off:
	.byte 3,12,4,$80
z_off:
	.byte 5,12,4,$80

undsc_off:
	.byte 15,18,4,$80

	align 32
menu_text1:
	.byte "USE JOY "
	.byte 0
menu_text1a:
	.byte arrow_left
	.byte " "
	.byte arrow_right
	.byte " PAGE"
	.byte 0
menu_text2:
    .byte arrow_up,arrow_down	
	.byte " ENTRY"
	.byte 0
menu_text3:	
	.byte "PUSH TO START"
	.byte 0

menu_text4:	
	.byte "PRESS RESET TO "
	.byte 0

menu_text4a:	
	.byte "    START GAME"
	.byte 0


menu_text5:	
	.byte "TWICE RESET IN "
	.byte 0

menu_text5a:	
	.byte "   2 SEC FOR MENU"
	.byte 0

menu_text6:	
	.byte "BENSON * TRSI"
	.byte 0


pointer_text:
	.byte arrow_menu
	.byte 0

pointer_clear:
	.byte " "
	.byte 0

  IFCONST DEBUG
	align 256
cart_text:
	.byte "CHANNEL T TRSI 2026 !"
	.byte 0
	align 32
	.byte "SCHACH" 
	.byte 0
	align 32
	.byte "PANZERSCHLACHT" 
	.byte 0
	align 32
	.byte "TENNIS * EISHOCKEY" 
	.byte 0
	align 32
	.byte "123 DOE !" 
	.byte 0
	align 32
	.byte "FULLNAME WITH 21 CHAR" 
	.byte 0
	align 32
	.byte 24		; we store highest number of pages here (counted from 0, in steps of 8)
	.byte 0

	align 32
	.byte "DUMMY-ENTRY" 
	.byte 0

	; next page
	align 32
	.byte "AUTORENNEN" 
	.byte 0
	align 32
	.byte "SPACE INVADERS" 
	.byte 0
	align 32
	.byte "KISTEN STAPELN" 
	.byte 0
	align 32
	.byte "SPACE OUTVADERS" 
	.byte 0
	align 32
	.byte "ZU FUSS RENNEN" 
	.byte 0
	align 32
	.byte "BASIC PROGRAMMIEREN" 
	.byte 0
	align 32
	.byte "DUMMY-ENTRY" 
	.byte 0

	align 32
	.byte "DUMMY-ENTRY" 
	.byte 0

    ; next page  , is empty
	; next page
	align 32
	.byte "FAHRRADRENNEN" 
	.byte 0
	align 32
	.byte "MEGADEMO" 
	.byte 0
	align 32
	.byte "KISTEN WEGRAEUMEN" 
	.byte 0
	align 32
	.byte 0
	align 32
	.byte 0
	align 32
	.byte 0

  ELSE
cart_text = $2900    ; module will store texts here
  ENDIF

	include	"Ves.h"	
    include "save_jsr.inc"
    include "mem.inc"
    include "plot.inc"
    include "helper.inc"

;===========================================================================
; Signature 
;===========================================================================

signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature

