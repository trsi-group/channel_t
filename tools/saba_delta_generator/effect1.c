#include "generator.h"


int screen_x_size = SCREEN_X_SIZE;
int screen_y_size = SCREEN_Y_SIZE/2;
int color_only_upper = 1;
int bg_color_at_start = 3;
int bg_pixel_at_start = 3;
int single_step_mode = 0;

const char *filename = "../../tunnel/tunnel.asm";

#define SCREEN_HALF (((double)SCREEN_Y_SIZE)/2.0)

bool table_setup_done = false;

int ycoord[256];

void setup_table()
{
    if (table_setup_done)
    return;
    
    table_setup_done = true;
    double f = 5.0;
    for(int i=0; i < 256; ++i)
    {
        ycoord[i] = (int)(SCREEN_HALF+5.0 - f);
        f = f * 1.0075;
        printf("%d\n", ycoord[i]);
    }
}

#define a 3
#define b 0
#define c 1
#define d 2

int colors[256] = {
    a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,
    a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,
    a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,
    b,b,b,b,b,b,b,b,b,b,b,b,b,b,b,b,
    b,b,b,b,b,b,b,b,b,b,b,b,b,b,b,b,
    b,b,b,b,b,b,b,b,b,b,b,b,b,b,b,b,
    a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,
    a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,
    c,c,c,c,c,c,c,c,c,c,c,c,c,c,c,c,
    c,c,c,c,c,c,c,c,c,c,c,c,c,c,c,c,
    c,c,c,c,c,c,c,c,c,c,c,c,c,c,c,c,
    a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,
    a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,a,
    d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,
    d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,
    d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,
    };

void update_frame_local(int frame_number)
{
    uint8_t new_i;
    for(int i=0; i < 256; ++i)
    {
        new_i = i - frame_number;
        screen_palette[ycoord[new_i]] = colors[i];
        screen_palette[SCREEN_Y_SIZE-1 - ycoord[new_i]] = colors[i];        
    }
}

int update_frame(int frame_number)
{
    setup_table();
    update_frame_local((0xff - frame_number*4));
    return (frame_number+1) & (0x3f);
}

int return_last()
{
    return 0x3f;
}
