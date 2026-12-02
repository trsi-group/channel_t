#include "generator.h"

#define MAX_STARS 0x40

#define CALC 35.0

int screen_x_size = SCREEN_X_SIZE;
int screen_y_size = SCREEN_Y_SIZE;
int color_only_upper = 0;
int bg_color_at_start = 3;
int bg_pixel_at_start = 3;
int single_step_mode = 0;

const char *filename = "../../starfield/starfield.asm";

typedef struct StarPos
{
	double ang;
	double rad_q;	// 1.0 for normal, maybe some more inward or outward
} StarPos;
static StarPos star_pos[MAX_STARS];

static bool init_stars_enabled = false;

static void init_stars()
{
    if (init_stars_enabled)
    {
        return;
    }
    init_stars_enabled = true;
    uint32_t i;
    for(i=0; i < MAX_STARS; ++i)
    {
        star_pos[i].ang = ((double)(rand())) / (double)(RAND_MAX) * (2.0*M_PI);
        star_pos[i].rad_q = ((double)(rand())) / (double)(RAND_MAX) * 0.4 + 0.8;
        //printf("%lf\n", star_pos[i].ang);
    }
}

void recalc_screen(int scroll_forward)
{
    uint32_t i;
    for(i=0; i < MAX_STARS; i+=2)
    {
        uint8_t c;
        double x,y,z0,z,rad;
        uint32_t w = (i - scroll_forward) % MAX_STARS;
        double new_i = (double)(w);
//        values for new_i = 0/127.5/255  :  124.8 / 15.0 / 1.7
//        z = ((CALC / ( 1.0 + new_i / CALC)) - 3.8)*4.0;

        z0 = new_i/(double)(MAX_STARS-1);	// z, scaled to range 0 .. 1
#define CYL_DEPTH 12.0
#define CYL_RAD_NEAR 1.0
#define CYL_RAD_FAR 1.0
#define VIEW_DIST 1.0
#define SCALE 50.5
        rad = CYL_RAD_NEAR + (CYL_RAD_FAR-CYL_RAD_NEAR)*z;
        rad *= star_pos[i].rad_q;
        z = z0*CYL_DEPTH+VIEW_DIST;
        z = SCALE * rad / z;


        x = cos(star_pos[i].ang) * z + sin(star_pos[i].ang) * z;
        y = sin(star_pos[i].ang) * z - cos(star_pos[i].ang) * z;

        c = 0;
#if 0
        if(z0<0.25)
        	c=2;
       	else if(z0<0.6)
       	    c=1;
       	else
       	    c=0;
#endif

        z *= 10.0;
//        if ( z < 150.0) c = 4;
//        else if ( z < 400.0) c = 8;
//        else c = 15;
        
        set_pixel((uint32_t)(x) + SCREEN_X_SIZE/2, (uint32_t)(y) + SCREEN_Y_SIZE/2, c);
        //if (i==0)
        //{
        //    printf("%lf %lf %lf\n", z, x, y);
        //}
    }
}


int update_frame(int frame_number)
{
    init_stars();
    memset(screen, 3, sizeof(screen));
    memset(screen_palette, 3, sizeof(screen_palette));
    
    recalc_screen(frame_number*2);
    return (frame_number+1) & (0x3f);
}

int return_last()
{
    return 0x3f;
}
