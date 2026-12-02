#ifndef __generator_h
#define __generator_h
#include <stdint.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>

#define SCREEN_X_SIZE 102
#define SCREEN_Y_SIZE 58

extern uint8_t screen[SCREEN_X_SIZE * SCREEN_Y_SIZE];
extern uint8_t screen_palette[SCREEN_Y_SIZE];

void set_pixel(int x, int y, int c);

/* return next frame to render, normally frame_number+1 */

int update_frame(int frame_number);
int return_last();
extern const char *filename;
extern int screen_x_size;
extern int screen_y_size;
extern int color_only_upper;
extern int bg_color_at_start;
extern int bg_pixel_at_start;

#endif
