#!/usr/bin/env python3
"""Ferramentas para marcar o ponto de foco das pinturas (assets/data/image_focus.json).

  python3 tool/focus/preview.py grid  ARQ... --out pasta   # imagem com grade 0–1 para achar o foco
  python3 tool/focus/preview.py crops ARQ... --out pasta   # simula os enquadramentos do app
  python3 tool/focus/preview.py sizes                      # preenche largura/altura no JSON

O enquadramento usa a mesma conta do app (lib/data/image_focus.dart): BoxFit.cover
centrado no ponto de foco, limitado às bordas da pintura.
"""
import json, sys, os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
IMG = os.path.join(ROOT, 'assets', 'images')
FOCUS = os.path.join(ROOT, 'assets', 'data', 'image_focus.json')
# caixas do app (largura x altura, em pontos): tela cheia do iPhone, card "Hoje" da Início,
# miniatura da faixa de mistérios, cartão de Via Sacra, iPhone SE
BOXES = {'tela': (402, 874), 'hoje': (362, 330), 'faixa': (72, 92), 'via': (362, 170), 'se': (375, 667)}


def load():
    return json.load(open(FOCUS)) if os.path.exists(FOCUS) else {}


def align(fx, fy, w, h, bw, bh, scene=None):
    s = max(bw / w, bh / h)
    ty = 0.36 if bh > bw * 1.4 else 0.5  # mesma regra do app: telas altas miram acima do meio
    def ax(f, side, box, t, a=None, b=None):
        scaled = side * s; slack = scaled - box
        if slack <= 0.5: return 0.0
        if a is not None and (b - a) * scaled <= box:  # a cena inteira cabe: centra a cena
            f = (a + b) / 2; t = 0.5 + (t - 0.5) * 0.5
        off = min(max(f * scaled - box * t, 0), slack)
        return 2 * off / slack - 1
    sx = (scene[0], scene[2]) if scene else (None, None); sy = (scene[1], scene[3]) if scene else (None, None)
    return ax(fx, w, bw, 0.5, *sx), ax(fy, h, bh, ty, *sy), s


def crop(im, fx, fy, bw, bh, scene=None):
    w, h = im.size
    axx, ayy, s = align(fx, fy, w, h, bw, bh, scene)
    vw, vh = bw / s, bh / s
    x0 = (w - vw) * (axx + 1) / 2; y0 = (h - vh) * (ayy + 1) / 2
    return im.crop((int(x0), int(y0), int(x0 + vw), int(y0 + vh)))


def font(n):
    for f in ['/System/Library/Fonts/Supplemental/Arial Bold.ttf', '/System/Library/Fonts/Helvetica.ttc']:
        if os.path.exists(f): return ImageFont.truetype(f, n)
    return ImageFont.load_default()


def grid(files, out):
    os.makedirs(out, exist_ok=True)
    for f in files:
        im = Image.open(os.path.join(IMG, f)).convert('RGB'); im.thumbnail((900, 900))
        d = ImageDraw.Draw(im); w, h = im.size; fn = font(max(12, w // 45))
        for i in range(1, 10):
            x = w * i / 10; y = h * i / 10
            d.line([(x, 0), (x, h)], fill=(255, 255, 0), width=1)
            d.line([(0, y), (w, y)], fill=(0, 255, 255), width=1)
            d.text((x + 2, 2), f'{i/10:.1f}', fill=(255, 255, 0), font=fn)
            d.text((2, y + 2), f'{i/10:.1f}', fill=(0, 255, 255), font=fn)
        im.save(os.path.join(out, 'grid-' + f.replace('.jpg', '.png')))


def crops(files, out):
    os.makedirs(out, exist_ok=True); fx_all = load()
    for f in files:
        im = Image.open(os.path.join(IMG, f)).convert('RGB')
        v = fx_all.get(f) or [0.5, 0.5]
        fx, fy = v[:2]; scene = v[4:8] if len(v) >= 8 else None
        tiles = []
        for name, (bw, bh) in BOXES.items():
            c = crop(im, fx, fy, bw, bh, scene); c.thumbnail((260, 520)); tiles.append((name, c))
        full = im.copy(); full.thumbnail((520, 520))
        W = full.width + sum(t.width for _, t in tiles) + 12 * (len(tiles) + 1); H = 560
        sheet = Image.new('RGB', (W, H), 'white'); d = ImageDraw.Draw(sheet); x = 6
        sheet.paste(full, (x, 30)); fw, fh = full.size
        d.ellipse([x + fx * fw - 7, 30 + fy * fh - 7, x + fx * fw + 7, 30 + fy * fh + 7], outline=(255, 0, 0), width=3)
        if scene:
            d.rectangle([x + scene[0] * fw, 30 + scene[1] * fh, x + scene[2] * fw, 30 + scene[3] * fh], outline=(0, 200, 0), width=2)
        d.text((x, 6), f'{f}  foco=({fx:.2f},{fy:.2f})', fill='black', font=font(14)); x += fw + 12
        for name, t in tiles:
            sheet.paste(t, (x, 30)); d.text((x, 6), name, fill='black', font=font(14)); x += t.width + 12
        sheet.save(os.path.join(out, 'crop-' + f.replace('.jpg', '.png')))


def sizes():
    data = load()
    for f, v in data.items():
        w, h = Image.open(os.path.join(IMG, f)).size
        data[f] = [round(v[0], 3), round(v[1], 3), w, h] + ([round(x, 3) for x in v[4:8]] if len(v) >= 8 else [])
    json.dump(dict(sorted(data.items())), open(FOCUS, 'w'), indent=1)
    print(len(data), 'entradas')


if __name__ == '__main__':
    cmd = sys.argv[1]; args = sys.argv[2:]
    out = args[args.index('--out') + 1] if '--out' in args else '/tmp/focus'
    files = [a for a in args if a.endswith('.jpg')]
    {'grid': lambda: grid(files, out), 'crops': lambda: crops(files, out), 'sizes': sizes}[cmd]()
