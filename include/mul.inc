mul:
    ;!MACRO mul {
    ;.MULTAB1  = MULTAB
    ;.MULTAB2  = .MULTAB1+$0200
    ;.MULTAB3  = .MULTAB2+$0200
    ;.MULTAB4  = .MULTAB3+$0200
    ;     ;A/X = A * Y (X LOW)
    ;     STA .MULZP1+1
    ;     STA .MULZP2+1
    ;     EOR #$FF
    ;     STA .MULZP3+1
    ;     STA .MULZP4+1
    ;     clc
;.MULZP1
    ;     LDA .MULTAB1,Y
;.MULZP3
    ;     adc .MULTAB3,Y
    ;     TAX
;.MULZP2
    ;     LDA .MULTAB2,Y
;.MULZP4
    ;     adc .MULTAB4,Y
;}

if
    ;r0 * r1
    ; build MULTAB3 + (r0 ^ $ff) + r1
    lr a,0              ;load r0
    com                 ;negate
    as 1                ;add r1
    lr ql,a             ; -> low byte of table
    li MULTAB3 / $100   ;high byte
    lnk                 ; carryover
    lr qu,a             ; high byte
    lr dc,q             ; copy to dc
    lr h,dc             ; copy to h


    ; build MULTAB1 + r0 + r1

    lr a,0              ;load r0
    as 1                ;add r1
    lr ql,a             ; -> low byte of table
    li MULTAB1 / $100   ;high byte
    lnk                 ;carryover
    lr qu,a             ; high byte

    ; calculate low byte
    lr dc,q             ; dc0 = q
    lm                  ; load memory
    lr dc,h             ; dc0 = h
    am                  ; add
    lr j,w              ; store carry to j
    lr 0,a              ; store result low to a
    
    ; calculate high byte
    lr a,qu             ; set q to multab2
    ai (MULTAB2 - MULTAB1) / $100
    lr qu,a
    
    lr dc,q             ; load value from multab
    lm
    lr 1,a              ; store temporary to r0
    
    lr dc,h             ; copy h to dc0
    lr q,dc             ; copy dc0 to q
    lr a,qu             ; set q to multab4
    ai (MULTAB4 - MULTAB3) / $100
    lr qu,a             ; q point now to multab4 entry
    lr dc,q             ; dc0 = q
    lr w,j              ; reload carry
    lr a,1              ; load temporary result
    lnk                 ; add carry
    am                  ; add (dc0)
    lr 1,a              ; store result to r1
    pop


else
    ;r0 * r1
    ; build MULTAB3 + (r0 ^ $ff) + r1
    lr a,0              ;load r0
    com                 ;negate
    as 1                ;add r1
    lr ql,a             ; -> low byte of table
    li MULTAB3 / $100   ;high byte
    lnk                 ; carryover
    lr qu,a             ; high byte
    lr dc,q             ; copy to dc
    lm
    lr 2,a
    lr a,qu
    ai (MULTAB4 - MULTAB3) / $100
    lr qu,a
    lr dc,q             ; copy to dc
    lm
    lr 3,a


    ; build MULTAB1 + r0 + r1

    lr a,0              ;load r0
    as 1                ;add r1
    lr ql,a             ; -> low byte of table
    li MULTAB1 / $100   ;high byte
    lnk                 ;carryover
    lr qu,a             ; high byte

    ; calculate low byte
    lr dc,q             ; dc0 = q
    lm                  ; load memory
    as 2                ; add
    lr j,w              ; store carry to j
    lr 2,a              ; store result low to a
    
    ; calculate high byte
    lr a,qu             ; set q to multab2
    ai (MULTAB2 - MULTAB1) / $100
    lr qu,a
    
    lr dc,q             ; load value from multab
    lm
    lr w,j              ; reload carry
    lnk
    as 3
    lr 3,a
    pop
endif

    align $100

MULTAB:
    incbin "mul.tab"

MULTAB1  = MULTAB
MULTAB2  = MULTAB1+$0200
MULTAB3  = MULTAB2+$0200
MULTAB4  = MULTAB3+$0200


