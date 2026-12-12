#!/usr/bin/env python3
"""Синтезирует набор из 16 WAV-звуков хоррора (только стандартная библиотека Python)."""

import math
import random
import struct
import wave
from pathlib import Path

SR = 44100


def write_wav(path: Path, samples: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s))
            frames += struct.pack("<h", int(v * 32767))
        wf.writeframes(bytes(frames))


def lowpass(samples: list[float], cutoff_hz: float) -> list[float]:
    rc = 1.0 / (2.0 * math.pi * cutoff_hz)
    dt = 1.0 / SR
    alpha = dt / (rc + dt)
    out = []
    prev = 0.0
    for x in samples:
        prev = prev + alpha * (x - prev)
        out.append(prev)
    return out


def gen_rain(dur: float = 4.0) -> list[float]:
    n = int(SR * dur)
    raw = [random.uniform(-1, 1) * 0.45 for _ in range(n)]
    filtered = lowpass(raw, 850.0)
    fade = int(SR * 0.25)
    for i in range(fade):
        t = i / fade
        filtered[i] = filtered[i] * t + filtered[n - fade + i] * (1.0 - t)
    return filtered[: n - fade]


def gen_thunder(dur: float = 3.2) -> list[float]:
    n = int(SR * dur)
    rumble = lowpass([random.uniform(-1, 1) for _ in range(n)], 130.0)
    out = []
    for i, x in enumerate(rumble):
        t = i / SR
        env = min(1.0, t * 8.0) * math.exp(-t * 1.15)
        sub = math.sin(2 * math.pi * 42 * t) * 0.35 * env
        out.append((x * 2.2 * env) + sub)
    return out


def gen_footstep() -> list[float]:
    n = int(SR * 0.16)
    out = []
    for i in range(n):
        t = i / SR
        env = math.exp(-t * 28.0)
        thud = math.sin(2 * math.pi * (110.0 - t * 260.0) * t) * 0.55
        creak = math.sin(2 * math.pi * 340.0 * t) * 0.12 * math.exp(-t * 35.0)
        noise = random.uniform(-1, 1) * 0.18
        out.append((thud + creak + noise) * env)
    return out


def gen_door_creak() -> list[float]:
    n = int(SR * 0.55)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        freq = 180.0 + math.sin(t * 14.0) * 65.0 + t * 90.0
        phase += 2 * math.pi * freq / SR
        env = math.sin(math.pi * (i / n)) * 0.42
        saw = (math.sin(phase) + 0.5 * math.sin(2 * phase) + 0.25 * math.sin(3 * phase)) * 0.5
        out.append(saw * env)
    return lowpass(out, 1100.0)


def gen_curtain() -> list[float]:
    n = int(SR * 0.35)
    return lowpass([random.uniform(-1, 1) * math.sin(math.pi * i / n) * 0.4 for i in range(n)], 1600.0)


def gen_glass_tap() -> list[float]:
    n = int(SR * 0.36)
    out = [0.0] * n
    for hit_t in (0.01, 0.16):
        start = int(hit_t * SR)
        for j in range(int(0.08 * SR)):
            if start + j >= n:
                break
            t = j / SR
            val = (math.sin(2 * math.pi * 2250 * t) + 0.5 * math.sin(2 * math.pi * 3400 * t)) * math.exp(-t * 55)
            out[start + j] += val * 0.45
    return out


def gen_glass_break() -> list[float]:
    n = int(SR * 0.95)
    out = []
    for i in range(n):
        t = i / SR
        env = math.exp(-t * 4.5)
        shards = math.sin(2 * math.pi * (1800 + (i % 7) * 430) * t) * 0.35
        crash = random.uniform(-1, 1) * 0.75
        out.append((shards + crash) * env)
    return out


def gen_hammer_board() -> list[float]:
    n = int(SR * 0.65)
    out = [0.0] * n
    for hit_t in (0.02, 0.28):
        s = int(hit_t * SR)
        for j in range(int(0.18 * SR)):
            if s + j >= n:
                break
            t = j / SR
            hit = (math.sin(2 * math.pi * 190 * t) * 0.6 + random.uniform(-0.5, 0.5) * 0.4) * math.exp(-t * 28.0)
            out[s + j] += hit
    return out


def gen_click(freq: float = 1350.0) -> list[float]:
    n = int(SR * 0.06)
    return [math.sin(2 * math.pi * freq * (i / SR)) * math.exp(-(i / SR) * 90) * 0.5 for i in range(n)]


def gen_heartbeat() -> list[float]:
    n = int(SR * 0.65)
    out = [0.0] * n
    for beat_t, amp in ((0.02, 0.75), (0.20, 0.48)):
        s = int(beat_t * SR)
        for j in range(int(0.18 * SR)):
            if s + j >= n:
                break
            t = j / SR
            freq = 64.0 - t * 140.0
            out[s + j] += math.sin(2 * math.pi * max(25.0, freq) * t) * math.exp(-t * 20.0) * amp
    return out


def gen_sting() -> list[float]:
    n = int(SR * 1.1)
    out = []
    freqs = (220.0, 233.08, 311.13, 466.16)
    for i in range(n):
        t = i / SR
        env = min(1.0, t * 9.0) * math.exp(-t * 2.2)
        s = sum(math.sin(2 * math.pi * f * t) for f in freqs) / len(freqs)
        out.append(s * env * 0.55)
    return out


def gen_jumpscare() -> list[float]:
    n = int(SR * 1.35)
    out = []
    freqs = (95.0, 142.0, 238.0, 412.0, 680.0)
    for i in range(n):
        t = i / SR
        env = min(1.0, t * 35.0) * math.exp(-t * 1.9)
        s = sum(math.sin(2 * math.pi * (f + math.sin(t * 40) * 18) * t) for f in freqs) * 0.25
        noise = random.uniform(-1, 1) * 0.55
        out.append(math.tanh((s + noise) * 2.2) * env * 0.85)
    return out


def gen_breaker() -> list[float]:
    n = int(SR * 0.35)
    return [
        (math.sin(2 * math.pi * 120 * (i / SR)) * math.exp(-(i / SR) * 18) + random.uniform(-0.3, 0.3) * math.exp(-(i / SR) * 35)) * 0.7
        for i in range(n)
    ]


def gen_power_down() -> list[float]:
    n = int(SR * 1.2)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        freq = max(25.0, 260.0 * math.exp(-t * 2.2))
        phase += 2 * math.pi * freq / SR
        out.append(math.sin(phase) * math.exp(-t * 1.6) * 0.55)
    return out


def gen_chime() -> list[float]:
    n = int(SR * 2.6)
    out = [0.0] * n
    notes = [(0.0, 523.25), (0.55, 659.25), (1.1, 783.99), (1.65, 1046.5)]
    for start_t, f in notes:
        s = int(start_t * SR)
        for j in range(int(1.2 * SR)):
            if s + j >= n:
                break
            t = j / SR
            out[s + j] += math.sin(2 * math.pi * f * t) * math.exp(-t * 2.5) * 0.35
    return out


def main() -> None:
    audio_dir = Path(__file__).resolve().parent.parent / "assets" / "audio"
    files = {
        "rain_loop.wav": gen_rain(),
        "thunder.wav": gen_thunder(),
        "footstep_wood.wav": gen_footstep(),
        "door_creak.wav": gen_door_creak(),
        "curtain_slide.wav": gen_curtain(),
        "glass_tap.wav": gen_glass_tap(),
        "glass_break.wav": gen_glass_break(),
        "hammer_board.wav": gen_hammer_board(),
        "flashlight_click.wav": gen_click(1350.0),
        "pickup.wav": gen_click(1850.0),
        "heartbeat.wav": gen_heartbeat(),
        "sting_spotted.wav": gen_sting(),
        "jumpscare.wav": gen_jumpscare(),
        "breaker_switch.wav": gen_breaker(),
        "power_down.wav": gen_power_down(),
        "clock_chime.wav": gen_chime(),
    }
    for name, samples in files.items():
        write_wav(audio_dir / name, samples)
        print(f"[SFX] Generated {name}")


if __name__ == "__main__":
    main()