from PIL import Image, ImageDraw, ImageFilter
import math

def create_app_icon(size=512):
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    padding = size * 0.06
    corner_radius = size * 0.22
    
    mask = Image.new('L', (size, size), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle(
        [(padding, padding), (size - padding, size - padding)],
        radius=int(corner_radius),
        fill=255
    )
    
    bg = Image.new('RGBA', (size, size), (13, 18, 37, 255))
    draw = ImageDraw.Draw(bg)
    
    grid_color = (0, 240, 255, 20)
    grid_size = int(size / 16)
    for x in range(0, size, grid_size):
        draw.line([(x, 0), (x, size)], fill=grid_color, width=1)
    for y in range(0, size, grid_size):
        draw.line([(0, y), (size, y)], fill=grid_color, width=1)
    
    result = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    result.paste(bg, (0, 0), mask)
    
    draw = ImageDraw.Draw(result)
    
    shield_center_x = size / 2
    shield_center_y = size / 2
    shield_width = size * 0.45
    shield_height = size * 0.55
    
    def draw_shield_outline(cx, cy, w, h, color, width):
        points = [
            (cx, cy - h/2),
            (cx + w/2, cy - h/2 + h * 0.15),
            (cx + w/2, cy + h * 0.15),
            (cx, cy + h/2),
            (cx - w/2, cy + h * 0.15),
            (cx - w/2, cy - h/2 + h * 0.15),
        ]
        for i in range(len(points)):
            p1 = points[i]
            p2 = points[(i + 1) % len(points)]
            draw.line([p1, p2], fill=color, width=width)
    
    cyan = (0, 240, 255, 255)
    cyan_glow = (0, 240, 255, 80)
    
    for i in range(3, 0, -1):
        draw_shield_outline(
            shield_center_x, shield_center_y,
            shield_width + i * 4, shield_height + i * 4,
            (0, 240, 255, 30 // i), 2
        )
    
    draw_shield_outline(shield_center_x, shield_center_y, shield_width, shield_height, cyan, 4)
    
    inner_shield_w = shield_width * 0.7
    inner_shield_h = shield_height * 0.7
    
    key_cx = shield_center_x
    key_cy = shield_center_y - size * 0.05
    
    key_radius = size * 0.09
    draw.ellipse(
        [(key_cx - key_radius, key_cy - key_radius),
         (key_cx + key_radius, key_cy + key_radius)],
        outline=cyan, width=5
    )
    
    key_shaft_w = size * 0.018
    key_shaft_h = size * 0.18
    key_shaft_top = key_cy + key_radius * 0.5
    draw.rectangle(
        [(key_cx - key_shaft_w/2, key_shaft_top),
         (key_cx + key_shaft_w/2, key_shaft_top + key_shaft_h)],
        fill=cyan
    )
    
    tooth1_y = key_shaft_top + key_shaft_h * 0.35
    tooth1_w = size * 0.055
    draw.rectangle(
        [(key_cx - tooth1_w/2, tooth1_y),
         (key_cx + tooth1_w/2, tooth1_y + size * 0.018)],
        fill=cyan
    )
    
    tooth2_y = key_shaft_top + key_shaft_h * 0.65
    tooth2_w = size * 0.04
    draw.rectangle(
        [(key_cx - tooth2_w/2, tooth2_y),
         (key_cx + tooth2_w/2, tooth2_y + size * 0.018)],
        fill=cyan
    )
    
    magenta = (255, 45, 149, 255)
    corner_size = size * 0.09
    corner_width = 4
    corner_pad = padding + size * 0.025
    
    def draw_l_corner(x, y, dx, dy, color):
        draw.line([(x, y), (x + dx, y)], fill=color, width=corner_width)
        draw.line([(x, y), (x, y + dy)], fill=color, width=corner_width)
    
    draw_l_corner(corner_pad, corner_pad, corner_size, corner_size, magenta)
    draw_l_corner(size - corner_pad, corner_pad, -corner_size, corner_size, magenta)
    draw_l_corner(corner_pad, size - corner_pad, corner_size, -corner_size, magenta)
    draw_l_corner(size - corner_pad, size - corner_pad, -corner_size, -corner_size, magenta)
    
    glow_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow_layer)
    
    draw_shield_outline(
        shield_center_x, shield_center_y,
        shield_width, shield_height,
        (0, 240, 255, 60), 8
    )
    
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(radius=10))
    result = Image.alpha_composite(result, glow_layer)
    
    return result

def save_ico(png_path, ico_path, sizes=[16, 32, 48, 64, 128, 256]):
    base_img = Image.open(png_path).convert('RGBA')
    images = []
    for s in sizes:
        resized = base_img.resize((s, s), Image.Resampling.LANCZOS)
        images.append(resized)
    images[0].save(ico_path, format='ICO', sizes=[(s, s) for s in sizes])

if __name__ == '__main__':
    icon = create_app_icon(512)
    icon.save('app_icon_512.png')
    print('Saved app_icon_512.png')
    
    save_ico('app_icon_512.png', 'app_icon.ico')
    print('Saved app_icon.ico')
