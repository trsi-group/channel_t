
;USE_MEM_STACK = 1    ; uncomment this to use Stck in memory, instead of ISAR

    MAC JSR 
    di
    pi {1}
    ei
    ENDM

  IFCONST USE_MEM_STACK
    MAC SUBFUNC
    xdc
    dci stack_pointer
    lm
    ai $f8
    dci stack_pointer
    st
    lr HL,a
    li >stack_base
    lr HU,a
    lr dc,h        

    lr k,pc1
    lr a,ku
    st
    lr a,kl
    st
    xdc
    ei    
    ENDM
    
    MAC RTS
    di
    xdc
    dci stack_pointer
    lm
    lr HL,a
    li >stack_base
    lr HU,a
    lr dc,h    
    lm
    lr ku,a
    lm
    lr kl,a
    lr pc1,k
    dci stack_pointer
    lm
    ai 8
    dci stack_pointer
    st
    xdc
    pop    
    ENDM

  ELSE
    MAC SUBFUNC_NO_EI
    lr k,pc1
    lr a,ku
    lr d,a      ; (ISAR--) = a
    lr a,kl
    lr d,a      ; (ISAR--) = a
    ENDM
    
    MAC SUBFUNC
    SUBFUNC_NO_EI
    ei    
    ENDM
    
    MAC RTS
    di
    lr  a,i     ; only ISAR++ 
    lr  a,i     ; a = (ISAR++)
    lr kl,a
    lr  a,s     ; a = (ISAR)
    lr ku,a
    lr pc1,k
    pop
    ENDM
  ENDIF   
    
    

    MAC INIT_ISAR
    SETISAR $3f     ;init stack
    li $3a
    lr PORT_5_COPY,a
    ENDM
