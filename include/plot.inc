;---------------;
; Plot Function ;
;---------------;

; plot out a single point on the screen
; uses three registers as "arguments"
; r1 = color
; r2 = x (to screen) (0-127)
; r3 = y (to screen) (0-63)
; Including parts outside the screen
;------------------------
; Valid colors
;------------------------
; green	= $00 (%00000000)
; red	= $40 (%01000000)
; blue	= $80 (%10000000)
; bkg	= $C0 (%11000000)
;------------------------


    MAC plot_fast ; {1}=color, {2}=x, {3}=y
	; set the color using r1
	lr	A, {1}
	outs	1					; Color is set by bit 6 and 7 only

	; set the column using r2
	lis	4
	as	{2}					; adjust the x coordinate
	com
	outs	4					; place inverted coordinate for x on port 4 (bit 7 not used)

	; set the row using r3
	lis	4
	as	{3}					; adjust the y coordinate
	com
	outs	5					; place inverted coordinate for y on port 5 (bit 6, 7 not used, those are for sound)

	; transfer data to the screen memory by toggling ARM
	lis	6
	sl	4
	outs	0					; %01100000, no controller inputs, set b5 ARM to 1
	sl	1
	outs	0					; %11000000, no controller inputs, b5 ARM = 0, b7 (N/C) is set to 1

    ENDM

    MAC plot_fast_save ; {1}=color, {2}=x, {3}=y {4}=shadow holds Soundbits
	; set the color using r1
	lr	A, {1}
	outs	1					; Color is set by bit 6 and 7 only

	; set the column using r2
	lis	4
	as	{2}					; adjust the x coordinate
	com
	outs	4					; place inverted coordinate for x on port 4 (bit 7 not used)

	di
	lr a,{4}
	ni $c0 
	lr {4},a
	; set the row using r3
	lis	4
	as	{3}					; adjust the y coordinate
	com
	ni $3f					; remove sound higher-bits
	xs {4}					; put into shadow register
	lr {4},a		
	outs	5					; place inverted coordinate for y on port 5 (bit 6, 7 not used, those are for sound)
	ei

	; transfer data to the screen memory by toggling ARM
	lis	6
	sl	4
	outs	0					; %01100000, no controller inputs, set b5 ARM to 1
	sl	1
	outs	0					; %11000000, no controller inputs, b5 ARM = 0, b7 (N/C) is set to 1

    ENDM

    MAC plotwait
	lis	6							; Small delay
.Delayplotwait:
	ai	$ff
	bnz	.Delayplotwait			; loop if not 0 (small delay)
    ENDM
    MAC plotwait_short
	lis	1							; Small delay
.Delayplotwait2:
	ai	$ff
 	bnz	.Delayplotwait2			; loop if not 0 (small delay)
    ENDM

	MAC set_color 
	; (R1,R3)
	; Awaits inverted palette in R1.
	; $c0 = B/W
	; $40 = Gray
	; $80 = Light Blue
	; $00 = Light green
        
        ; R7 trashed !

	; and Row in R3

	li $7a		; Load 122 as X Position in R2
	lr R2,A
        lr R7,a
        lr a,R1
        ci $80
        bnz .no_change_order
        ;change order to set color, so BW race condition
        li $40
        lr R1,a
        ds R2
        jmp .change_order
.no_change_order:
        ds R7
.change_order:
	plot_fast_save R1,R2,R3,PORT_5_COPY
	plotwait
	lr a,R1 	    ; Load color from R1 to A
	sl 1  	    ; Shift left 1 bits
	lr R1,a
	plot_fast_save R1,R7,R3,PORT_5_COPY
    plotwait
	ENDM


; Awaits pointer to inverted palette in DC0
set_palette:

	SUBFUNC

	clr  	; start at row 0
	lr R3,A
	li 1 ; for incrementing
	lr R0,a

.next_pal_row:
	; set the color using r1	
	lm
	lr R1,a ; store it in r1
	set_color
	; add 1 to row
	lr a,R3
	as 0
	lr R3,a
	ci 58
	bnz .next_pal_row

	RTS


plot_fast_for_paint_picture:
	SUBFUNC
        plot_fast_save 1,2,3,PORT_5_COPY
        RTS

; takes a pointer to the picture in DC0 and starting coloumn in R7 and starting row in R3
paint_picture_clip:
	SUBFUNC
        jmp paint_picture_in


; takes a pointer to the picture in DC0 and starts at 0,0

paint_picture:
	SUBFUNC
        clr        ;start y +x coordinate        
        lr R3,a
        lr R7,a   

paint_picture_in:
        lm
        lr R4,a
        lm
        lr R5,a
        
big_loop:
        ;set the palette
        li 121
        lr 2,a
        lm
        lr R1,a
        lr R6,a
        JSR plot_fast_for_paint_picture
        lr a,R6
        ;sl 1
        sl 1
        lr R1,a
        li 122
        lr R2,a
        JSR plot_fast_for_paint_picture
        
        ;send the data
        lr a,R4
        lr R6,a        
        lr a,R7        ;start x coordinate
        lr R2,a
little_loop:
        lm
        lr R1,a

        JSR plot_fast_for_paint_picture


        lr a,R2
        ai 1
        lr R2,a
        lr a,R6
        ai $ff
        lr R6,a
        bz little_loop_end
        
        lr a,R1
        sl 1
        sl 1
        lr R1,a

        JSR plot_fast_for_paint_picture

        lr a,R2
        ai 1
        lr R2,a
        lr a,R6
        ai $ff
        lr R6,a
        bz little_loop_end
        
        lr a,R1
        sl 1
        sl 1
        lr R1,a

        JSR plot_fast_for_paint_picture

        lr a,R2
        ai 1
        lr R2,a
        lr a,R6
        ai $ff
        lr R6,a
        bz little_loop_end
        
        lr a,R1
        sl 1
        sl 1
        lr R1,a

        JSR plot_fast_for_paint_picture

        lr a,R2
        ai 1
        lr R2,a
        lr a,R6
        ai $ff
        lr R6,a
        bnz little_loop
little_loop_end:
        lr a,R3
        ai 1
        lr R3,a
        
        lr a,R5
        ai $ff
        lr R5,a
        bnz big_loop
	RTS
