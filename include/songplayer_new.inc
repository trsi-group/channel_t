	MAC INIT_MUSIC_POINTER
        dci music_note
	li >music_data ; higher byte of pointer
	lr qu,a	   ; store it
	li <music_data ; lower byte of pointer
	lr ql,a			   ; store it 
        lr dc,q
        lm
        lr hu,a
        lm
        lr hl,a
        lr q,dc
        
        dci music_counter
        lis 1
        st

        ;dci music_note
        lr a,hu
        st
        lr a,hl
        st
        ;dci music_pattern
        lr a,qu
        st
        lr a,ql
        st
	ENDM

    MAC SONGPLAYER
        dci music_timer
        lm
        ai $01
        dci music_timer
        st        
        
        dci music_counter
        lm
        ai $ff
        bz .music_counter_off
        dci music_counter
        st
        ci $1
        bnz .end_music
        lr a,PORT_5_COPY
        ni $3f
        lr PORT_5_COPY,a	
	outs $05  ; Write to SoundOutput
        jmp .end_music

.redo_music:
        
.music_counter_off:
        dci music_note
        lm
        lr qu,a
        lm
        lr ql,a

.next_note:        
        lr dc,q         ;load next note in pattern
        lm
        ci $ff          ;end of pattern ?
        bz .end_pattern
        
        lr R1,a
        ;make sure no error here
        ni $c0
        lr R0,a

        lr a,PORT_5_COPY
        ni $3f
        xs R0
        lr PORT_5_COPY,a	
	outs $05  ; Write to SoundOutput
        
        lr q,dc
        
        dci music_counter

        ;load 6 low bits as counter
        lr a,R1
        ni $3f
        inc
        st
        ;dci music_note
        lr a,qu
        st
        lr a,ql
        st
        jmp .end_music
                
.end_pattern:
        ; get next pattern
        dci music_pattern
        lm
        lr qu,a
        lm
        lr ql,a
        lr dc,q
        
        ; is pattern zero ?
        lm
        ci $0
        bz .restart_music   ; yes
        
        lr qu,a
        lm
        lr ql,a
        
        ;copy new pattern ptr to h
        lr h,dc

        ;must not be done
        ;dci music_counter
        ;lis 1
        ;st

        dci music_note
        ;put ptr to q and note
        lr a,qu
        st
        lr a,ql
        st

        ;store new pattern ptr
        ;dci music_pattern
        lr a,hu
        st
        lr a,hl
        st
        
        jmp .next_note

.restart_music:
        INIT_MUSIC_POINTER
        jmp .redo_music

.end_music:
     ENDM
    
