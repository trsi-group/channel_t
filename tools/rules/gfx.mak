
.PHONY: path_check
path_check:
ifneq ($(wildcard ./tools/.*),)
		@echo "on toplevel makefile"
REL_PATH =./
else
		@echo "in sub dir using relative path"
REL_PATH =../
endif

$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert: 
	-make -C $(REL_PATH)tools/saba_gfx_convert

$(REL_PATH)cycle/logo_cycle.asm: $(REL_PATH)media/veto/fc50_06_colourcycle_temp.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert 
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@" 0 0 102 58

$(REL_PATH)pirate/logo_pirate1.asm: $(REL_PATH)media/astaroth/saba\ videoplay6.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert 
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@" 0 0 102 58

$(REL_PATH)pirate/logo_pirate2.asm: $(REL_PATH)media/astaroth/saba\ videoplay7.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)pirate/logo_pirate3.asm: $(REL_PATH)media/astaroth/saba\ videoplay8.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)credits/logo_credits1.asm: $(REL_PATH)media/astaroth/saba\ videoplay_creditz01.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)credits/logo_credits2.asm: $(REL_PATH)media/astaroth/saba\ videoplay_creditz02.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  40 24 62 34

$(REL_PATH)credits/logo_credits3.asm: $(REL_PATH)media/astaroth/saba\ videoplay_creditz03.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  40 24 62 34

$(REL_PATH)credits/logo_credits4.asm: $(REL_PATH)media/astaroth/saba\ videoplay_creditz04.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  40 24 62 34

$(REL_PATH)credits/logo_credits5.asm: $(REL_PATH)media/astaroth/saba\ videoplay_creditz01.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  40 24 62 34

$(REL_PATH)credits/logo_credits6.asm: $(REL_PATH)media/astaroth/saba\ videoplay_creditz05.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  40 24 62 34


$(REL_PATH)halloween/logo_halloween1.asm: $(REL_PATH)media/astaroth/saba\ videoplay9a.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)halloween/logo_halloween2.asm: $(REL_PATH)media/astaroth/mario_ani3.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 41 15 17

$(REL_PATH)halloween/logo_halloween3.asm: $(REL_PATH)media/astaroth/mario_ani2.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 41 15 17

$(REL_PATH)halloween/logo_halloween4.asm: $(REL_PATH)media/astaroth/mario_ani1.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 41 15 17

$(REL_PATH)halloween/logo_halloween5.asm: $(REL_PATH)media/astaroth/saba\ videoplay9b.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  26 41 31 17

$(REL_PATH)halloween/logo_halloween6.asm: $(REL_PATH)media/astaroth/saba\ videoplay10.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  26 41 15 17

$(REL_PATH)halloween/logo_halloween7.asm: $(REL_PATH)media/astaroth/saba\ videoplay9b.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  68 41 23 17


$(REL_PATH)invaders/logo_invaders1.asm: $(REL_PATH)media/veto/fc50_chicken_invaders.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)invaders/logo_invaders_alien1a.asm: $(REL_PATH)media/veto/fc50_chicken_invaders.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  10 11 13 8

$(REL_PATH)invaders/logo_invaders_alien1b.asm: $(REL_PATH)media/veto/fc50_chicken_invaders.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  25 11 13 8

$(REL_PATH)invaders/logo_invaders_alien2a.asm: $(REL_PATH)media/veto/fc50_chicken_invaders.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  2 22 15 8

$(REL_PATH)invaders/logo_invaders_alien2b.asm: $(REL_PATH)media/veto/fc50_chicken_invaders.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  47 22 15 8

$(REL_PATH)invaders/logo_invaders_explode_green.asm: $(REL_PATH)media/veto/fc50_chicken_invaders.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  18 22 13 8

$(REL_PATH)invaders/logo_invaders_ship.asm: $(REL_PATH)media/veto/fc50_chicken_invaders.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  62 50 17 5

$(REL_PATH)invaders/logo_invaders_blank_green.asm: $(REL_PATH)media/astaroth/saba\ videoplay4a.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  89 22 13 8

$(REL_PATH)invaders/logo_invaders_blank_grey.asm: $(REL_PATH)media/astaroth/saba\ videoplay4a.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@" 8 10 13 8

$(REL_PATH)invaders/logo_invaders_explode_grey.asm: $(REL_PATH)media/astaroth/saba\ videoplay4a.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@" 23 10 13 8

$(REL_PATH)invaders/logo_invaders_score1.asm: $(REL_PATH)media/astaroth/saba\ videoplay4a.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@" 28 2 13 5

$(REL_PATH)invaders/logo_invaders_score2.asm: $(REL_PATH)media/astaroth/saba\ videoplay4a.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@" 52 2 13 5
	

$(REL_PATH)/logo_greetz.asm: $(REL_PATH)media/astaroth/saba\ videoplay2.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)/logo_chicken.asm: $(REL_PATH)media/veto/fc50_04_chicken_temp.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)endpart/logo_endpart.asm: $(REL_PATH)media/astaroth/saba\ videoplay.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)intro/logo_intro.asm: $(REL_PATH)media/veto/fc50_01_trsi_logo.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)intro/logo_intro2.asm: $(REL_PATH)media/veto/fc50_02_trsi_bird.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)menu/logo_menu.asm: $(REL_PATH)media/astaroth/saba\ videoplay11.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)menu/logo_charset.asm: $(REL_PATH)media/charset_16.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 40

$(REL_PATH)cube/logo_cube.asm: $(REL_PATH)cube/start.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)tunnel/tunnel_bg.asm: $(REL_PATH)media/veto/fc50_05_saba50_base.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)werner/werner_bg.asm: $(REL_PATH)media/veto/fc50_03_werner_back_temp.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58

$(REL_PATH)cube/cube_dots.asm: $(REL_PATH)tools/saba_delta_generator/write_dots.py
	$(REL_PATH)tools/saba_delta_generator/write_dots.py -o $(REL_PATH)cube/cube_dots.asm

$(REL_PATH)bareffect/barlogo.asm: $(REL_PATH)media/veto/fc50_channel_t.png $(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert
	$(REL_PATH)tools/saba_gfx_convert/saba_gfx_convert "$<" "$@"  0 0 102 58


#$(REL_PATH)endpart/music.asm: $(REL_PATH)media/EchtPfaffendorf0.9.xm
#	$(REL_PATH)tools/sleiza/xm2sleizsatrio -r -i "$<" -o "$@" 

#$(REL_PATH)endpart/music.asm: $(REL_PATH)media/GedudelV0.12.xm
#	$(REL_PATH)tools/sleiza/xm2sleizsatrio -r -i "$<" -o "$@" 

$(REL_PATH)endpart/music.asm: $(REL_PATH)media/GedudelLooptest2.xm
	$(REL_PATH)tools/sleiza/xm2sleizsatrio -r -i "$<" -o "$@" 

	
	
