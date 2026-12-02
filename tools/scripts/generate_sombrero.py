#!/usr/bin/env python3
"""
Erzeugt ein 3D-Bild der Sombrero-Funktion
- Auflösung: 102x58 Pixel
- Perspektive: Mittig von oben mit 10° Neigung
- Farben: Rot, Blau, Grün (keine Mischfarben)
- Hintergrund: Weiß
"""

from PIL import Image, ImageDraw
import math

# ============================================================================
# KONFIGURATION
# ============================================================================
WIDTH, HEIGHT = 102, 58
GRID_SIZE = 80
BG_COLOR = (255, 255, 255)  # Weiß

# Bereich der Sombrero-Funktion
X_MIN, X_MAX = -15.0, 15.0
Y_MIN, Y_MAX = -15.0, 15.0

# Kamera-Perspektive
CAMERA_TILT_DEG = 75  # Grad Neigung (75° = von der Seite)
CAMERA_ANGLE = math.radians(CAMERA_TILT_DEG)
Z_AMPLITUDE = 2.0  # Verstärke die Höhen um Faktor 5
Z_OFFSET = 0.2  # Kleinerer Offset, damit Täler näher sichtbar sind

# ============================================================================
# FARBZUWEISUNG (Nur Primärfarben)
# ============================================================================
COLORS = {
    'RED': (255, 0, 0),
    'GREEN': (0, 255, 0),
    'BLUE': (0, 0, 255),
}

# ============================================================================
# FUNKTIONEN
# ============================================================================

def sombrero_function(x, y):
    """Berechne eine modifizierte Sombrero-Funktion mit höheren äußeren Amplituden"""
    r = math.sqrt(x*x + y*y)
    if r < 0.001:  # Singularität vermeiden
        return 1.0
    # Modifiziert: sin(r) / sqrt(r) statt sin(r) / r
    # Das lässt die äußeren Oszillationen höher werden
    return math.sin(r) / (0.8 * math.sqrt(r*0.5 + 0.1))  # Leicht modifizierte Amplitude

def color_for_height(z, z_min, z_max):
    """Ordne Höhe einer Farbe zu - mit Fokus auf Täler und Amplituden"""
    if z_max == z_min:
        return COLORS['GREEN']
    
    # Normalisiere auf [0, 1]
    normalized = (z - z_min) / (z_max - z_min)
    
    # 3-Stufen-Zuweisung mit gleichen Bereichen:
    # Grün: untere 33% (Täler)
    # Blau: mittlere 33% (Übergänge)
    # Rot: obere 33% (Amplituden & Spitzen)
    if normalized < 1/3:
        return COLORS['GREEN']
    elif normalized < 2/3:
        return COLORS['BLUE']
    else:
        return COLORS['RED']

def project_point(x, y, z):
    """
    Projektiere 3D-Punkt auf 2D Bildebene
    - Keine Z-Rotation, nur X-Rotation für 10° Tilt
    """
    # Verstärke die Höhe und verschiebe nach oben
    z_amplified = z * Z_AMPLITUDE + Z_OFFSET
    
    cos_tilt = math.cos(CAMERA_ANGLE)
    sin_tilt = math.sin(CAMERA_ANGLE)
    
    # Rotation um X-Achse (Tilt nach oben) - invertiert für richtige Perspektive
    y_rotated = y * cos_tilt + z_amplified * sin_tilt
    z_rotated = -y * sin_tilt + z_amplified * cos_tilt
    
    # Orthographische Projektion auf Bildebene
    screen_x = int(WIDTH / 2 + x * 6)
    screen_y = int(HEIGHT / 2 - y_rotated * 6)
    
    return (screen_x, screen_y, z_rotated)

# ============================================================================
# GENERIERE 3D-GITTER
# ============================================================================

# Erzeuge Gitterpunkte
grid_points = []
z_values = []

for i in range(GRID_SIZE):
    for j in range(GRID_SIZE):
        x = X_MIN + i * (X_MAX - X_MIN) / (GRID_SIZE - 1)
        y = Y_MIN + j * (Y_MAX - Y_MIN) / (GRID_SIZE - 1)
        z = sombrero_function(x, y)
        
        grid_points.append((x, y, z))
        z_values.append(z)

z_min = min(z_values)
z_max = max(z_values)

# ============================================================================
# HILFSFUNKTION FÜR LOKALE MAXIMA
# ============================================================================

def is_local_maximum(i, j, grid_size, grid_points):
    """
    Prüfe, ob der Punkt (i,j) ein lokales Maximum ist
    - Vergleiche mit den 8 Nachbarn
    """
    if i == 0 or i == grid_size - 1 or j == 0 or j == grid_size - 1:
        return False  # Rand-Punkte ausgeschlossen
    
    idx_center = i * grid_size + j
    z_center = grid_points[idx_center][2]
    
    # Prüfe alle 8 Nachbarn
    for di in [-1, 0, 1]:
        for dj in [-1, 0, 1]:
            if di == 0 and dj == 0:
                continue
            ni, nj = i + di, j + dj
            if 0 <= ni < grid_size and 0 <= nj < grid_size:
                idx_neighbor = ni * grid_size + nj
                z_neighbor = grid_points[idx_neighbor][2]
                if z_center <= z_neighbor:
                    return False
    
    return True

# ============================================================================
# ERZEUGE POLYGONE (Vierecke)
# ============================================================================

polygons = []

for i in range(GRID_SIZE - 1):
    for j in range(GRID_SIZE - 1):
        # Vier Eckpunkte des Vierecks
        idx_00 = i * GRID_SIZE + j
        idx_10 = (i + 1) * GRID_SIZE + j
        idx_11 = (i + 1) * GRID_SIZE + (j + 1)
        idx_01 = i * GRID_SIZE + (j + 1)
        
        p00 = grid_points[idx_00]
        p10 = grid_points[idx_10]
        p11 = grid_points[idx_11]
        p01 = grid_points[idx_01]
        
        # Projiziere Punkte
        proj_00 = project_point(*p00)
        proj_10 = project_point(*p10)
        proj_11 = project_point(*p11)
        proj_01 = project_point(*p01)
        
        # 2D-Polygon für Zeichnung
        poly_2d = [
            (proj_00[0], proj_00[1]),
            (proj_10[0], proj_10[1]),
            (proj_11[0], proj_11[1]),
            (proj_01[0], proj_01[1]),
        ]
        
        # Durchschnittliche Höhe für Farbzuweisung
        avg_z = (p00[2] + p10[2] + p11[2] + p01[2]) / 4.0
        
        # Prüfe ob Mittelpunkt des Polygons ein lokales Maximum ist
        center_i = i + 0.5
        center_j = j + 0.5
        is_max = is_local_maximum(i, j, GRID_SIZE, grid_points) or \
                 is_local_maximum(i+1, j, GRID_SIZE, grid_points) or \
                 is_local_maximum(i, j+1, GRID_SIZE, grid_points) or \
                 is_local_maximum(i+1, j+1, GRID_SIZE, grid_points)
        
        # Wenn lokales Maximum, färbe rot
        if is_max:
            color = COLORS['RED']
        else:
            color = color_for_height(avg_z, z_min, z_max)
        
        # Durchschnittliche projizierte Tiefe für Sortierung
        avg_depth = (proj_00[2] + proj_10[2] + proj_11[2] + proj_01[2]) / 4.0
        
        polygons.append({
            'depth': avg_depth,
            'polygon': poly_2d,
            'color': color,
        })

# ============================================================================
# SORTIERE POLYGONE NACH TIEFE (Painter's Algorithm)
# ============================================================================

polygons.sort(key=lambda p: p['depth'])

# ============================================================================
# ZEICHNE BILD
# ============================================================================

image = Image.new('RGB', (WIDTH, HEIGHT), BG_COLOR)
draw = ImageDraw.Draw(image)

for poly_data in polygons:
    # Konvertiere zu Ganzzahlen und zeichne Polygon
    points = [(int(x), int(y)) for x, y in poly_data['polygon']]
    
    try:
        draw.polygon(points, fill=poly_data['color'])
    except Exception as e:
        pass  # Überspringen bei Fehler

# ============================================================================
# SPEICHERN
# ============================================================================

output_file = 'sombrero_102x58.png'
image.save(output_file)
print(f'✓ Gespeichert: {output_file}')
print(f'  Größe: {WIDTH}x{HEIGHT} Pixel')
print(f'  Perspektive: Mittig, {CAMERA_TILT_DEG}° Tilt')
print(f'  Höhenbereich: {z_min:.3f} bis {z_max:.3f}')
