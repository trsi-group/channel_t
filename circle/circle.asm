; TRSIs Channel F Cartridge Demo
; Displays tunnel
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

PORT_5_COPY = 8     ;register 8


        include "register.inc"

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
	jmp circle_main

	include "irq.inc"
        include "register.inc"

circle_main:
	INIT_ISAR			   ; Setup Stackpointer
	INIT_MUSIC_POINTER
	JSR enable_timer   
circle_anim:
        JSR circle_part
	jmp circle_anim

  ENDIF

CIR_XT = 0
CIR_YT = 1

;reused
D_LO = CIR_XT
D_HI = CIR_YT

CIRCLE_COLOR = 2

CIR_XC = 3
CIR_X = 4
CIR_YC = 5
CIR_Y = 6
CIR_R = 7

circle_part:
    SUBFUNC
    li $c0
    lr R0,a
    li $40
    lr R1,a
    JSR save_clear_screen

    lis 0
    lr qu,a
    lis 3
    lr CIRCLE_COLOR,a
circle_part_2:
    lr a,qu
    lr CIR_R,a
    li 57/2
    lr CIR_YC,a
    li 102/2
    lr CIR_XC,a
    JSR circleBres
    
    li $c0
    as CIRCLE_COLOR
    lr CIRCLE_COLOR,a

    lr a,qu
    ai $20
    lr CIR_R,a
    li 57/2
    lr CIR_YC,a
    li 102/2
    lr CIR_XC,a
    JSR circleBres
    
    li $40
    as CIRCLE_COLOR
    lr CIRCLE_COLOR,a

    lr a,qu
    inc
    ci $20
    bnz cl4


    li $41
    as CIRCLE_COLOR
    lr CIRCLE_COLOR,a

    lis 0
cl4:
    lr qu,a
    lr a,CIRCLE_COLOR
    ni $7
    bnz circle_part_2

    RTS 
    


;// Function to put pixels
;// at subsequence points
;void drawCircle(int xc, int yc, int x, int y){
;    putpixel(xc+x, yc+y, RED);
;    putpixel(xc-x, yc+y, RED);
;    putpixel(xc-x, yc-y, RED);
;    putpixel(xc+x, yc-y, RED);
;    putpixel(xc+y, yc+x, RED);
;    putpixel(xc-y, yc+x, RED);
;    putpixel(xc+y, yc-x, RED);
;    putpixel(xc-y, yc-x, RED);
;}

DrawCircle:
        SUBFUNC
        
        ;CIR_XT and CIR_YT saved

        lr a,CIR_XT
        lr d,a
        lr a,CIR_YT
        lr d,a

        lr a,CIR_X
        as CIR_XC
        ci 102
        bnc no_plot1
        lr CIR_XT,a
        lr a,CIR_Y
        as CIR_YC
        ci 57
        bnc no_plot2
        lr CIR_YT,a         
        plot_fast_save CIRCLE_COLOR,CIR_XT, CIR_YT,PORT_5_COPY
        plotwait
no_plot1:

        lr a,CIR_X
        com
        inc
        as CIR_XC
        ci 102
        bnc no_plot3
        lr CIR_XT,a
        plot_fast_save CIRCLE_COLOR,CIR_XT, CIR_YT,PORT_5_COPY
        plotwait
no_plot2:

        lr a,CIR_Y
        com
        inc
        as CIR_YC
        ci 57
        bnc no_plot4
        lr CIR_YT,a
        plot_fast_save CIRCLE_COLOR,CIR_XT, CIR_YT,PORT_5_COPY
        plotwait
no_plot3:

        lr a,CIR_X
        as CIR_XC
        lr CIR_XT,a
        ci 102
        bnc no_plot4
        
        plot_fast_save CIRCLE_COLOR,CIR_XT, CIR_YT,PORT_5_COPY
        plotwait
no_plot4:

        lr a,CIR_Y
        as CIR_XC
        lr CIR_XT,a
        ci 102
        bnc no_plot5
        lr a,CIR_X
        as CIR_YC
        ci 57
        bnc no_plot6
        lr CIR_YT,a         
        plot_fast_save CIRCLE_COLOR,CIR_XT, CIR_YT,PORT_5_COPY
        plotwait
no_plot5:

        lr a,CIR_Y
        com
        inc
        as CIR_XC
        ci 102
        bnc no_plot7
        lr CIR_XT,a
        plot_fast_save CIRCLE_COLOR,CIR_XT, CIR_YT,PORT_5_COPY
        plotwait
no_plot6:

        lr a,CIR_X
        com
        inc
        as CIR_YC
        ci 57
        bnc no_plot8
        lr CIR_YT,a
        plot_fast_save CIRCLE_COLOR,CIR_XT, CIR_YT,PORT_5_COPY
        plotwait
no_plot7:

        lr a,CIR_Y
        as CIR_XC
        ci 102
        bnc no_plot8
        lr CIR_XT,a
        plot_fast_save CIRCLE_COLOR,CIR_XT, CIR_YT,PORT_5_COPY

no_plot8:
        lr a,i  ;only pop
        lr a,i
        lr CIR_YT,a
        lr a,s
        lr CIR_XT,a
        RTS
        
;// Function for circle-generation
;// using Bresenham's algorithm
;void circleBres(int xc, int yc, int r){
;    int x = 0, y = r;
;    int d = 3 - 2 * r;
;    drawCircle(xc, yc, x, y);
;    while (y >= x){
;      
;        // check for decision parameter
;        // and correspondingly 
;        // update d, y
;        if (d > 0) {
;            y--; 
;            d = d + 4 * (x - y) + 10;
;        }
;        else
;            d = d + 4 * x + 6;
;
;        // Increment x after updating decision parameter
;        x++;
;        
;        // Draw the circle using the new coordinates
;        drawCircle(xc, yc, x, y);
;        delay(50);
;    }
;}

circleBres:
        SUBFUNC
        ; d = 3
        lis 3
        lr D_LO,a
        clr
        lr CIR_X,a
        lr a,CIR_R
        lr CIR_Y,a
        
        ;d = 3 - 2 * r;

        com     ; -r
        inc
        as D_LO
        lr D_LO,a
        clr
        lnk
        lr D_HI,a
        ds D_HI
        
        JSR DrawCircle
circle_while_loop:
        ;y >= x ?
        lr a,CIR_X
        com
        inc
        as CIR_Y
        bm circle_while_loop_end
        
        ;if (d > 0) {
        clr
        xs D_HI
        bm circle_d_negativ
        
        ds  CIR_Y       ;y--
        JSR DrawCircle

        ; d = d + 4 * (x - y) + 10;
        ;(x - y)
        lr a,CIR_Y
        com
        inc
        as CIR_X
        bc circle_x_y_positiv
        ;high by correction
        ds D_HI
        ds D_HI
        ds D_HI
        ds D_HI
circle_x_y_positiv:
        ;add 4 times x-y
        lr ql,a
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a

        lr a,ql
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a

        lr a,ql
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a

        lr a,ql
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a

        ;+ 10
        li 10
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a
        jmp circle_d_positiv
        
circle_d_negativ:
        ;d = d + 4 * x + 6;
        
        lr a,CIR_X
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a

        ; 4 * x
        lr a,CIR_X
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a

        lr a,CIR_X
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a

        lr a,CIR_X
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a

        ; + 6
        lis 6
        as D_LO
        lr D_LO,a
        lr a,D_HI
        lnk
        lr D_HI,a
circle_d_positiv:
        ;x++;
        lis 1
        as CIR_X
        lr CIR_X,a
        
        JSR DrawCircle
        jmp circle_while_loop

circle_while_loop_end:
        RTS        
        

	IFCONST STANDALONE
	include	"Ves.h"	
	include "mem.inc"
        include "save_jsr.inc"
        include "plot.inc"
	include "helper.inc"
	; increment is done by 2
	align $02
	include "../music/music_data.asm"
	ENDIF
	
;===========================================================================
; Signature 
;===========================================================================

  IFCONST STANDALONE

signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature

  ENDIF
