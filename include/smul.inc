    ;!MACRO smul {
    ;.MULTAB2  = MULTAB_SHORT
    ;.MULTAB1  = .MULTAB2+$0100
    ;.MULTAB4  = .MULTAB1+$0100
    ;.MULTAB3  = .MULTAB4+$0100
    ;     ;A/X = A * Y (X LOW)
    ;     STA .MULZP1+1
    ;     STA .MULZP2+1
    ;     EOR #$7F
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


    MAC smul ; {3},{4}, {4} high = {1} * {2}, {5} used
               ;all values signed

    ;MULTAB2  = MULTAB_SHORT
    ;MULTAB1  = MULTAB2+$0100
    ;MULTAB4  = MULTAB1+$0100
    ;MULTAB3  = MULTAB4+$0100

    clr
    lr {5},a
    as {2}
    bp .positiv1
    com
    inc
    lr {2},a
    ds {5}
.positiv1 SET *
    clr
    as {1}
    bp .positiv2
    com
    inc
    lr {1},a
    ds {5}
.positiv2 SET *
    ; build MULTAB3 + ({1} ^ $7f) + {2}
                        ;a = r0
    xi $7f              ;negate
    as {2}              ;add r1
    lr hl,a             ; -> low byte of table
    li (MULTAB_SHORT+$300) / $100   ;high byte
    lr hu,a             ; high byte
    lr dc,h             ; copy to dc
    lm
    lr {3},a
    ds  hu              ; build MULTAB4 + ({1} ^ $7f) + {2}
    lr dc,h             ; copy to dc
    lm
    lr {4},a


    ; build MULTAB1 + r0 + r1

    lr a,{1}            ;load {1}
    as {2}              ;add {2}
    lr hl,a             ; -> low byte of table
    ds  hu              ; high byte MULTAB1

    ; calculate low byte
    lr dc,h             ; dc0 = h
    lm                  ; load memory
    as {3}              ; add
    lr j,w              ; store carry to j
    lr {3},a            ; store result low to a
    
    ; calculate high byte
    ds  hu              ; high byte MULTAB2
    lr  dc,h            ; load value from multab
    lm
    lr w,j              ; reload carry
    lnk
    as {4}
    lr {4},a
    
    lis 1
    ns {5}              ;and reg4 with a
    bz .positiv3
    
    lr a,{3}
    com
    ai 1
    lr {3},a
    lr a,{4}
    com
    lnk
    lr {4},a

.positiv3 SET *
    ENDM


