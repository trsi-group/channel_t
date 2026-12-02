; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

reapeat_cube_count = 2    ; repeat m rotations
cube_frame_delay = 4      ; wait n Irqs per frame

CLEARSCREEN = 1

;LINETEST =1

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
	jmp anim_main

	include "irq.inc"
        include "register.inc"


anim_main:
	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer

cube_endless
        JSR cube_animation
	jmp cube_endless 

  ENDIF


cube_animation:
        SUBFUNC
        dci repeat		; clear repeat
	clr
	st

    IFCONST CLEARSCREEN    
        li $80
        lr 0,a
        li $00
        lr 1,a
        JSR save_clear_screen 
    ELSE
        dci logo_cube
	JSR	paint_picture
    ENDIF 


    IFCONST LINETEST
        li $c0
        lr R4,a
        li $40
        lr R5,a
        dci cube_const 
        lm
        lr R0,a
        lm
        lr R1,a
        plot_fast_save R5,R0,R1,PORT_5_COPY
        lm
        lr R2,a
        lm
        lr R3,a
        plot_fast_save R5,R2,R3,PORT_5_COPY
        JSR draw_line


        RTS   

cube_const:
        ;.byte  100,10,20,30  ; case 1
        ;.byte  100,30,20,10  ; case 2
        ;.byte  10,50,20,10   ; case 3
        ;.byte  30,45,10,10    ; case 4
        ;.byte  100,10,20,10   ; case 1 - flat 
        .byte   10,50,10,7    ; case 3 - vertical

        ENDIF
cube_start:
        dci cube_dots 
        xdc     ; store it in DC1        
        dci cube_dots 
cube_next_frame:        
        xdc
        li $c0
        lr R4,a
        JSR cube_anim   ; draw the frame
        lis cube_frame_delay
        lr R5,a
cube_wait_frame:        
        JSR wait_for_interrupt
        ds R5
        bnz cube_wait_frame
        xdc             ; fetch DC1
        li $80
        lr R4,a
        JSR cube_anim_clr   ; clear the frame
        lr a,R0
        ci $ff    ; Anim End ?
        bnz cube_next_frame        
  IFCONST STANDALONE

	RTS

  ELSE
	dci repeat
	li 1
	am
	dci repeat
	st
	ci reapeat_cube_count
	bz  cube_now_out
	jmp cube_start
cube_now_out
	RTS
  ENDIF


cube_anim: 
        SUBFUNC
next_line:        
        lm    
        ci $fd
        bc draw_cube
        lr R0,a
        RTS
draw_cube:
        lr R0,A
        lm
        lr R4,a  ; upper two bits of Y0 hold the color of the line
        ni $3f
        lr R1,a
        lm
        lr R2,a
        lm
        lr R3,a
        JSR draw_line
        jmp next_line 


cube_anim_clr: 
        SUBFUNC
next_line_clr:        
        lm    
        ci $fd
        bc clear_cube
        lr R0,a
        RTS
clear_cube:
        lr R0,A
        lm
                 ; upper two bits of Y0 hold the color of the line
        ni $3f
        lr R1,a
        lm
        lr R2,a
        lm
        lr R3,a
        JSR draw_line
        jmp next_line_clr 


        ; draws line on screen , awaits x1,y1 in R0,R1 and x2,y2 in R2,R3 . R4 holds color
        ; destroys R5,R6,R7
draw_line:
        SUBFUNC
        ; add complement of y2 to y1 to check which is greater
        lr a,R3 
        com
        as R1
        bc nolineswap_y
        com
nolineswap_y:      
        lr R5,a   ; store it as dy

        lr a,R2
        com
        as R0
        bc nolineswap_x
        com
nolineswap_x:        
        lr R6,a   ; store it as dx
        com
        as R5
        bnc x_loop
        jmp linedygreater

x_loop:  ; check if we have to dec R1 ( easy) , or add 1 to it ( no inc :( )
        lr a,R6   ; get dx      
        lr R7,a   ; and store it R7 as worker

        ; add complement of y2 to y1 to check which is greater
        lr a,R3
        com
        as R1
        bc dx_up_loop


        ; case 1 , X2>x1 and y2>y1 and dx>dy        
dx_down_loop: 
        plot_fast_save R4,R0,R1,PORT_5_COPY
        plotwait_short
        ds R0      ; dec x-coord 
        lr a, R0
        com
        as R2
        bc x_end   ; line done

        lr a,R5    ; check for y-stepping
        ci 0
        bz dx_down_loop  ; flat line
        com        
        as R7
        lr R7,a
        bc dx_down_loop        
        as R6
        lr R7,a        
        lis 1
        as R1
        lr R1,a
        br dx_down_loop

x_end: 
        RTS


        ; case 2 , X2>x1 and y2<y1 and dx>dy        
dx_up_loop:
        plot_fast_save R4,R0,R1,PORT_5_COPY
        plotwait_short
        ds R0      ; dec x-coord
        lr a, R0
        com
        as R2
        bc x_end   ; line done

        lr a,R5    ; check for y-stepping
        com
        as R7
        lr R7,a
        bc dx_up_loop
        ds R1
        as R6
        lr R7,a
        br dx_up_loop

linedygreater:
       ; check if we have to dec R0 ( easy) , or add 1 to it ( no inc :( )
        lr a,R5   ; get dy      
        lr R7,a   ; and put it to R7 as worker

        ; add complement of y2 to y1 to check which is greater
        lr a,R2
        com
        as R0
        bc dy_up_loop

        ; case 3 , y2>y1 X2<x1 and dy>dx        
dy_down_loop:
        plot_fast_save R4,R0,R1,PORT_5_COPY
        plotwait_short
        ds R1      ; dec y-coord
        lr a, R1
        com
        as R3
        bc y_end   ; line done

        lr a,R6    ; check for y-stepping
        ci 0
        bz dy_down_loop ; vertical line
        com
        as R7
        lr R7,a
        bc dy_down_loop
        as R5
        lr R7,a
        lis 1
        as R0
        lr R0,a
        br dy_down_loop

y_end:
        RTS

dy_up_loop:
        ; case 4 , y2>y1 X2>x1 and dy>dx        
        plot_fast_save R4,R0,R1,PORT_5_COPY
        plotwait_short
        ds R1      ; dec y-coord
        lr a, R1
        com
        as R3
        bc y_end   ; line done

        lr a,R6    ; check for y-stepping
        com        
        as R7
        lr R7,a
        bc dy_up_loop
        as R5
        lr R7,a
        ds R0
        br dy_up_loop


; --------------------------------------------------
        
    IFCONST STANDALONE
    ; increment is done by 2
    align $02
    include "../music/music_data.asm"


    include "Ves.h"
    include "save_jsr.inc"
    include "mem.inc"
    include "plot.inc"
    include "helper.inc"

   org $3000   

cube_dots:
        include "cube_dots.asm"

;===========================================================================
; Signature
;===========================================================================


signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature

  ENDIF
