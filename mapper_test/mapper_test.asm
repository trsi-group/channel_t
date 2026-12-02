; TRSIs Channel F Cartridge Demo
; Displays a logo with a walking bar
	
	processor f8

;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes


 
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
	jmp mapper_main

        include "register.inc"

mapper_main:

	    INIT_ISAR			   ; Setup Stackpointer
draw_line1:
      li 20      
      lr R2,a
line1a: 
      li 30     
      lr R3,a
      li $10
      lr R1,a
line1:      
      plot_fast_save R1,R2,R3,PORT_5_COPY
	    plotwait
      ds R3
      bnz line1
      ds R2
      bnz line1a
     

draw_line3:
      li 20      
      lr R2,a
line3a: 
      li 30     
      lr R3,a
      li $40
      lr R1,a
line3:      
      plot_fast_save R1,R2,R3,PORT_5_COPY
	    plotwait
      ds R3
      bnz line3
      ds R2
      bnz line3a
     
    
      clr
      lr PORT_5_COPY,a

draw_line2:
      li 30      
      lr R2,a
      li 30
      lr R3,a
      li $10
      lr R1,a
line2:      
      plot_fast_save R1,R2,R3,PORT_5_COPY
	    plotwait
      ds R3
      bnz line2

      jmp draw_line1


mapper_endless

        li $00                         ; map $10000 to $C000         
        outs $0c                       
        dci $c000
        lm
        lm

        li $80                         ; and back
        outs $0c                       
        lm
        lm


        li $02                         ; map $12000 to $C000         
        outs $0c                       
        lm
        lm


        li $12                         ; map $12000 to $D000         
        outs $0c                       
        dci $d000
        lm
        lm

        li $13                         ; map $13000 to $D000         
        outs $0c                       
        dci $d000
        lm
        lm

        li $90                         ; and back
        outs $0c                       
        lm
        lm



	jmp mapper_endless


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


;  org $c000
;  res $1000,$C0

;  org $d000
;  res $1000,$d0

;  org $e000
;  res $1000,$e0

;  org $f000
;  res $1000,$f0

;  org $10000
;  res $1000,$11

;  org $11000
;  res $1000,$22

;  org $12000
;  res $1000,$33

;  org $13000
;  res $1000,$44

;  org $14000
;  res $1000,$55


  ENDIF
