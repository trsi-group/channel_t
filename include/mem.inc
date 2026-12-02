; --------------------------------------------------------------------------------
; Memory definitions
; --------------------------------------------------------------------------------  


music_timer              = $2800    
music_counter     = $2801         ; used in IRQ routine
music_note		= $2802			; pointer to musicdata , used in IRQ routine

music_pattern   = $2804         ; 

repeat			= $2806         ; used in bareffect and mainloop
move1            = $2807         ; used in halloween + invaders 
move2            = $2808         ; used in halloween + invaders    
move3            = $2809         ; used in invaders 

PORT_5_COPY = 8     ;register 8


