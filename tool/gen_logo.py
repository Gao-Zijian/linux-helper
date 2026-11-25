"""生成 linux-helper 应用图标：蓝色圆角底 + 白色终端符（与首页 Icons.terminal 呼应）。"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

FONT = 'D:/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf'
TERMINAL = chr(0xF0589)  # Icons.terminal
BLUE = (30, 136, 229, 255)      # #1E88E5 主题蓝
BLUE_DARK = (21, 101, 192, 255) # #1565C0 深蓝渐变底
WHITE = (255, 255, 255, 255)

RES = 1024  # 超采样分辨率
SIZES = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
}
OUT = Path('D:/linux-helper/android/app/src/main/res')


def rounded_rect_mask(size, radius):
    mask = Image.new('L', (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size - 1, size - 1], radius=radius, fill=255
    )
    return mask


def build():
    # 蓝色竖向渐变背景
    bg = Image.new('RGBA', (RES, RES), (0, 0, 0, 0))
    grad = ImageDraw.Draw(bg)
    for y in range(RES):
        t = y / RES
        r = int(BLUE[0] + (BLUE_DARK[0] - BLUE[0]) * t)
        g = int(BLUE[1] + (BLUE_DARK[1] - BLUE[1]) * t)
        b = int(BLUE[2] + (BLUE_DARK[2] - BLUE[2]) * t)
        grad.line([(0, y), (RES, y)], fill=(r, g, b, 255))

    # 圆角裁切（Android 自适应图标安全区：圆角矩形）
    mask = rounded_rect_mask(RES, radius=int(RES * 0.22))
    bg.putalpha(mask)

    # 白色终端字形，居中偏上一点（视觉重心）
    font = ImageFont.truetype(FONT, int(RES * 0.62))
    draw = ImageDraw.Draw(bg)
    draw.text((RES / 2, RES / 2), TERMINAL, font=font, fill=WHITE, anchor='mm')

    # 缩放输出到各密度
    for folder, px in SIZES.items():
        out_dir = OUT / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        small = bg.resize((px, px), Image.Resampling.LANCZOS)
        small.save(out_dir / 'ic_launcher.png')
        print(f'{folder}/ic_launcher.png  {px}x{px}')

    # 另存一张预览大图
    bg.save('D:/linux-helper/.workbuddy/logo_preview.png')
    print('preview saved')


if __name__ == '__main__':
    build()
