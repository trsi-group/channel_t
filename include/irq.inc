;---------------------------------------------------------------------------
; irq service . Bit 7 of address must be 0 , because its a timer irq 
; What the heck did that guys thought ....  
;---------------------------------------------------------------------------

	include "songplayer_new.inc"

TIMER_VALUE = $0e




irq_routine:
    lisu	    $30 >> 3
    lr d,a      ; (ISAR--) = a  ;save accu
    lr a,j      ;
    lr d,a      ; (ISAR--) = j  ; save j
    lr a,HL
    lr d,a      ; (ISAR--) = r10
    lr a,HU
    lr d,a      ; (ISAR--) = r11
    lr h,dc     ; get dc
    lr a,HL
    lr d,a      ; (ISAR--) = dc0_l
    lr a,HU
    lr d,a      ; (ISAR--) = dc0_h
    lisu	    $28 >> 3
    lr a,R0
    lr d,a      ; (ISAR--) = r0
    lr a,R1
    lr d,a      ; (ISAR--) = r1
    lr a,ql
    lr d,a      ; (ISAR--) = ql
    lr a,qu
    lr d,a      ; (ISAR--) = qu
                
    lr j,w
    
    SONGPLAYER

irq_end:        



    ; not sure if we have to reload the timer.
    ; documentation says yes, but it works without it

    li TIMER_VALUE  ; Counter tick of 63 for 50Hz
                    ; see counter to value translation table	
    outs $b  	     ;Timer count 
	li %00000011   ; enable timer-counter and irqs
	outs $a

    lr w,j

    lr a,i  ; dummy = (ISAR++)

    lisu	    $28 >> 3
    lr a,i  ; qu = (ISAR++)
    lr qu,a
    lr a,i  ; ql = (ISAR++)
    lr ql,a
    lr a,i  ; r1 = (ISAR++)
    lr R1,a
    lr a,i  ; r0 = (ISAR++)
    lr R0,a
    lisu	    $30 >> 3    
    lr a,i  ; dc0_h = (ISAR++)
    lr HU,a
    lr a,i  ; dc0_l = (ISAR++)
    lr HL,a
    lr dc,h
    lr a,i  ; HU = (ISAR++)
    lr HU,a 
    lr a,i  ; HL = (ISAR++)
    lr HL,a      
    lr a,i  ; j = (ISAR++)
    lr j,a
    lr a,s  ; a = (ISAR)
    lisu	    $38 >> 3

    ei   ; reenble irq
    pop


enable_timer:
    SUBFUNC

	; set IRQ vector 
	li >irq_routine
	outs $8
	li <irq_routine
	outs $9
	li TIMER_VALUE       ; Counter tick
                    ; see counter to value translation table
	outs $b  	     ;Timer count 
	li %00000011   ; enable timer-counter and irqs
	outs $a

	ei				; enable interrupts
	RTS

disable_timer:
    SUBFUNC

    li %00000000   ; disable timer-counter and irqs
    outs $a

	RTS
