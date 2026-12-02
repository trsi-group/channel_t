#!/usr/bin/env python3
import argparse
import math

# Constants mirrored from effect4.c
CUBE_SIZE = 1.0
VIEW_DISTANCE = 4.0
ANIM_STEPS = 48
FIXED_Y_ROTATION_DEG = 360.0
Z_ROTATION_AMP_DEG = 25.0
SCREEN_X_SIZE = 102
SCREEN_Y_SIZE = 58

# Cube vertices
c = CUBE_SIZE / 2.0
cube_vertices = [
    (-c, -c, -c),
    ( c, -c, -c),
    (-c,  c, -c),
    ( c,  c, -c),
    (-c, -c,  c),
    ( c, -c,  c),
    (-c,  c,  c),
    ( c,  c,  c),
]

edges = [
    (0,1),(1,3),(3,2),(2,0),
    (4,5),(5,7),(7,6),(6,4),
    (0,4),(1,5),(3,7),(2,6)
]

# Apply rotations
def rotate_y(v, angle):
    x,y,z = v
    cos_a = math.cos(angle)
    sin_a = math.sin(angle)
    return (x * cos_a + z * sin_a, y, -x * sin_a + z * cos_a)

def rotate_z(v, angle):
    x,y,z = v
    cos_a = math.cos(angle)
    sin_a = math.sin(angle)
    return (x * cos_a - y * sin_a, x * sin_a + y * cos_a, z)


parser = argparse.ArgumentParser()
parser.add_argument('-o', '--output', default='../cube/cube_dots.asm')
args = parser.parse_args()

outpath = args.output
with open(outpath, 'w') as f:
    for frame_number in range(0, ANIM_STEPS):
        step = frame_number % ANIM_STEPS
        phase = (2.0 * math.pi) * (float(step) / float(ANIM_STEPS))

        z_amp = Z_ROTATION_AMP_DEG * math.pi / 180.0
        angle_z = math.sin(phase) * z_amp

        deg_to_rad = math.pi / 180.0
        angle_y = 0.5 * (1.0 + math.sin(phase - math.pi/2.0)) * FIXED_Y_ROTATION_DEG * deg_to_rad

        # rotate and project for this frame
        rotated = []
        for v in cube_vertices:
            v1 = rotate_y(v, angle_y)
            v2 = rotate_z(v1, angle_z)
            rotated.append(v2)

        projected = []
        for v in rotated:
            x,y,z = v
            scale = VIEW_DISTANCE / (VIEW_DISTANCE + z)
            px = x * scale * (SCREEN_X_SIZE / 2.0) + SCREEN_X_SIZE / 2.0
            py = y * scale * (SCREEN_Y_SIZE / 2.0) + SCREEN_Y_SIZE / 2.0
            projected.append((int(px), int(py)))

        for e in edges:
            v0,v1 = e
            x0,y0 = projected[v0]
            x1,y1 = projected[v1]
            dx = abs(x1 - x0)
            dy = abs(y1 - y0)
            # If dx > dy then ensure x0 > x1 else ensure y0 > y1
            if dx > dy:
                if x0 < x1:
                    x0,x1 = x1,x0
                    y0,y1 = y1,y0
            else:
                if y0 < y1:
                    x0,x1 = x1,x0
                    y0,y1 = y1,y0
            # Clamp X to byte range and Y to 0-63 (display max 58, top bits reserved for color)
            x0 = max(0, min(255, x0))
            x1 = max(0, min(255, x1))

            y0 = max(0, min(63, y0))
            y1 = max(0, min(63, y1))

            # Determine color bits based on depth: avg_z > 0 => back => green ($00), else front => background ($C0)
            avg_z = (rotated[v0][2] + rotated[v1][2]) / 2.0
            color_bits = 0x00 if avg_z > 0.0 else 0xC0

            y0_with_color = (y0 & 0x3F) | color_bits

            # Write bytes in hex format like other generators
            f.write("    .byte $%02x,$%02x,$%02x,$%02x\n" % (x0, y0_with_color, x1, y1))

        # marker after each frame (two spaces before $fe) — skip for last frame
        if frame_number != (ANIM_STEPS - 1):
            f.write("    .byte  $fe\n")

    # final end marker
    f.write("    .byte $ff\n")

print('Wrote', outpath)
