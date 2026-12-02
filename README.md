# TRSI Channel T 2026

**TRSI Channel T** is a demoscene production for the Saba Videoplay / Fairchild Channel F,
to celebrate its 50th anniversary.
It combines graphics, animation, effects and music from several sections into a cartridge demo,
including several effects, which seemed to impossible to program on that ancient machine.

This demo won **1st place in the Wild Demo competition at the Deadline Party 2026
in Berlin**.

Watch the [Channel T video](https://trsi.org/productions/channel-t/) for
a recording of the demo.

## Credits 

Code: **Benson, Peiselulli**; 
Graphics: **Veto, Astaroth**; 
Music: **Croom, Henne, Peiselulli**; 
SleizsaPlayer: **Utz** [SleizsaTrio](https://github.com/utz82/SleizsaTrio);
Video: **Fook42**

## Hardware module

This project requires the **Saba Module** for running or uploading the demo.
The module documentation and source are available at: [Saba_module](https://github.com/BensonRSI/Saba_Module)

## Building

The demo is assembled with DASM and built using GNU Make. The development tools
also use Python 3, GCC, CMake and SDL when their relevant build tools are needed.

The repository also contains a precompiled mame-emulator to run the demo on a pc.

From the repository root, run:

```sh
make
```
or for the mame 
```sh
make go 
```
or for the mame with a debugger-window
```sh
make god 
```

Each part can be assembeled or executed by itself , when you run the commands in the subdirectory of the part. 

The cartridge image is generated at:

```text
build/trsi.bin
```

The Makefile currently expects the DASM executable on `PATH`. It will also build the gfx-converter, so gcc and SDL-dev libs are required.

To remove generated build output:

```sh
make clean
```

## Uploading

Connect the Saba Module over serial and ensure that it appears as
`/dev/ttyACM0`. The default upload uses XMODEM at 115200 baud:

```sh
make upload
```

To flash the cartridge image as the module's `w00` demo entry:

```sh
make flash
```

If the module is exposed under a different serial device or port, change
`/dev/ttyACM0` in the `upload` and `flash` targets of the [Makefile](Makefile).


## AI Usage 
AI was used to create some helper scripts, the "Saba Videoplay.mp3" and to beautify the cpp tools. Strictly **no** AI was used on the demo-code itself.