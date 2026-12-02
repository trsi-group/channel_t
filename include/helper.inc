wait_for_interrupt:
        SUBFUNC
        lr a,qu
        lr ku,a
        lr a,ql
        lr kl,a
        lr q,dc
wait_for_interrupt_again:        
        li $28
        lr ku,a
        lr pc1,k
wait_for_interrupt_loop:
        lr k,pc1
        lr a,ku
        ci $28
        bz wait_for_interrupt_loop
        dci music_timer
        lm
        ni $3
        bnz wait_for_interrupt_again
        lr dc,q

        lr a,ku
        lr qu,a
        lr a,kl
        lr ql,a
        RTS

save_clear_screen:
        ;in r0 color
        ;in r1 palette
        
        SUBFUNC
        clr
        lr R3,a
save_clear_screen_line_loop:
        clr
        lr R2,a
save_clear_screen_loop:
        plot_fast_save R0,R2,R3,PORT_5_COPY
        plotwait
        lr a,R2
        inc
        lr R2,a
        ci 104
        bnz save_clear_screen_loop
        li $7a
        lr R2,a
        plot_fast_save R1,R2,R3,PORT_5_COPY
        plotwait
        ds 2
        lr a,R1
        sl 1
        lr R4,a
        plot_fast_save R4,R2,R3,PORT_5_COPY
        plotwait
        lis 1
        as R3
        lr 3,a
        ci 58
        bnz save_clear_screen_line_loop
        RTS

save_clear_palette:
        ;in r1 palette
        
        SUBFUNC
        clr
        lr R3,a
save_clear_palette_loop:
        li $7a
        lr R2,a
        plot_fast_save 1,2,3,PORT_5_COPY
        plotwait
        ds R2
        lr a,R1
        sl 1
        lr R4,a
        plot_fast_save 4,2,3,PORT_5_COPY
        plotwait
        lis 1
        as R3
        lr R3,a
        ci 58
        bnz save_clear_palette_loop
        RTS
        
	MAC DELAY 
	li {1}
	lr R5,a
.delay1	
        LI   $00               ;$008f - parameter in R5, uses A
.dlyloop
        inc                 ;
        BNZ  .dlyloop          ;
        DS   R5                  ;
        BNZ  .delay1            ;
        ENDM


; increments the Ram -Address DC0 is pointing at , returns Val in Rx and A	
  MAC INC_MEM 

	lm
	inc
	lr {1},A
	li $ff
	adc
	lr A,{1}
	st

  ENDM	

   MAC INC_MEM_HOLD

	lm
	inc
	lr {1},A
	li $ff
	adc
	lr A,{1}
	st
	li $ff
	adc

  ENDM	

    MAC DEC_MEM 

	lm
	lr {1},A
	ds {1}
	li $ff
	adc
	lr A,{1}
	st

  ENDM	

    MAC DEC_MEM_HOLD 

	lm
	lr {1},A
	ds {1}
	li $ff
	adc
	lr A,{1}
	st
	li $ff
	adc


  ENDM	
