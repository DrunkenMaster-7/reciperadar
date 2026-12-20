"""Makes RecipeRadar's interface sounds.

Each sound is a plucked string, made with the Karplus-Strong method
(a burst of noise fed through a short, fading delay loop). The notes come
from the D major pentatonic scale, close to the drone of a sitar or tanpura,
so the app sounds warm and a little traditional, not like a phone beep.

Run:  python3 tools/make_sounds.py
Writes:  assets/sounds/*.wav  (mono, 22 kHz, 16-bit, a few KB each)
"""
import os
import wave

import numpy as np

RATE = 22050
OUT = os.environ.get("SOUND_OUT") or os.path.join(os.path.dirname(__file__), "..", "assets", "sounds")
rng = np.random.default_rng(7)  # fixed seed, so the sounds never change


def pluck(freq, seconds, brightness=0.5, decay=0.996):
    """One plucked-string note."""
    n = int(RATE * seconds)
    period = int(RATE / freq)
    buf = rng.uniform(-1, 1, period) * brightness
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % period]
        nxt = buf[(i + 1) % period]
        buf[i % period] = decay * 0.5 * (buf[i % period] + nxt)
    fade = np.linspace(1, 0, n) ** 1.5
    return out * fade


def place(parts, seconds):
    """Mixes notes that start at different times."""
    total = np.zeros(int(RATE * seconds))
    for start, note in parts:
        s = int(RATE * start)
        end = min(len(total), s + len(note))
        total[s:end] += note[: end - s]
    return total


def save(name, signal, level=0.35):
    signal = signal / (np.max(np.abs(signal)) or 1) * level
    data = (signal * 32767).astype(np.int16)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(data.tobytes())


D4, A4, D5, A5 = 293.66, 440.0, 587.33, 880.0

os.makedirs(OUT, exist_ok=True)
save("tap", pluck(D5, 0.28, brightness=0.4))                      # opening a dish
save("toggle", pluck(A5, 0.14, brightness=0.25), level=0.22)       # switches
save("enter", place([(0, pluck(D4, 0.7)), (0.09, pluck(A4, 0.6))], 0.75))   # into a planet
save("back", place([(0, pluck(A4, 0.5)), (0.08, pluck(D4, 0.55))], 0.65), level=0.28)  # going back
print("sounds written to", os.path.abspath(OUT))
