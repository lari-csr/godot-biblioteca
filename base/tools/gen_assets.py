#!/usr/bin/env python3
"""Gera as texturas dos botões (PNG) e os sons de teste (WAV) do projeto.

Uso (dentro de base/):  python3 tools/gen_assets.py
Só usa a biblioteca padrão. Substitua os arquivos gerados pelas suas imagens/sons.
"""
import math
import random
import struct
import wave
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


# ---------------------------------------------------------------- PNG
def save_png(path: Path, w: int, h: int, pixels) -> None:
    """pixels: função (x, y) -> (r, g, b, a)."""
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w):
            raw.extend(pixels(x, y))

    def chunk(tag: bytes, data: bytes) -> bytes:
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    path.write_bytes(png)


def inside_rounded(x: int, y: int, w: int, h: int, r: int, inset: int = 0) -> bool:
    """Testa se o pixel está dentro de um retângulo arredondado."""
    x0, y0, x1, y1 = inset, inset, w - 1 - inset, h - 1 - inset
    r = max(r - inset, 0)
    if x < x0 or x > x1 or y < y0 or y > y1:
        return False
    cx = min(max(x, x0 + r), x1 - r)
    cy = min(max(y, y0 + r), y1 - r)
    return (x - cx) ** 2 + (y - cy) ** 2 <= r * r + r


def button_texture(fill, border, light, shadow, pressed=False):
    """Botão 48x48: borda escura, faixa clara em cima e sombra embaixo (9-slice: margens 12)."""
    w = h = 48

    def px(x, y):
        if not inside_rounded(x, y, w, h, 10):
            return (0, 0, 0, 0)
        if not inside_rounded(x, y, w, h, 10, 3):
            return (*border, 255)
        # Pressionado: sombra em cima, sem brilho (parece afundado).
        top, bottom = (shadow, fill) if pressed else (light, shadow)
        if y < 3 + 4:
            return (*top, 255)
        if y > h - 1 - 3 - 5:
            return (*bottom, 255)
        return (*fill, 255)

    return px


def focus_texture():
    """Contorno amarelo com centro transparente: aparece por cima do botão focado (teclado/controle)."""
    w = h = 48

    def px(x, y):
        if inside_rounded(x, y, w, h, 10) and not inside_rounded(x, y, w, h, 10, 3):
            return (255, 214, 64, 255)
        return (0, 0, 0, 0)

    return px


def grabber_focus_texture():
    """Bolinha amarela do slider focado/com mouse em cima (o HSlider não tem estilo de foco)."""
    w = h = 24

    def px(x, y):
        d = ((x - 11.5) ** 2 + (y - 11.5) ** 2) ** 0.5
        if d <= 8.5:
            return (255, 214, 64, 255)
        if d <= 11.0:
            return (20, 30, 70, 255)
        return (0, 0, 0, 0)

    return px


def heart_texture(fill, light):
    """Coração 16x16 com contorno escuro (curva do coração: (x²+y²-1)³ - x²y³ <= 0)."""
    w = h = 16

    def inside(x, y, grow=0.0):
        u = (x + 0.5 - 8) / (5.6 + grow)
        v = -(y + 0.5 - 8.8) / (5.6 + grow)
        return (u * u + v * v - 1) ** 3 - u * u * v ** 3 <= 0

    def px(x, y):
        if inside(x, y):
            if 4 <= x <= 5 and 4 <= y <= 5 and light:
                return (*light, 255) # brilho
            return (*fill, 255)
        if inside(x, y, 1.4):
            return (30, 15, 25, 255)
        return (0, 0, 0, 0)

    return px


def panel_texture():
    w = h = 48

    def px(x, y):
        if not inside_rounded(x, y, w, h, 12):
            return (0, 0, 0, 0)
        if not inside_rounded(x, y, w, h, 12, 3):
            return (120, 130, 170, 255)
        return (28, 30, 48, 235)

    return px


def make_textures() -> None:
    d = ROOT / "ui" / "theme"
    d.mkdir(parents=True, exist_ok=True)
    save_png(d / "button_normal.png", 48, 48,
             button_texture((58, 110, 200), (20, 30, 70), (110, 160, 240), (40, 75, 150)))
    save_png(d / "button_hover.png", 48, 48,
             button_texture((84, 140, 230), (20, 30, 70), (150, 195, 255), (55, 100, 180)))
    save_png(d / "button_pressed.png", 48, 48,
             button_texture((40, 80, 160), (20, 30, 70), (80, 120, 200), (25, 50, 110), pressed=True))
    save_png(d / "button_disabled.png", 48, 48,
             button_texture((95, 95, 105), (45, 45, 55), (125, 125, 135), (75, 75, 85)))
    save_png(d / "button_focus.png", 48, 48, focus_texture())
    save_png(d / "panel.png", 48, 48, panel_texture())
    save_png(d / "slider_grabber_focus.png", 24, 24, grabber_focus_texture())
    hd = ROOT / "components" / "hearts"
    hd.mkdir(parents=True, exist_ok=True)
    save_png(hd / "heart_full.png", 16, 16, heart_texture((230, 50, 70), (255, 170, 180)))
    save_png(hd / "heart_empty.png", 16, 16, heart_texture((70, 60, 75), None))


# ---------------------------------------------------------------- WAV
RATE = 22050


def save_wav(path: Path, samples) -> None:
    with wave.open(str(path), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        data = bytearray()
        for s in samples:
            v = int(max(-1.0, min(1.0, s)) * 32000)
            data += struct.pack("<h", v)
        f.writeframes(bytes(data))


def square(phase: float) -> float:
    return 1.0 if (phase % 1.0) < 0.5 else -1.0


def tone(freq_fn, dur: float, vol=0.4, wave_fn=square, attack=0.005, release=0.05):
    """freq_fn: frequência fixa ou função t -> Hz."""
    n = int(dur * RATE)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / RATE
        f = freq_fn(t) if callable(freq_fn) else freq_fn
        phase += f / RATE
        env = min(1.0, t / attack) if attack > 0 else 1.0
        env *= min(1.0, (dur - t) / release) if release > 0 else 1.0
        out.append(wave_fn(phase) * vol * env)
    return out


def seq(*notes, **kw):
    out = []
    for f, d in notes:
        out += tone(f, d, **kw)
    return out


def noise(dur: float, vol=0.4):
    n = int(dur * RATE)
    return [(random.random() * 2 - 1) * vol * (1 - i / n) for i in range(n)]


def note(n: int) -> float:
    """Número MIDI -> Hz (69 = Lá 440)."""
    return 440.0 * 2 ** ((n - 69) / 12)


def make_music():
    """Loop de 8 compassos: melodia em onda quadrada + baixo em triângulo."""
    bpm = 132
    beat = 60 / bpm
    melody = [72, 76, 79, 76, 74, 77, 81, 77, 72, 76, 79, 84, 83, 79, 74, 71]
    bass = [48, 48, 53, 53, 48, 48, 55, 55]
    total = int(len(melody) * beat * 2 * RATE)
    buf = [0.0] * total

    def tri(p):
        return 4 * abs((p % 1.0) - 0.5) - 1

    pos = 0
    for m in melody:
        for _ in range(2):
            part = tone(note(m), beat * 0.9, vol=0.12, release=0.08)
            for i, s in enumerate(part):
                if pos + i < total:
                    buf[pos + i] += s
            pos += int(beat * RATE)
    pos = 0
    for b in bass:
        part = tone(note(b), beat * 4 * 0.95, vol=0.25, wave_fn=tri, release=0.1)
        for i, s in enumerate(part):
            if pos + i < total:
                buf[pos + i] += s
        pos += int(beat * 4 * RATE)
    return buf


def make_sounds() -> None:
    random.seed(7)
    d = ROOT / "sounds"
    d.mkdir(exist_ok=True)
    save_wav(d / "jump.wav", tone(lambda t: 300 + 900 * t / 0.15, 0.15, vol=0.3))
    save_wav(d / "coin.wav", seq((988, 0.06), (1319, 0.14), vol=0.3))
    save_wav(d / "hit.wav", [a * 0.6 + b for a, b in zip(noise(0.25, 0.5), tone(lambda t: 220 - 500 * t, 0.25, vol=0.3))])
    save_wav(d / "item.wav", seq((660, 0.07), (880, 0.07), (1100, 0.12), vol=0.3))
    save_wav(d / "checkpoint.wav", seq((523, 0.08), (659, 0.08), (784, 0.08), (1047, 0.2), vol=0.3))
    save_wav(d / "ui_click.wav", tone(1200, 0.05, vol=0.25, release=0.02))
    save_wav(d / "ui_move.wav", tone(700, 0.03, vol=0.15, release=0.015))
    save_wav(d / "victory.wav", seq((523, 0.12), (659, 0.12), (784, 0.12), (1047, 0.12), (784, 0.1), (1047, 0.5), vol=0.3))
    save_wav(d / "game_over.wav", seq((392, 0.25), (370, 0.25), (349, 0.25), (330, 0.6), vol=0.3))
    save_wav(d / "music.wav", make_music())


if __name__ == "__main__":
    make_textures()
    make_sounds()
    print("Assets gerados.")
