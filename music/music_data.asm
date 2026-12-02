        ; $c0 low
        ; $80 mid
        ; $40 high

    MAC LOW
        .byte $c0 + ({1}-1)
    ENDM

    MAC MID
        .byte $80 + ({1}-1)
    ENDM

    MAC HIGH
        .byte $40 + ({1}-1)
    ENDM

    MAC OFF
        .byte $0 + ({1}-1)
    ENDM

music_data:
        .word empty_fast
        
		; intro, TRSI logo
		.word pat03
		.word pat03
		.word pat03
		.word pat03
		.word pat03
		.word pat04

		; starfield
		.word pat05
		.word pat05
		.word pat05
		.word pat05

		; Werner
		.word pat01
		.word pat01
		.word pat01
		.word pat01
		.word pat01
		.word pat01b

		; chicken
		.word pat01
		.word pat01

		; channel t
		.word pat02
		.word pat02
		.word pat02
		.word pat02

		; monkey
		.word pat07
		.word pat01
		.word pat01b

		; videoplay 50
		.word pat12
		.word pat12b
		.word pat12c
		.word pat12
		.word pat12b
		.word pat12c

		; too much grog
		.word pat11
		.word pat06
		.word pat06

		; circles
		.word pat08
		.word pat08
		.word pat08
		.word pat08b

		; credits
		.word pat10
		.word pat10b
		.word pat10
		.word pat10c
		.word pat10
		.word pat10b
		.word pat10c

		; space invaders
		.word pat09
		.word pat09c
		.word pat09
		.word pat09b

		; island
		.word pat01
		.word pat01
		.word pat01b
		.word pat01
		.word pat01
		.word pat01b
		.word pat01
		.word pat01b

		; monkey disc
		.word pat06
		.word pat06
		.word pat06
		.word pat06

		; cube
		;.word pat10
		;.word pat10
		;.word pat10b
		;.word pat10
		;.word pat10
		;.word pat10c
		;.word pat10
                ;.word pat10b
		;.word pat10
		;.word pat10c


         .word pattern_galopp0
         .word pattern_galopp0
         .word pattern_galopp1
         .word pattern_galopp1
         .word pattern_galopp2
         .word pattern_galopp2
         .word pattern_galopp3
         .word pattern_galopp4
         .word pattern_galopp5
         .word pattern_galopp3
         .word pattern_galopp5
         .word pattern_galopp4
         .word pattern_galopp5
         .word pattern_galopp3
         .word pattern_galopp5
         ;.word pattern_chachacha
         ;.word pattern_chachacha2
         ;.word pattern_chachacha
         ;.word pattern_chachacha2

         .word pattern_chachacha3
         .word pattern_chachacha2
         .word pattern_chachacha3
         .word pattern_chachacha2


		; mario
		; greetins cu all
		.word pat09
		.word pat09
		.word pat09b
		.word pat09
		.word pat09c
		.word pat13

                .word empty
                .word empty
                .word empty
                .word empty
                .word empty
                .word empty



        ; .word pattern1
        ; .word pattern1
        ; .word pattern1
        ; .word pattern1
        ; .word pattern2
        ; .word pattern2
        ; .word pattern1
        ; .word pattern1

        ; .word pattern3
        ; .word pattern3
        ; .word pattern4
        ; .word pattern3
        ; .word pattern3
        ; .word pattern3
        ; .word pattern4
        ; .word pattern3

        ; .word pattern_galopp0
        ; .word pattern_galopp0
        ; .word pattern_galopp1
        ; .word pattern_galopp1
        ; .word pattern_galopp2
        ; .word pattern_galopp2
        ; .word pattern_galopp3
        ; .word pattern_galopp3
        ; .word pattern_galopp4
        ; .word pattern_galopp5
        ; .word pattern_galopp3
        ; .word pattern_galopp5
        ; .word pattern_galopp4
        ; .word pattern_galopp5
        ; .word pattern_galopp3
        ; .word pattern_galopp5

        ; .word pattern_chachacha
        ; .word pattern_chachacha2
        ; .word pattern_chachacha
        ; .word pattern_chachacha2

        ; .word pattern_chachacha3
        ; .word pattern_chachacha2
        ; .word pattern_chachacha3
        ; .word pattern_chachacha2

        ; .word pattern_galopp4
        ; .word pattern_galopp4
        ; .word pattern_galopp5
        ; .word pattern_galopp5
        ; .word pattern_galopp3
        ; .word pattern_galopp5
        ; .word pattern_galopp3
        ; .word pattern_galopp5
        ; .word pattern_galopp4
        ; .word pattern_galopp5

        ; .word pattern_pause
        ; .word pattern_pause
        ; .word pattern_pause_end
        ; .word pattern_pause_end
        ; .word pattern_pause_end2
        ; .word pattern_pause_end2

        ; .word pattern1
        ; .word pattern1
        ; .word pattern1
        ; .word pattern1
        ; .word pattern2
        ; .word pattern2
        ; .word pattern1
        ; .word pattern1

        ; .word pattern_chachacha
        ; .word pattern_chachacha2
        ; .word pattern_chachacha
        ; .word pattern_chachacha2

        ; .word pattern_chachacha3
        ; .word pattern_chachacha2
        ; .word pattern_chachacha3
        ; .word pattern_chachacha2

        ; .word pattern_galopp4
        ; .word pattern_galopp5
        ; .word pattern_galopp3
        ; .word pattern_galopp5

        ; .word empty
        ; .word monkey
        ; .word monkey
        ; .word monkey6
        ; .word monkey
        ; .word monkey3
        ; .word monkey3
        ; .word monkey4
        ; .word monkey4
        ; .word monkey5
        ; .word monkey5
        ; .word monkey7
        ; .word monkey5        
        ; .word monkey2
        ; .word monkey2
        ; .word monkey2
        ; .word monkey2

        ; .word empty_fast
        ; .word loud
        ; .word loud
        ; .word empty
        ; .word empty
        ; .word empty
        ; .word empty
        ; .word empty
        ; .word empty

        .word 0

empty:
        .byte 32
        .byte 32
        .byte 32
        .byte 32
        .byte 32
        .byte 32
empty_fast:
        .byte 32
        .byte 32
        .byte $ff

 
loud:
        LOW 2
        MID 2
        HIGH 2
        LOW 2
        
        MID 2
        HIGH 2
        LOW 2
        MID 2
        
        HIGH 2
        LOW 2
        MID 2
        HIGH 2
        
        LOW 2
        MID 2
        HIGH 2
        LOW 2
        
        MID 2
        HIGH 2
        LOW 2
        MID 2
        
        HIGH 2
        LOW 2
        MID 2
        HIGH 2
        
        LOW 2
        MID 2
        HIGH 2
        LOW 2
        
        MID 2
        HIGH 2
        LOW 2
        MID 2

        .byte $ff
 
pattern1:
        MID 32
        MID 32
        HIGH 48
        MID 16
        MID 32
        MID 32
        HIGH 32
        HIGH 32
        .byte $ff

pattern2:
        LOW 32
        LOW 32
        MID 48
        LOW 16
        LOW 32
        LOW 32
        MID 32
        MID 32
        .byte $ff

pattern3:
        MID 32
        MID 32
        LOW 2
        HIGH 2
        LOW 2
        HIGH 2        
        HIGH 40
        MID 16
        MID 32
        MID 32
        LOW 2
        HIGH 2
        LOW 2
        HIGH 2        
        HIGH 24
        LOW 2
        HIGH 2
        LOW 2
        HIGH 2        
        HIGH 24
        .byte $ff

pattern4:
        LOW 32
        LOW 32
        LOW 2
        MID 2
        LOW 2
        MID 2
        MID 40
        LOW 16
        LOW 32
        LOW 32
        LOW 2
        MID 2
        LOW 2
        MID 2
        MID 24
        LOW 2
        MID 2
        LOW 2
        MID 2
        MID 24
        .byte $ff


pattern_pause:
        LOW 2
        LOW 30
        LOW 32
        LOW 63
        .byte $01
        .byte 32
        .byte 32
        .byte 32
        .byte 32        
        .byte $ff

pattern_pause_end:
        LOW 2
        LOW 30
        LOW 32
        LOW 63
        .byte $01
        .byte 48
        HIGH 16
        MID 16
        HIGH 32 
        .byte $ff

pattern_pause_end2:
        LOW 2
        LOW 30
        LOW 32
        LOW 63
        .byte $01
        .byte 48
        MID 2
        HIGH 2
        .byte 12
        MID 2
        MID 2
        .byte 12
        MID 2
        HIGH 2
        .byte 28
        .byte $ff

pattern_galopp0:
        LOW 64
        HIGH 64
        .byte $ff

pattern_galopp1:
        LOW 16
        LOW 16
        LOW 32
        LOW 16
        LOW 16
        LOW 32
        .byte $ff

pattern_galopp2:
        LOW 16
        LOW 16
        MID 32
        LOW 16
        LOW 16
        MID 32
        .byte $ff

pattern_galopp3:
        LOW 16
        LOW 16
        HIGH 32
        LOW 16
        LOW 16
        HIGH 32
        .byte $ff

pattern_galopp4:
        LOW 16
        LOW 16
        HIGH 32
        LOW 16
        LOW 16
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        HIGH 2
        .byte $ff

pattern_galopp5:
        LOW 16
        LOW 16
        HIGH 32
        LOW 16
        LOW 16
        MID 2
        HIGH 2
        MID 2
        HIGH 2
        MID 2
        HIGH 2
        MID 2
        HIGH 2
        MID 2
        HIGH 2
        MID 2
        HIGH 2
        MID 2
        HIGH 2
        MID 2
        HIGH 2
        .byte $ff

pattern_chachacha:
        mid 16
        low 16
        low 16
        low 16
        mid 16
        low 16
        low 16
        low 16
        mid 16
        low 16
        mid 16
        low 16
        mid 16
        low 16
        low 16
        low 16
        .byte $ff

pattern_chachacha2:
        mid 32
        low 32
        mid 32
        low 32
        mid 32
        mid 32
        mid 32
        low 32
        .byte $ff

pattern_chachacha3:
        mid 2
        mid 2
        mid 2
        mid 2
        mid 8

        low 16
        
        low 16

        low 16

        mid 2
        mid 2
        mid 2
        mid 2
        mid 8

        low 16
        
        low 16

        low 16

        mid 2
        mid 2
        mid 2
        mid 2
        mid 8

        low 16

        mid 2
        mid 2
        mid 2
        mid 2
        mid 8

        low 16

        mid 2
        mid 2
        mid 2
        mid 2
        mid 8

        low 16

        low 16

        low 16
        .byte $ff

pattern_chachacha4:
        high 32
        low 32
        high 32
        low 32
        high 32
        high 32
        high 32
        low 32
        .byte $ff


monkey:
        low 48
        high 24
        high 24
        low 48
        high 24
        high 24
        low 48
        high 48
        .byte $ff

monkey2:
        low 2
        mid 2
        low 2
        high 2
        low 2
        high 2
        low 2
        low 40
        high 24
        high 24
        low 2
        mid 2
        low 2
        low 42
        high 24
        high 24
        low 48
        high 48
        .byte $ff
        
monkey3:
        low 48
        high 2
        mid 2
        high 20
        high 2
        mid 2
        high 20
        low 48
        high 2
        mid 2
        high 20
        high 2
        mid 2
        high 20
        low 48
        high 48
        .byte $ff

monkey4:
        low 2
        mid 2
        low 44
        high 2
        mid 2
        high 20
        high 2
        mid 2
        high 20
        low 2
        mid 2
        low 44
        high 2
        mid 2
        high 20
        high 2
        mid 2
        high 20
        low 2
        mid 2
        low 44
        high 2
        mid 2
        high 44
        .byte $ff

monkey5:
        high 48
        mid 24
        mid 24
        high 48
        mid 24
        mid 24
        high 48
        mid 48
        .byte $ff

monkey6:
        low 48
        mid 24
        high 24
        low 48
        mid 24
        high 24
        low 48
        high 48
        .byte $ff

monkey7:
        high 48
        high 24
        mid 24
        high 48
        high 24
        mid 24
        high 48
        mid 48
        .byte $ff

pat01:
        LOW 32
        HIGH 32
        LOW 32
        MID 16
        MID 16
        LOW 32
		HIGH 32
		LOW 32
        MID 16
        MID 16
        .byte $ff

pat01b:
        LOW 32
        HIGH 32
        LOW 32
        MID 16
        MID 16
        HIGH 16
		HIGH 16
        HIGH 16
		HIGH 16
        MID 32
		LOW 32
        .byte $ff

pat02:
        LOW 32
        HIGH 32
        MID 32
        HIGH 16
        HIGH 16
        LOW 16
		HIGH 16
		HIGH 16
		LOW 16
        MID 16
        HIGH 16
		HIGH 16
		LOW 16
        .byte $ff

pat03:
	LOW 16
	LOW 16
	LOW 32
	OFF 32
	LOW 16
	LOW 16
	LOW 32
	OFF 32
	OFF 32
	OFF 32
	.byte $ff

pat04:
	LOW 16
	LOW 16
	LOW 32
	OFF 32
	LOW 16
	LOW 16
	LOW 32
	LOW 32
	MID 2
	MID 2
	MID 2
	MID 2
	MID 2
	MID 2
	MID 2
	MID 2
	OFF 16
	OFF 32
	.byte $ff

pat05:
	LOW 32
	HIGH 32
	MID 32
	LOW 32
	LOW 32
	HIGH 32
	MID 32
	LOW 32
	.byte $ff

pat06:
	REPEAT 16
		LOW 2
	REPEND
	HIGH 32
	MID 32
	LOW 32
	REPEAT 16
		LOW 2
	REPEND
	HIGH 32
	MID 32
	LOW 32
	.byte $ff

pat07:
	HIGH 16
	HIGH 16
	HIGH 32
	HIGH 32
	HIGH 16
	HIGH 16
	HIGH 32
	HIGH 32
	REPEAT 32
		HIGH 2
	REPEND
	.byte $ff

pat08:
	LOW 16
	LOW 16
	MID 16
	LOW 16
	LOW 16
	MID 16
	LOW 16
	LOW 16
	MID 16
	LOW 16
	LOW 16
	MID 16
	LOW 16
	HIGH 16
	MID 16
	MID 16
	.byte $ff

pat08b:
	LOW 16
	LOW 16
	HIGH 16
	LOW 16
	LOW 16
	HIGH 16
	LOW 16
	LOW 16
	MID 16
	LOW 16
	LOW 16
	MID 16
	REPEAT 4
		MID 2
	REPEND
	OFF 8
	REPEAT 4
		MID 2
	REPEND
	OFF 8
	REPEAT 4
		LOW 2
	REPEND
	OFF 8
	REPEAT 4
		LOW 2
	REPEND
	OFF 8
	.byte $ff

pat09:
	REPEAT 4
		LOW 2
	REPEND
	LOW 24
	REPEAT 4
		MID 2
	REPEND
	MID 24
	OFF 16
	LOW 16
	REPEAT 4
		MID 2
	REPEND
	MID 24
	LOW 32
	REPEAT 4
		MID 2
	REPEND
	MID 8
	LOW 16
	OFF 16
	LOW 16
	REPEAT 4
		MID 2
	REPEND
	MID 24
	.byte $ff

pat09b:
	REPEAT 4
		LOW 2
	REPEND
	LOW 24
	REPEAT 4
		MID 2
	REPEND
	MID 24
	OFF 16
	LOW 16
	REPEAT 4
		MID 2
	REPEND
	MID 24
	LOW 32
	LOW 16
	REPEAT 4
		MID 2
	REPEND
	MID 8
	OFF 16
	MID 16
	REPEAT 8
		MID 2
	REPEND
	MID 16
	.byte $ff

pat09c:
	REPEAT 4
		LOW 2
	REPEND
	LOW 24
	REPEAT 4
		MID 2
	REPEND
	MID 24
	OFF 16
	LOW 16
	REPEAT 4
		MID 2
	REPEND
	MID 24
	LOW 32
	REPEAT 4
		HIGH 2
	REPEND
	OFF 8
	REPEAT 4
		HIGH 2
	REPEND
	OFF 8
	OFF 16
	REPEAT 4
		HIGH 2
	REPEND
	OFF 8
	REPEAT 14
		HIGH 2
	REPEND
	OFF 4
	.byte $ff

pat10:
	REPEAT 8
	LOW	2
	REPEND
	OFF 16
	HIGH 16
	REPEAT 24
	LOW 2
	REPEND
	HIGH 16
	OFF 16
	HIGH 16
	OFF 16
	HIGH 16
	OFF 16
	HIGH 16
	OFF 16
	HIGH 16
	LOW	16
	.byte $ff

pat10b:
	REPEAT 8
	LOW	2
	REPEND
	OFF 16
	HIGH 16
	REPEAT 24
	LOW 2
	REPEND
	HIGH 16
	OFF 16
	HIGH 16
	OFF 16
	REPEAT 4
		HIGH 2
	REPEND
	OFF 8
	REPEAT 4
		HIGH 2
	REPEND
	OFF 8
	REPEAT 4
		HIGH 2
	REPEND
	OFF 8
	REPEAT 4
		HIGH 2
	REPEND
	OFF 8
	HIGH 16
	REPEAT 4
		HIGH 2
	REPEND
	OFF 8
	.byte $ff

pat10c:
	REPEAT 8
		LOW	2
	REPEND
	OFF 16
	HIGH 16
	REPEAT 24
		LOW 2
	REPEND
	HIGH 16
	OFF 16
	HIGH 16
	OFF 16
	REPEAT 8
		LOW	2
	REPEND
	OFF 16
	REPEAT 28
		MID 2
	REPEND
	OFF 8
	.byte $ff

pat11:
	REPEAT 16
	HIGH 16
	REPEND
	.byte $ff

pat12:
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 16
	MID 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 16
	MID 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 16
	MID 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	.byte $ff

pat12b:
	REPEAT 8
	HIGH 2
	REPEND
	OFF 16
	MID 16
	MID 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 16
	MID 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 16
	MID 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	.byte $ff

pat12c:
	REPEAT 8
	LOW 2
	REPEND
	OFF 16
	MID 16
	MID 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 16
	MID 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 16
	MID 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	MID 32
	REPEAT 8
	MID 2
	REPEND
	OFF 16
	.byte $ff

pat13:
	REPEAT 32 * 2
		LOW 2
	REPEND
	OFF 32
	OFF 32
	OFF 32
	OFF 32
	.byte $ff
