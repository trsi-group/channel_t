        include "smul.inc"
        include "sincos.inc"

smul_test:
        li 64
        lr 0,a
        li 32
        lr 1,a
        clr
        lr 2,a
loop:       
        cos 2,3
        smul 3,1,4,5,6
        sin_fast 2,4
        smul 4,1,6,7,8
        lr a,7
        com
        inc
        as 5
        as 0
        lr 5,a

        sin_fast 2,3
        smul 3,1,4,6,7
        cos_fast 2,4
        smul 4,1,7,8,12
        lr a,8
        as 6
        as 1
        lr 6,a
        
        plot_fast 0,5,6
        
        lr a,2
        ai 1
        lr 2,a
        bz loop_end
loop_cont:
        jmp loop
loop_end:
        lr a,0
        ai $ff
        lr 0,a
        ci 32
        bnz loop_cont
        pop
