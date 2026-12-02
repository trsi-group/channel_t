EXES = effect1 effect2 effect3 effect4

all:	$(EXES)

LINK = gcc -o $@ $^ `sdl-config --libs` -lSDL -lSDL_image -lm
COMPILE = gcc -c -g `sdl-config --cflags` -o $@ $<

generator.o: generator.c
	$(COMPILE)

effect1.o: effect1.c
	$(COMPILE)

effect2.o: effect2.c
	$(COMPILE)

effect3.o: effect3.c
	$(COMPILE)

effect4.o: effect4.c
	$(COMPILE)

effect1:	effect1.o generator.o
	$(LINK)

effect2:	effect2.o generator.o
	$(LINK)

effect3:	effect3.o generator.o
	$(LINK)

effect4:	effect4.o generator.o
	$(LINK)

#win:		saba_delta_generator.exe
#saba_delta_generator.exe:	generator.c
#	i586-mingw32msvc-gcc -g `/opt/win32/SDL-1.2.15/bin/sdl-config --cflags` -o $@ generator.c  `/opt/win32/SDL-1.2.15/bin/sdl-config --libs` -lSDL -lSDL_image

clean:
	rm -f $(EXES) *.o

