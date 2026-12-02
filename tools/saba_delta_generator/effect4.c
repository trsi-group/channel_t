#include "generator.h"

// Forward declarations
void set_background(int y, int color);


int screen_x_size = SCREEN_X_SIZE;
int screen_y_size = SCREEN_Y_SIZE;
int color_only_upper = 0;
int bg_color_at_start = 1;  // Palette index producing light grey with pixel 3
int bg_pixel_at_start = 0;  // Pixel value that maps to light grey for palette 1

const char *filename = "../../cube/cube.asm";

#define CUBE_SIZE 1.0
#define VIEW_DISTANCE 3.0
#define SINGLE_STEP_MODE 0  // Default: 0 (no single-step). Can be overridden via command-line.
// Animation configuration (changeable via defines)
#define ANIM_STEPS 16               // number of distinct frames per full cycle
#define ENABLE_ROTATE_X 0           // 0 = disable X rotation, 1 = enable
#define FIXED_Y_ROTATION_DEG 180.0  // fixed Y rotation in degrees
#define Z_ROTATION_AMP_DEG 15.0     // Z rotation amplitude in degrees (+/-)

typedef struct {
    double x, y, z;
} Vertex;

typedef struct {
    double x, y;
} Vertex2D;

static Vertex cube_vertices[8];
static Vertex2D projected[8];
static bool init_cube_enabled = false;
static bool dots_written = false;
static void write_cube_dots_file(void);
// Runtime flag to control single-step mode (pause after each frame)
int single_step_mode = SINGLE_STEP_MODE;

// Cube edges: array of vertex pairs
static const int edges[12][2] = {
    {0, 1}, {1, 3}, {3, 2}, {2, 0}, // bottom face
    {4, 5}, {5, 7}, {7, 6}, {6, 4}, // top face
    {0, 4}, {1, 5}, {3, 7}, {2, 6}  // vertical edges
};

// Face definitions: each face has 4 vertices in CCW order when viewed from outside with a different color for each face
static const int faces[6][5] = {
    {0, 2, 3, 1, 1}, // Front (z-)
    {4, 6, 7, 5, 2}, // Back (z+)
    {0, 4, 6, 2, 2}, // Left (x-)
    {1, 5, 7, 3, 3}, // Right (x+)
    {0, 4, 5, 1, 3}, // Bottom (y-)
    {2, 6, 7, 3, 1}  // Top (y+)
};

// Edge to faces mapping: which faces each edge belongs to
static const int edge_faces[12][2] = {
    {0, 4}, // 0-1: Front, Bottom
    {0, 3}, // 1-3: Front, Right
    {0, 5}, // 3-2: Front, Top
    {0, 2}, // 2-0: Front, Left
    {1, 4}, // 4-5: Back, Bottom
    {1, 3}, // 5-7: Back, Right
    {1, 5}, // 7-6: Back, Top
    {1, 2}, // 6-4: Back, Left
    {2, 4}, // 0-4: Left, Bottom
    {3, 4}, // 1-5: Right, Bottom
    {3, 5}, // 3-7: Right, Top
    {2, 5}  // 2-6: Left, Top
};

static void init_cube()
{
    if (init_cube_enabled)
    {
        return;
    }
    
    // Initialize cube vertices at +/- CUBE_SIZE/2
    double c = CUBE_SIZE / 2.0;
    cube_vertices[0] = (Vertex){-c, -c, -c};
    cube_vertices[1] = (Vertex){ c, -c, -c};
    cube_vertices[2] = (Vertex){-c,  c, -c};
    cube_vertices[3] = (Vertex){ c,  c, -c};
    cube_vertices[4] = (Vertex){-c, -c,  c};
    cube_vertices[5] = (Vertex){ c, -c,  c};
    cube_vertices[6] = (Vertex){-c,  c,  c};
    cube_vertices[7] = (Vertex){ c,  c,  c};
    
    init_cube_enabled = true;
}

// Draw line using Bresenham's algorithm
static void draw_line(int x0, int y0, int x1, int y1, int color)
{
    int dx = abs(x1 - x0);
    int dy = abs(y1 - y0);
    int sx = (x0 < x1) ? 1 : -1;
    int sy = (y0 < y1) ? 1 : -1;
    int err = dx - dy;
    
    int x = x0, y = y0;
    
    while (1)
    {
        if (x >= 0 && x < screen_x_size && y >= 0 && y < screen_y_size)
        {
            set_pixel(x, y, color);
        }
        
        if (x == x1 && y == y1) break;
        
        int e2 = 2 * err;
        if (e2 > -dy)
        {
            err -= dy;
            x += sx;
        }
        if (e2 < dx)
        {
            err += dx;
            y += sy;
        }
    }
}

// Rotate vertex around X axis
static void rotate_x(Vertex *v, double angle)
{
    double cos_a = cos(angle);
    double sin_a = sin(angle);
    double y = v->y;
    double z = v->z;
    v->y = y * cos_a - z * sin_a;
    v->z = y * sin_a + z * cos_a;
}

// Rotate vertex around Z axis
static void rotate_z(Vertex *v, double angle)
{
    double cos_a = cos(angle);
    double sin_a = sin(angle);
    double x = v->x;
    double y = v->y;
    v->x = x * cos_a - y * sin_a;
    v->y = x * sin_a + y * cos_a;
}

// Rotate vertex around Y axis
static void rotate_y(Vertex *v, double angle)
{
    double cos_a = cos(angle);
    double sin_a = sin(angle);
    double x = v->x;
    double z = v->z;
    v->x = x * cos_a + z * sin_a;
    v->z = -x * sin_a + z * cos_a;
}

// Project 3D vertex to 2D screen
static void project_vertex(const Vertex *v, Vertex2D *proj)
{
    double scale = VIEW_DISTANCE / (VIEW_DISTANCE + v->z);
    proj->x = v->x * scale * (screen_x_size / 2.0) + screen_x_size / 2.0;
    proj->y = v->y * scale * (screen_y_size / 2.0) + screen_y_size / 2.0;
}

// Structure to hold edge data for sorting
typedef struct {
    int edge_idx;
    double avg_z;
} EdgeDepth;

// Structure to hold face data for sorting
typedef struct {
    int face_idx;
    double avg_z;
} FaceDepth;

// Comparator for qsort: sort by depth (back faces first)
static int compare_edge_depth(const void *a, const void *b)
{
    EdgeDepth *ea = (EdgeDepth *)a;
    EdgeDepth *eb = (EdgeDepth *)b;
    // Sort in descending z order (back edges first, larger z)
    if (ea->avg_z > eb->avg_z) return -1;
    if (ea->avg_z < eb->avg_z) return 1;
    return 0;
}

// Comparator for face depth sorting
static int compare_face_depth(const void *a, const void *b)
{
    FaceDepth *fa = (FaceDepth *)a;
    FaceDepth *fb = (FaceDepth *)b;
    // Sort in descending z order (back faces first, larger z)
    if (fa->avg_z > fb->avg_z) return -1;
    if (fa->avg_z < fb->avg_z) return 1;
    return 0;
}

// Fill a quadrilateral (4-vertex polygon) with a solid color using scanline fill
static void fill_quad(int x0, int y0, int x1, int y1, int x2, int y2, int x3, int y3, int color)
{
    // Simple approach: for each scanline, find edge intersections and fill
    int miny = (y0 < y1 ? y0 : y1);
    miny = (miny < y2 ? miny : y2);
    miny = (miny < y3 ? miny : y3);
    
    int maxy = (y0 > y1 ? y0 : y1);
    maxy = (maxy > y2 ? maxy : y2);
    maxy = (maxy > y3 ? maxy : y3);
    
    if (miny < 0) miny = 0;
    if (maxy >= screen_y_size) maxy = screen_y_size - 1;
    
    // Edges: 0-1, 1-2, 2-3, 3-0
    for (int y = miny; y <= maxy; y++)
    {
        int intersections[10];
        int count = 0;
        
        // Check each edge for intersection with scanline y
        int xs[4] = {x0, x1, x2, x3};
        int ys[4] = {y0, y1, y2, y3};
        
        for (int i = 0; i < 4; i++)
        {
            int i_next = (i + 1) % 4;
            int ya = ys[i];
            int yb = ys[i_next];
            int xa = xs[i];
            int xb = xs[i_next];
            
            if ((ya <= y && y < yb) || (yb <= y && y < ya))
            {
                if (ya == yb) continue; // Horizontal edge
                // Linear interpolation
                int x = xa + (xb - xa) * (y - ya) / (yb - ya);
                intersections[count++] = x;
            }
        }
        
        // Sort intersections
        if (count >= 2)
        {
            for (int i = 0; i < count - 1; i++)
            {
                for (int j = i + 1; j < count; j++)
                {
                    if (intersections[i] > intersections[j])
                    {
                        int temp = intersections[i];
                        intersections[i] = intersections[j];
                        intersections[j] = temp;
                    }
                }
            }
            
            // Fill spans between intersections
            for (int i = 0; i < count - 1; i += 2)
            {
                int x_start = intersections[i];
                int x_end = intersections[i + 1];
                
                if (x_start < 0) x_start = 0;
                if (x_end >= screen_x_size) x_end = screen_x_size - 1;
                
                for (int x = x_start; x <= x_end; x++)
                {
                    if (x >= 0 && x < screen_x_size)
                    {
                        set_pixel(x, y, color);
                    }
                }
            }
        }
    }
}

// Compute cross product of two 3D vectors
static void cross_product(const Vertex *a, const Vertex *b, Vertex *result)
{
    result->x = a->y * b->z - a->z * b->y;
    result->y = a->z * b->x - a->x * b->z;
    result->z = a->x * b->y - a->y * b->x;
}

// Compute dot product of two 3D vectors
static double dot_product(const Vertex *a, const Vertex *b)
{
    return a->x * b->x + a->y * b->y + a->z * b->z;
}

// Check if a face is front-facing using 3D face normal
static bool is_face_front_facing(int face_idx, const Vertex rotated[8])
{
    // Get vertices of the face
    int v0 = faces[face_idx][0];
    int v1 = faces[face_idx][1];
    int v2 = faces[face_idx][2];
    
    // Calculate two edge vectors
    Vertex edge1, edge2;
    edge1.x = rotated[v1].x - rotated[v0].x;
    edge1.y = rotated[v1].y - rotated[v0].y;
    edge1.z = rotated[v1].z - rotated[v0].z;
    
    edge2.x = rotated[v2].x - rotated[v0].x;
    edge2.y = rotated[v2].y - rotated[v0].y;
    edge2.z = rotated[v2].z - rotated[v0].z;
    
    // Calculate face normal using cross product
    Vertex normal;
    cross_product(&edge1, &edge2, &normal);
    
    // Calculate vector from face center to camera
    // Camera is at (0, 0, -VIEW_DISTANCE), cube center is at origin
    Vertex face_center;
    face_center.x = (rotated[v0].x + rotated[v1].x + rotated[v2].x) / 3.0;
    face_center.y = (rotated[v0].y + rotated[v1].y + rotated[v2].y) / 3.0;
    face_center.z = (rotated[v0].z + rotated[v1].z + rotated[v2].z) / 3.0;
    
    Vertex to_camera;
    to_camera.x = -face_center.x;
    to_camera.y = -face_center.y;
    to_camera.z = -VIEW_DISTANCE - face_center.z;
    
    // If dot product is positive, face is front-facing (normal points toward camera)
    return dot_product(&normal, &to_camera) > 0.0;
}

void recalc_screen(int frame_number)
{
    // Set background to light grey (palette 0)
    for (int y = 0; y < screen_y_size; y++)
    {
        set_background(y, bg_color_at_start);
    }
    
    // Normalize frame to ANIM_STEPS and compute angles
    int step = frame_number % ANIM_STEPS;
    double phase = (2.0 * M_PI) * ((double)step / (double)ANIM_STEPS);

    // Z rotation oscillates ±Z_ROTATION_AMP_DEG
    double z_amp = Z_ROTATION_AMP_DEG * M_PI / 180.0;
    double angle_z = sin(phase) * z_amp;

    // Y rotation oscillates between 0 and FIXED_Y_ROTATION_DEG degrees
    double deg_to_rad = M_PI / 180.0;
    double angle_y = 0.5 * (1.0 + sin(phase - M_PI/2.0)) * FIXED_Y_ROTATION_DEG * deg_to_rad;

    // X rotation disabled by default
    double angle_x = 0.0;
    if (ENABLE_ROTATE_X)
    {
        // If enabled, give a very small X rotation over the cycle
        double small_amp = (M_PI * 2.0) / (double)ANIM_STEPS;
        angle_x = sin(phase) * small_amp;
    }
    
    // Create rotated copies of vertices
    Vertex rotated[8];
    for (int i = 0; i < 8; i++)
    {
        rotated[i] = cube_vertices[i];
        rotate_y(&rotated[i], angle_y);
        rotate_z(&rotated[i], angle_z);
        if (ENABLE_ROTATE_X)
            rotate_x(&rotated[i], angle_x);
    }
    
    // Project all vertices to 2D
    for (int i = 0; i < 8; i++)
    {
        project_vertex(&rotated[i], &projected[i]);
    }

    // Write the cube dots file once (first frame) to ../../cube/cube_dots.asm
    if (!dots_written)
    {
        write_cube_dots_file();
        dots_written = true;
    }
    
    // Create array of faces with their depth for sorting
    FaceDepth face_depths[6];
    for (int i = 0; i < 6; i++)
    {
        int v0 = faces[i][0];
        int v1 = faces[i][1];
        int v2 = faces[i][2];
        int v3 = faces[i][3];
        // Average z-depth of the face vertices
        double avg_z = (rotated[v0].z + rotated[v1].z + rotated[v2].z + rotated[v3].z) / 4.0;
        face_depths[i].face_idx = i;
        face_depths[i].avg_z = avg_z;
    }
    
    // Sort faces by depth (back to front)
    qsort(face_depths, 6, sizeof(FaceDepth), compare_face_depth);
    
    // Draw filled faces in depth-sorted order (back faces first, black color 0)
    for (int i = 0; i < 6; i++)
    {
        int face_idx = face_depths[i].face_idx;
        int v0 = faces[face_idx][0];
        int v1 = faces[face_idx][1];
        int v2 = faces[face_idx][2];
        int v3 = faces[face_idx][3];
        
        int x0 = (int)projected[v0].x;
        int y0 = (int)projected[v0].y;
        int x1 = (int)projected[v1].x;
        int y1 = (int)projected[v1].y;
        int x2 = (int)projected[v2].x;
        int y2 = (int)projected[v2].y;
        int x3 = (int)projected[v3].x;
        int y3 = (int)projected[v3].y;
        
        // Draw filled face in blue (use pixel value 2 -> maps to blue)
        fill_quad(x0, y0, x1, y1, x2, y2, x3, y3, faces[face_idx][4]);
    }
    
    // Create array of edges with their depth for sorting
    EdgeDepth edge_depths[12];
    for (int i = 0; i < 12; i++)
    {
        int v0 = edges[i][0];
        int v1 = edges[i][1];
        // Average z-depth of the edge endpoints
        double avg_z = (rotated[v0].z + rotated[v1].z) / 2.0;
        edge_depths[i].edge_idx = i;
        edge_depths[i].avg_z = avg_z;
    }
    
    // Sort edges by depth (back to front)
    qsort(edge_depths, 12, sizeof(EdgeDepth), compare_edge_depth);
    
    // Draw edges in depth-sorted order. Back edges -> dark green (pixel 0),
    // front edges -> background color (use pixel 3).
    for (int i = 0; i < 12; i++)
    {
        int edge_idx = edge_depths[i].edge_idx;
        int v0 = edges[edge_idx][0];
        int v1 = edges[edge_idx][1];

        int x0 = (int)projected[v0].x;
        int y0 = (int)projected[v0].y;
        int x1 = (int)projected[v1].x;
        int y1 = (int)projected[v1].y;

        // Decide color based on depth: back (larger avg_z) -> dark green (pixel 0),
        // front -> background (pixel 3).
        double avg_z = edge_depths[i].avg_z;
        int color_pixel = (avg_z > 0.0) ? 0 : 3;

        draw_line(x0, y0, x1, y1, color_pixel);
    }
}


// Write endpoints of edges as ".byte x0,y0,x1,y1" to ../../cube/cube_dots.asm
static void write_cube_dots_file(void)
{
    const char *outpath = "../../cube/cube_dots.asm";
    FILE *f = fopen(outpath, "w");
    if (!f)
        return;

    // One entry per edge
    for (int i = 0; i < 12; i++)
    {
        int v0 = edges[i][0];
        int v1 = edges[i][1];
        int x0 = (int)projected[v0].x;
        int y0 = (int)projected[v0].y;
        int x1 = (int)projected[v1].x;
        int y1 = (int)projected[v1].y;

        int dx = abs(x1 - x0);
        int dy = abs(y1 - y0);

        // Corrected sorting rule: if dx > dy then ensure x0 > x1, else ensure y0 > y1
        if (dx > dy)
        {
            if (x0 < x1)
            {
                int tx = x0; x0 = x1; x1 = tx;
                int ty = y0; y0 = y1; y1 = ty;
            }
        }
        else
        {
            if (y0 < y1)
            {
                int tx = x0; x0 = x1; x1 = tx;
                int ty = y0; y0 = y1; y1 = ty;
            }
        }

        // Clamp X to byte range and Y to 0-63 (display max 58, reserve top bits for color)
        if (x0 < 0) x0 = 0; if (x0 > 255) x0 = 255;
        if (x1 < 0) x1 = 0; if (x1 > 255) x1 = 255;

        if (y0 < 0) y0 = 0; if (y0 > 63) y0 = 63;
        if (y1 < 0) y1 = 0; if (y1 > 63) y1 = 63;

        // Determine color bits for this edge based on original cube vertex Z coordinates
        // avg_z > 0 -> back -> dark green ($00), else front -> background ($C0)
        double avg_z = (cube_vertices[v0].z + cube_vertices[v1].z) / 2.0;
        unsigned char color_bits = (avg_z > 0.0) ? 0x00 : 0xC0;

        // Embed color in the upper two bits of the first Y coordinate
        unsigned char y0_with_color = ((unsigned char)y0 & 0x3F) | color_bits;

        // Four leading spaces per line as requested; write hex bytes like other assets
        fprintf(f, "    .byte $%02x,$%02x,$%02x,$%02x\n", x0, y0_with_color, x1, y1);
    }

    // End marker
    fprintf(f, "    .byte $ff\n");
    fclose(f);
}

int update_frame(int frame_number)
{
    init_cube();
    // Initialize screen and palette with background defaults
    memset(screen, bg_pixel_at_start, sizeof(screen));
    memset(screen_palette, bg_color_at_start, sizeof(screen_palette));
    
    recalc_screen(frame_number);
    
    if (single_step_mode)
    {
        printf("Frame %d - Press Enter to continue (q to quit): ", frame_number);
        fflush(stdout);
        int c = getchar();
        if (c == 'q' || c == 'Q')
        {
            printf("\nQuitting...\n");
            exit(0);
        }
    }
    
    return (frame_number + 1) % ANIM_STEPS;
}

int return_last()
{
    return ANIM_STEPS - 1;
}
