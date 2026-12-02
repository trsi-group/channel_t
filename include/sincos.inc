    MAC sin ; {2} = sin {1}
        lr a, {1}
        lr ql,a
        li sintab_base / $100
        lr qu,a
        lr dc0,q
        lm
        lr {2},a
    ENDM

    MAC sin_fast ; {2} = sin {1}, qu == sintab_base / $100
        lr a, {1}
        lr ql,a
        lr dc0,q
        lm
        lr {2},a
    ENDM

    MAC sin_fast_a ; a = sin {1}, qu == sintab_base / $100
        lr ql,a
        lr dc0,q
        lm
        lr {2},a
    ENDM

    MAC cos ; {2} = sin {1}
        lr a,{1}
        ai $40
        lr ql,a
        li sintab_base / $100
        lr qu,a
        lr dc0,q
        lm
        lr {2},a
    ENDM

    MAC cos_fast ; {2} = sin {1}, qu == sintab_base / $100
        lr a,{1}
        ai $40
        lr ql,a
        lr dc0,q
        lm
        lr {2},a
    ENDM

    MAC cos_fast_a ; a = sin {1}, qu == sintab_base / $100
        lr a,{1}
        ai $40
        lr ql,a
        lr dc0,q
        lm
    ENDM


    
