
; TRSIs Channel F Cartridge Demo
; Displays a logo with changing palettes
	processor f8

;===========================================================================
; VES Header
;===========================================================================

	include	"Ves.h"	
    include "save_jsr.inc"
	include "mem.inc"
    include "register.inc"


;===========================================================================
; Configuration
;===========================================================================

game_size		=	64			; game size in kilobytes

greetz_delay = 140
chicken_delay = 140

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

;---------------------------------------------------------------------------
; Main Program 
;---------------------------------------------------------------------------

main:
    ;jmp endpart

	jmp $3000

	include "irq.inc"

chicken:
	include "logo_chicken.asm"	

werner:
    include "werner/werner.asm"
werner_bg:
    include "werner/werner_bg.asm"
	
intro1:	
	include "intro/logo_intro.asm"
intro2:	
	include "intro/logo_intro2.asm"

ROM_end:
    org $2800  ; RAM Start
	 .byte 0

	org $3000	

	INIT_ISAR			   ; Setup Stackpointer

    INIT_MUSIC_POINTER
         

	JSR enable_timer
	; JSR save_clear_screen ; Bareffect does fullscreen picture, so leave thsi out


	JSR intro_picture 

    JSR animplayer_starfield

    JSR werner_animation

	dci chicken
	JSR	paint_picture
	li chicken_delay
        lr R5,a
	JSR picture_delay

	JSR bareffect_effect 

	clr 					; R1=0 first pic ,R1=2 second pic ,R1=3 third pic 
	lr R1,A			
	JSR pirate_animation
	
        JSR animplayer_tunnel

	lis 2 					; R1=0 first pic ,R1=2 second pic ,R1=3 third pic 
	lr R1,A			
	JSR pirate_animation

        JSR circle_part

	JSR credits_animation

	JSR invaders_animation

	JSR cycle_effect

	lis 3 					; R1=0 first pic ,R1=2 second pic ,R1=3 third pic 
	lr R1,A			
	JSR pirate_animation

	JSR cube_animation

	JSR halloween_animation

	dci greetz
	JSR	paint_picture
	li  greetz_delay
        lr  R5,a
	JSR picture_delay


endpart:
	include "endpart/endpart.asm"

endless:
	jmp endless

picture_delay:
	SUBFUNC	
picture_wait_loop1:
	JSR wait_for_interrupt
        ds R5
	bnz picture_wait_loop1
	RTS  


	include "plot.inc"
	include "helper.inc"


	include "tunnel/animplayer_tunnel.asm"

tunnel:
	include "tunnel/tunnel.asm"
tunnel_bg:	
	include "tunnel/tunnel_bg.asm"	

pirates:
	include "pirate/arghh_pirat.asm"
pirate1:	
	include "pirate/logo_pirate1.asm"
pirate2:	
	include "pirate/logo_pirate2.asm"
pirate3:	
	include "pirate/logo_pirate3.asm"	
	
	include "credits/credits.asm"
credits1:	
	include "logo_credits1.asm"
credits2:	
	include "logo_credits2.asm"
credits3:	
	include "logo_credits3.asm"	
credits4:	
	include "logo_credits4.asm"	
credits6:	
	include "logo_credits6.asm"	

   include "animplayer_starfield.asm"
starfield:    
   include "starfield.asm"

   include "halloween/halloween.asm"

halloween1:	
	include "halloween/logo_halloween1.asm"
halloween2:	
	include "halloween/logo_halloween2.asm"
halloween3:	
	include "halloween/logo_halloween3.asm"
halloween4:	
	include "halloween/logo_halloween4.asm"
halloween5:	
	include "halloween/logo_halloween5.asm"
halloween6:	
	include "halloween/logo_halloween6.asm"
halloween7:	
	include "halloween/logo_halloween7.asm"

    include "werner/animplayer_werner.asm"


	include "intro/intro.asm"


	include "cycle/cycle.asm"
cycle1:	
	include "logo_cycle.asm"	

	include "bareffect/bareffect.asm"

    include "circle/circle.asm"

	include "cube/animplayer_cube.asm"
cube_dots:
    include "cube/cube_dots.asm"

		; increment is done by 2
	align $02
	include "../music/music_data.asm"
greetz:
	include "logo_greetz.asm"	



	include "invaders.asm"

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

barlogo:
	include "barlogo.asm"

signature:
            ;1234567890ABCDEF0
	.byte	"   TRSI in 2025  "	; 16-byte signature


