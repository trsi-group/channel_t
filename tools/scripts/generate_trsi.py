#!/usr/bin/env python3
"""
Erzeugt ein Bild mit dem Schriftzug "TRSI" - künstlerische Version
- Auflösung: 102x58 Pixel
- Farben: Rot, Blau, Grün (jede Zeile eine Farbe)
- Hintergrund: Grau
"""

from PIL import Image, ImageDraw, ImageFont
import os

# ============================================================================
# KONFIGURATION
# ============================================================================
WIDTH, HEIGHT = 102, 58

# RGB-Farben
COLORS = {
    'RED': (0xff,  0x31,  0x53),
    'GREEN': (0x02,  0xcc,  0x5d),
    'BLUE': (0x4b,  0x3f,  0xf3),
    'BG': (0xe0,  0xe0,  0xe0),  # Grauer Hintergrund
    'LIGHT_GREEN': (0x91,  0xff,  0xa6),  # Hellgrün
    'LIGHT_BLUE': (0xce,  0xd0,  0xff),   # Hellblau (0xce, 0xd0, 0xff)
    'DARK_BLUE': (0x4b,  0x3f,  0xf3),      # Dunkelblau
    'BLACK': (0, 0, 0)
}

# ============================================================================
# BILD ERSTELLEN
# ============================================================================

# Erstelle ein neues Bild mit grauem Hintergrund
img = Image.new('RGB', (WIDTH, HEIGHT), COLORS['BG'])
draw = ImageDraw.Draw(img, 'RGBA')

# Zeichne schwarze und weiße Rahmen oben und unten
BLACK = (0, 0, 0)
WHITE = (255, 255, 255)

# Oberer Rahmen: 2 Zeilen (Schwarz und Weiß)
draw.rectangle([(0, 0), (WIDTH-1, 2)], fill=BLACK)  # Schwarze Zeile
draw.rectangle([(0, 2), (WIDTH-1, 4)], fill=WHITE)  # Weiße Zeile

# Oberhalb der Schrift: schmäler werdende Streifen
top_stripe_start = 4
stripe_height = 2

# Drei breite Streifen
draw.rectangle([(0, top_stripe_start), (WIDTH-1, top_stripe_start+stripe_height)], fill=COLORS['LIGHT_GREEN'])
draw.rectangle([(0, top_stripe_start+stripe_height), (WIDTH-1, top_stripe_start+stripe_height*2)], fill=COLORS['LIGHT_BLUE'])
draw.rectangle([(0, top_stripe_start+stripe_height*2), (WIDTH-1, top_stripe_start+stripe_height*3)], fill=COLORS['LIGHT_GREEN'])

# Zusätzliche schmaler werdende Streifen
current_y = top_stripe_start + stripe_height * 3
stripe_height_narrow = 1

# 1 Pixel breite Streifen
draw.rectangle([(0, current_y), (WIDTH-1, current_y+stripe_height_narrow)], fill=COLORS['LIGHT_BLUE'])
current_y += stripe_height_narrow
draw.rectangle([(0, current_y), (WIDTH-1, current_y+stripe_height_narrow)], fill=COLORS['LIGHT_GREEN'])
current_y += stripe_height_narrow

# Weitere schmale Streifen
draw.rectangle([(0, current_y), (WIDTH-1, current_y+stripe_height_narrow)], fill=COLORS['LIGHT_BLUE'])
current_y += stripe_height_narrow
draw.rectangle([(0, current_y), (WIDTH-1, current_y+stripe_height_narrow)], fill=COLORS['LIGHT_GREEN'])

# Unterer Rahmen: 2 Zeilen (Schwarz und Weiß)
draw.rectangle([(0, HEIGHT-4), (WIDTH-1, HEIGHT-2)], fill=WHITE)  # Weiße Zeile
draw.rectangle([(0, HEIGHT-2), (WIDTH-1, HEIGHT)], fill=BLACK)  # Schwarze Zeile

# Streifen in der Mitte mit Hellgrün und Hellblau
# Vom Rahmen nach oben: breite Streifen unten, schmale oben
stripe_end = HEIGHT - 6  # 52 - wo der untere Rahmen beginnt

# Breite Streifen (2 Pixel) - direkt vor dem Rahmen 
stripe_end -= 2
draw.rectangle([(0, stripe_end), (WIDTH-1, stripe_end+3)], fill=COLORS['BLACK'])
stripe_end -= 3
draw.rectangle([(0, stripe_end), (WIDTH-1, stripe_end+2)], fill=COLORS['LIGHT_BLUE'])
stripe_end -= 2
draw.rectangle([(0, stripe_end), (WIDTH-1, stripe_end+2)], fill=COLORS['DARK_BLUE'])
stripe_end -= 2
draw.rectangle([(0, stripe_end), (WIDTH-1, stripe_end+2)], fill=COLORS['LIGHT_GREEN'])


# Schmale Streifen (1 Pixel) - oben
stripe_end -= 1
draw.rectangle([(0, stripe_end), (WIDTH-1, stripe_end+1)], fill=COLORS['DARK_BLUE'])
stripe_end -= 1
draw.rectangle([(0, stripe_end), (WIDTH-1, stripe_end+1)], fill=COLORS['LIGHT_BLUE'])
stripe_end -= 1
draw.rectangle([(0, stripe_end), (WIDTH-1, stripe_end+1)], fill=COLORS['LIGHT_GREEN'])
stripe_end -= 1
draw.rectangle([(0, stripe_end), (WIDTH-1, stripe_end+1)], fill=COLORS['LIGHT_BLUE'])


# Versuche, eine größere Schriftart zu laden
font_size = 40
try:
    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", font_size)
except:
    font = ImageFont.load_default()

# Text und Farben pro Buchstabe
text = "TRSI"
colors_text = [COLORS['RED'], COLORS['GREEN'], COLORS['BLUE'], COLORS['RED']]

# Berechne optimale Positionierung
char_spacing = 20
start_x = 8
y = 6  # Weiter nach oben für mehr Platz

# Zeichne jeden Buchstaben mit künstlerischen Effekten - nur mit echten Farben
for i, (char, color) in enumerate(zip(text, colors_text)):
    x = start_x + i * char_spacing
    
    # Zeichne den Buchstaben dreifach für künstlerischen Effekt:
    # 1. Skizziert in einer Kontrastfarbe (leichter Offset)
    contrast_colors = {
        COLORS['RED']: COLORS['BLUE'],
        COLORS['GREEN']: COLORS['RED'],
        COLORS['BLUE']: COLORS['GREEN'],
    }
    contrast = contrast_colors.get(color, COLORS['RED'])
    
    # Dünne Konturlinien in Kontrastfarbe
    for offset in [-1, 1]:
        draw.text((x + offset, y), char, font=font, fill=contrast)
        draw.text((x, y + offset), char, font=font, fill=contrast)
    
    # Zeichne den Buchstaben selbst in voller Farbe
    draw.text((x, y), char, font=font, fill=color)

# ============================================================================
# SPEICHERN
# ============================================================================

output_path = os.path.join(os.path.dirname(__file__), 'trsi_logo.png')
img.save(output_path)
print(f"✓ Künstlerisches Bild erstellt: {output_path}")
print(f"  Auflösung: {WIDTH}x{HEIGHT} Pixel")
print(f"  Farben: Rot, Grün, Blau mit künstlerischen Umrissen")
print(f"  Hintergrund: Grau mit Hellgrün/Hellblau-Streifen")
print(f"  Rahmen: Schwarz/Weiß oben und unten")
