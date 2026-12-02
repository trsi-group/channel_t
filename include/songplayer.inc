    MAC SONGPLAYER

        ;increment IRQ counter 
        li $01
        dci irq_counter
        am  
        dci irq_counter
        st
        cm  
        bnz irq_end
        dci music_note
        lm
        lr HL,a
        lm
        lr HU,a
        lr dc,h

        ; or with the vertical address
        lr a,PORT_5_COPY
        ni $3f
	    om      ; "or" note, hopefully only upper bit set
        lr PORT_5_COPY,a	
	   ; outs $05  ; Write to SoundOutput

	lm 	
	lr h,dc			; fetch back incremented dc
	ci $00			
	bnz no_song_end
	INIT_MUSIC_POINTER
        lr dc,h 
	li $A0
no_song_end:	
    sr  4           ; TODO : put correct value into export of song
    lr h,dc          ; save DC to h
    dci irq_counter ; music_counter is one behind irq_counter
    am
    st

    dci music_note ; store music pointer
    lr a,HL
    st
    lr a,HU
    st


    ENDM
    
