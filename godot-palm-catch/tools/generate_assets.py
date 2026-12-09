"""Generates the graphics and sound files used by Palm Catch.

Run from the project folder:
    python tools/generate_assets.py

Requires: pip install pillow numpy
Writes:
    assets/graphics/*.png   (textures for the 3D objects)
    assets/sounds/*.wav     (sound effects)

You can replace any of these files with your own (same name) and the game
will use them, as long as they are PNG or WAV.
"""

import os
import wave

import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
GFX = os.path.join(ROOT, "assets", "graphics")
SND = os.path.join(ROOT, "assets", "sounds")
SIZE = 128
rng = np.random.default_rng(7)


def save_texture(rgb, name):
    os.makedirs(GFX, exist_ok=True)
    rgb = np.clip(rgb, 0, 255).astype(np.uint8)
    Image.fromarray(rgb, "RGB").save(os.path.join(GFX, name))
    print("wrote", name)


def mix(a, b, t):
    return a * (1 - t) + b * t


def sand():
    base = np.array([224, 194, 122], dtype=float)
    img = np.ones((SIZE, SIZE, 3)) * base
    noise = rng.normal(0, 9, (SIZE, SIZE, 1))
    img += noise
    specks = rng.random((SIZE, SIZE)) < 0.04
    img[specks] -= 35
    light = rng.random((SIZE, SIZE)) < 0.02
    img[light] += 30
    save_texture(img, "sand.png")


def bark():
    x = np.arange(SIZE)[None, :].repeat(SIZE, 0)
    y = np.arange(SIZE)[:, None].repeat(SIZE, 1)
    streaks = np.sin(x * 0.7 + np.sin(y * 0.05) * 3.0) * 0.5 + 0.5
    grain = rng.normal(0, 6, (SIZE, SIZE))
    dark = np.array([78, 46, 20], dtype=float)
    light = np.array([160, 110, 60], dtype=float)
    t = np.clip(streaks + grain / 60.0, 0, 1)[..., None]
    img = mix(dark, light, t)
    img += rng.normal(0, 4, (SIZE, SIZE, 1))
    save_texture(img, "bark.png")


def leaf():
    # Green frond texture with a central vein and a gradient along its length
    x = np.linspace(0, 1, SIZE)[None, :].repeat(SIZE, 0)
    y = np.linspace(-1, 1, SIZE)[:, None].repeat(SIZE, 1)
    dark = np.array([27, 77, 31], dtype=float)
    light = np.array([102, 187, 106], dtype=float)
    t = np.clip(x * 0.6 + (1 - np.abs(y)) * 0.4, 0, 1)[..., None]
    img = mix(dark, light, t)
    vein = np.exp(-(y ** 2) * 900)[..., None]
    img = mix(img, np.array([170, 230, 150], dtype=float), vein * 0.7)
    # Thin cross-veins
    cross = (np.sin(x * 60 + np.abs(y) * 4) > 0.97)[..., None]
    img = np.where(cross, img * 0.8, img)
    img += rng.normal(0, 4, (SIZE, SIZE, 1))
    save_texture(img, "leaf.png")


def basket():
    # Woven pattern: diagonal strands over and under
    x = np.arange(SIZE)[None, :].repeat(SIZE, 0)
    y = np.arange(SIZE)[:, None].repeat(SIZE, 1)
    cell = 16
    over = ((x // cell) + (y // cell)) % 2 == 0
    strand = (x % cell) / cell
    shade = np.sin(strand * np.pi)[..., None]
    light = np.array([217, 164, 102], dtype=float)
    mid = np.array([169, 116, 63], dtype=float)
    img = np.where(over[..., None], mix(mid, light, shade), mix(mid, light * 0.7, 1 - shade))
    img += rng.normal(0, 5, (SIZE, SIZE, 1))
    save_texture(img, "basket.png")


def coconut():
    x = np.linspace(-1, 1, SIZE)[None, :].repeat(SIZE, 0)
    y = np.linspace(-1, 1, SIZE)[:, None].repeat(SIZE, 1)
    r = np.sqrt(x ** 2 + y ** 2)
    dark = np.array([46, 28, 22], dtype=float)
    light = np.array([141, 110, 99], dtype=float)
    t = np.clip(1 - r, 0, 1)[..., None]
    img = mix(dark, light, t)
    # Highlight at upper-left
    hl = np.exp(-(((x + 0.4) ** 2 + (y + 0.45) ** 2)) * 12)[..., None]
    img = mix(img, np.array([220, 200, 185], dtype=float), hl * 0.6)
    # Three "eyes" on the coconut, as in real coconuts
    for ex, ey in [(-0.15, 0.25), (0.15, 0.25), (0.0, 0.42)]:
        eye = np.exp(-(((x - ex) ** 2 + (y - ey) ** 2)) * 400)[..., None]
        img = mix(img, np.array([25, 15, 12], dtype=float), eye * 0.9)
    img += rng.normal(0, 5, (SIZE, SIZE, 1))
    save_texture(img, "coconut.png")


# ---------- sounds ----------

RATE = 44100


def write_wav(samples, name):
    os.makedirs(SND, exist_ok=True)
    samples = np.clip(samples, -1, 1)
    data = (samples * 32767).astype("<i2").tobytes()
    path = os.path.join(SND, name)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data)
    print("wrote", name)


def t_axis(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def sweep(f0, f1, seconds, decay):
    t = t_axis(seconds)
    f = np.linspace(f0, f1, t.size)
    phase = 2 * np.pi * np.cumsum(f) / RATE
    env = np.exp(-t * decay)
    return np.sin(phase) * env


def catch_sound():
    main = sweep(600, 1400, 0.18, 12)
    chirp = sweep(1200, 2000, 0.1, 25) * 0.4
    s = np.zeros(max(main.size, chirp.size))
    s[:main.size] += main
    s[:chirp.size] += chirp
    write_wav(s * 0.6, "catch.wav")


def miss_sound():
    t = t_axis(0.35)
    s = sweep(300, 70, 0.35, 6)
    noise = rng.uniform(-1, 1, t.size) * np.exp(-t * 20) * 0.3
    write_wav((s + noise) * 0.7, "miss.wav")


def gameover_sound():
    notes = [261.63, 196.0, 164.81, 130.81]  # C4 G3 E3 C3
    parts = []
    for f in notes:
        t = t_axis(0.3)
        tone = np.sign(np.sin(2 * np.pi * f * t)) * 0.4 + np.sin(2 * np.pi * f * t) * 0.4
        parts.append(tone * np.exp(-t * 7))
    write_wav(np.concatenate(parts) * 0.6, "gameover.wav")


if __name__ == "__main__":
    sand()
    bark()
    leaf()
    basket()
    coconut()
    catch_sound()
    miss_sound()
    gameover_sound()
