import os
import math
import numpy as np
import soundfile as sf
from scipy.signal import butter, lfilter

SR = 44100
BGM_DIR = r"e:\Project\Da Vinci Sense\assets\audio\bgm"

def midi_to_hz(m):
    return 440.0 * (2.0 ** ((m - 69) / 12.0))

def lowpass(sig, cutoff, sr=SR, order=2):
    nyq = 0.5 * sr
    norm = min(max(cutoff / nyq, 0.001), 0.99)
    b, a = butter(order, norm, btype="low")
    return lfilter(b, a, sig)

def add_stereo_note(buf_l, buf_r, start_sec, note_l, note_r, pan=0.0, gain=1.0):
    idx = int(start_sec * SR)
    if idx >= len(buf_l):
        return
    n = min(len(note_l), len(buf_l) - idx)
    if n <= 0:
        return
    lg = gain * math.cos((pan + 1.0) * math.pi / 4.0)
    rg = gain * math.sin((pan + 1.0) * math.pi / 4.0)
    buf_l[idx:idx + n] += note_l[:n] * lg
    buf_r[idx:idx + n] += note_r[:n] * rg

def synth_lute(freq, dur=1.4):
    n = int(dur * SR)
    t = np.arange(n) / SR
    attack = 1.0 - np.exp(-t / 0.004)
    sig = (
        1.00 * np.sin(2 * np.pi * freq * t) * np.exp(-t * 2.4)
        + 0.55 * np.sin(2 * np.pi * 2 * freq * t) * np.exp(-t * 4.2)
        + 0.28 * np.sin(2 * np.pi * 3 * freq * t) * np.exp(-t * 7.0)
        + 0.14 * np.sin(2 * np.pi * 4 * freq * t) * np.exp(-t * 11.0)
        + 0.06 * np.sin(2 * np.pi * 5 * freq * t) * np.exp(-t * 15.0)
    )
    sig = sig * attack
    sig = lowpass(sig, min(freq * 6.5, 5200.0))
    rng = np.random.default_rng(int(freq * 100))
    click_len = min(int(0.012 * SR), n)
    click = rng.normal(0, 0.08, click_len) * np.exp(-np.arange(click_len) / (0.003 * SR))
    sig[:click_len] += click
    fade = min(int(0.02 * SR), n)
    sig[-fade:] *= np.linspace(1.0, 0.0, fade)
    return sig * 0.24, sig * 0.24

def synth_harpsichord(freq, dur=1.1):
    n = int(dur * SR)
    t = np.arange(n) / SR
    attack = 1.0 - np.exp(-t / 0.002)
    sig = (
        0.75 * np.sin(2 * np.pi * freq * t) * np.exp(-t * 3.0)
        + 0.65 * np.sin(2 * np.pi * 2 * freq * t) * np.exp(-t * 3.6)
        + 0.45 * np.sin(2 * np.pi * 3 * freq * t) * np.exp(-t * 4.8)
        + 0.30 * np.sin(2 * np.pi * 4 * freq * t) * np.exp(-t * 6.5)
        + 0.18 * np.sin(2 * np.pi * 5 * freq * t) * np.exp(-t * 8.5)
    )
    sig = lowpass(sig * attack, min(freq * 8.0, 6800.0))
    fade = min(int(0.015 * SR), n)
    sig[-fade:] *= np.linspace(1.0, 0.0, fade)
    return sig * 0.16, sig * 0.16

def synth_pizzicato(freq, dur=0.45):
    n = int(dur * SR)
    t = np.arange(n) / SR
    attack = 1.0 - np.exp(-t / 0.005)
    sig = (
        1.0 * np.sin(2 * np.pi * freq * t) * np.exp(-t * 7.5)
        + 0.45 * np.sin(2 * np.pi * 2 * freq * t) * np.exp(-t * 12.0)
        + 0.18 * np.sin(2 * np.pi * 3 * freq * t) * np.exp(-t * 18.0)
    )
    sig = lowpass(sig * attack, min(freq * 4.5, 3200.0))
    fade = min(int(0.02 * SR), n)
    sig[-fade:] *= np.linspace(1.0, 0.0, fade)
    return sig * 0.25, sig * 0.25

def synth_cello_pad(freq, dur=2.2):
    n = int(dur * SR)
    t = np.arange(n) / SR
    att = int(min(0.22 * SR, n * 0.25))
    rel = int(min(0.28 * SR, n * 0.3))
    env = np.ones(n)
    if att > 0:
        env[:att] = np.sin(np.linspace(0, np.pi / 2, att)) ** 2
    if rel > 0:
        env[-rel:] = np.cos(np.linspace(0, np.pi / 2, rel)) ** 2
    s1 = (
        0.85 * np.sin(2 * np.pi * freq * t)
        + 0.38 * np.sin(2 * np.pi * 2 * freq * t)
        + 0.16 * np.sin(2 * np.pi * 3 * freq * t)
        + 0.07 * np.sin(2 * np.pi * 4 * freq * t)
    )
    s2 = (
        0.85 * np.sin(2 * np.pi * (freq * 1.0022) * t + 0.4)
        + 0.35 * np.sin(2 * np.pi * (2 * freq * 1.0022) * t + 0.7)
        + 0.14 * np.sin(2 * np.pi * (3 * freq * 1.0022) * t + 1.1)
    )
    l = lowpass(0.5 * (s1 + 0.7 * s2) * env, min(freq * 4.5, 2400.0))
    r = lowpass(0.5 * (0.7 * s1 + s2) * env, min(freq * 4.5, 2400.0))
    return l * 0.14, r * 0.14

def synth_harp(freq, dur=2.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    attack = 1.0 - np.exp(-t / 0.006)
    sig = (
        1.0 * np.sin(2 * np.pi * freq * t) * np.exp(-t * 1.8)
        + 0.35 * np.sin(2 * np.pi * 2 * freq * t) * np.exp(-t * 3.2)
        + 0.12 * np.sin(2 * np.pi * 3 * freq * t) * np.exp(-t * 5.5)
    )
    sig = lowpass(sig * attack, min(freq * 5.5, 4800.0))
    fade = min(int(0.03 * SR), n)
    sig[-fade:] *= np.linspace(1.0, 0.0, fade)
    return sig * 0.22, sig * 0.22

def synth_wood_tick(bright=False):
    dur = 0.09
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = 920.0 if bright else 620.0
    rng = np.random.default_rng(42 if bright else 17)
    sig = (
        0.65 * np.sin(2 * np.pi * f * t) * np.exp(-t * 55.0)
        + 0.35 * np.sin(2 * np.pi * f * 1.48 * t) * np.exp(-t * 80.0)
        + 0.12 * rng.normal(0, 1, n) * np.exp(-t * 110.0)
    )
    return sig * 0.13, sig * 0.13

def synth_frame_drum():
    dur = 0.24
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = 95.0 + 45.0 * np.exp(-t * 45.0)
    sig = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 14.0)
    sig = lowpass(sig, 420.0)
    return sig * 0.22, sig * 0.22

def simple_reverb(buf_l, buf_r, wet=0.22):
    taps_l = [(0.029, 0.38), (0.047, 0.28), (0.073, 0.20), (0.113, 0.14), (0.167, 0.09)]
    taps_r = [(0.033, 0.36), (0.053, 0.27), (0.079, 0.19), (0.121, 0.13), (0.179, 0.08)]
    rev_l = np.zeros_like(buf_l)
    rev_r = np.zeros_like(buf_r)
    for d, g in taps_l:
        k = int(d * SR)
        rev_l[k:] += buf_r[:-k] * g
    for d, g in taps_r:
        k = int(d * SR)
        rev_r[k:] += buf_l[:-k] * g
    rev_l = lowpass(rev_l, 3200.0)
    rev_r = lowpass(rev_r, 3200.0)
    return (1.0 - wet) * buf_l + wet * rev_l, (1.0 - wet) * buf_r + wet * rev_r

TRACKS = [
    {
        "file": "phrase_01_atelier_lute.ogg",
        "bpm": 94, "root": 62, "scale": [0, 2, 3, 5, 7, 9, 10],
        "chords_a": [(0, 4, 7), (5, 9, 12), (7, 10, 14), (3, 7, 10)],
        "chords_b": [(5, 9, 12), (2, 5, 9), (3, 7, 10), (7, 11, 14)],
        "lead": "lute", "counter": "harpsichord", "perc": "tick", "density": 0.85, "seed": 101,
    },
    {
        "file": "phrase_02_chamber_strings.ogg",
        "bpm": 88, "root": 55, "scale": [0, 2, 3, 5, 7, 8, 10],
        "chords_a": [(0, 3, 7), (8, 12, 15), (3, 7, 10), (7, 10, 14)],
        "chords_b": [(3, 7, 10), (5, 8, 12), (8, 12, 15), (7, 11, 14)],
        "lead": "lute", "counter": "harp", "perc": "drum", "density": 0.80, "seed": 202,
    },
    {
        "file": "phrase_03_golden_ratio_harp.ogg",
        "bpm": 96, "root": 60, "scale": [0, 2, 4, 6, 7, 9, 11],
        "chords_a": [(0, 4, 7), (2, 6, 9), (7, 11, 14), (4, 7, 11)],
        "chords_b": [(9, 12, 16), (6, 9, 12), (2, 6, 9), (7, 11, 14)],
        "lead": "harp", "counter": "lute", "perc": "tick", "density": 0.88, "seed": 303,
    },
    {
        "file": "phrase_04_nocturne_cello.ogg",
        "bpm": 82, "root": 52, "scale": [0, 2, 3, 5, 7, 8, 10],
        "chords_a": [(0, 3, 7), (7, 10, 14), (8, 12, 15), (5, 8, 12)],
        "chords_b": [(3, 7, 10), (8, 12, 15), (5, 9, 12), (7, 11, 14)],
        "lead": "lute", "counter": "harp", "perc": "drum", "density": 0.78, "seed": 404,
    },
    {
        "file": "phrase_05_harpsichord_canon.ogg",
        "bpm": 100, "root": 65, "scale": [0, 2, 4, 5, 7, 9, 10],
        "chords_a": [(0, 4, 7), (7, 10, 14), (9, 12, 16), (5, 9, 12)],
        "chords_b": [(5, 9, 12), (2, 5, 9), (10, 14, 17), (7, 11, 14)],
        "lead": "harpsichord", "counter": "lute", "perc": "tick", "density": 0.90, "seed": 505,
    },
    {
        "file": "phrase_06_quiet_contemplation.ogg",
        "bpm": 78, "root": 57, "scale": [0, 2, 3, 5, 7, 9, 10],
        "chords_a": [(0, 3, 7), (5, 9, 12), (3, 7, 10), (7, 10, 14)],
        "chords_b": [(2, 5, 9), (5, 9, 12), (3, 7, 10), (7, 11, 14)],
        "lead": "harp", "counter": "lute", "perc": "none", "density": 0.76, "seed": 606,
    },
    {
        "file": "phrase_07_enigma_tension.ogg",
        "bpm": 94, "root": 61, "scale": [0, 2, 3, 5, 7, 8, 11],
        "chords_a": [(0, 3, 7), (8, 12, 15), (5, 8, 12), (7, 11, 14)],
        "chords_b": [(3, 7, 11), (8, 12, 15), (2, 5, 8), (7, 11, 14)],
        "lead": "lute", "counter": "harpsichord", "perc": "tick", "density": 0.88, "seed": 707,
    },
    {
        "file": "phrase_08_madness_cadence.ogg",
        "bpm": 106, "root": 62, "scale": [0, 2, 3, 5, 7, 8, 11],
        "chords_a": [(0, 3, 7), (8, 12, 15), (5, 8, 12), (7, 11, 14)],
        "chords_b": [(10, 14, 17), (5, 8, 12), (8, 12, 15), (7, 11, 14)],
        "lead": "harpsichord", "counter": "lute", "perc": "drum_tick", "density": 0.94, "seed": 808,
    },
]

def play_voice(kind, midi_note, dur):
    hz = midi_to_hz(midi_note)
    if kind == "lute":
        return synth_lute(hz, dur)
    if kind == "harpsichord":
        return synth_harpsichord(hz, dur)
    if kind == "harp":
        return synth_harp(hz, dur)
    if kind == "pizz":
        return synth_pizzicato(hz, dur)
    return synth_cello_pad(hz, dur)

def generate_track(cfg):
    rng = np.random.default_rng(cfg["seed"])
    bpm = cfg["bpm"]
    beat_sec = 60.0 / bpm
    bar_sec = 4.0 * beat_sec
    num_bars = max(48, int(round(180.0 / bar_sec / 4.0) * 4))
    total_sec = num_bars * bar_sec
    total_samples = int(round(total_sec * SR))
    tail_samples = int(3.0 * SR)
    buf_l = np.zeros(total_samples + tail_samples, dtype=np.float64)
    buf_r = np.zeros(total_samples + tail_samples, dtype=np.float64)

    root = cfg["root"]
    scale = cfg["scale"]
    motif_a = [0, 2, 4, 2, 5, 4, 2, 1]
    motif_b = [4, 5, 6, 4, 3, 2, 4, 2]
    arp_pattern = [0, 1, 2, 1, 0, 2, 1, 2]

    for bar in range(num_bars):
        bar_start = bar * bar_sec
        if bar < 16:
            section = "A"
        elif bar < 32:
            section = "B"
        elif bar < num_bars - 16:
            section = "C"
        else:
            section = "A2"

        chords = cfg["chords_b"] if section in ("B", "C") else cfg["chords_a"]
        chord = chords[bar % len(chords)]

        pad_l, pad_r = synth_cello_pad(midi_to_hz(root + chord[0] - 12), bar_sec * 1.08)
        pad_gain = 0.75 if section == "C" else 0.95
        add_stereo_note(buf_l, buf_r, bar_start, pad_l, pad_r, pan=-0.15, gain=pad_gain)

        if section in ("B", "A2"):
            pad2_l, pad2_r = synth_cello_pad(midi_to_hz(root + chord[1]), bar_sec * 1.05)
            add_stereo_note(buf_l, buf_r, bar_start, pad2_l, pad2_r, pan=0.22, gain=0.65)

        for beat in range(4):
            t_beat = bar_start + beat * beat_sec
            bass_off = chord[0] if beat in (0, 2) else chord[2 if beat == 1 else 1]
            p_l, p_r = synth_pizzicato(midi_to_hz(root + bass_off - 12), 0.42)
            p_gain = 0.95 if beat in (0, 2) else 0.70
            if section == "C" and beat in (1, 3):
                p_gain *= 0.45
            add_stereo_note(buf_l, buf_r, t_beat, p_l, p_r, pan=-0.18, gain=p_gain)

        for step in range(8):
            t_step = bar_start + step * (beat_sec * 0.5)
            if rng.random() > cfg["density"] and step not in (0, 4):
                continue
            deg = chord[arp_pattern[step]]
            oct_shift = 12 if (section in ("B", "A2") and step % 4 == 2) else 0
            n_l, n_r = play_voice(cfg["lead"], root + deg + oct_shift, 0.95)
            pan = -0.30 if step % 2 == 0 else 0.28
            gain = 0.85 if step in (0, 4) else 0.62
            add_stereo_note(buf_l, buf_r, t_step, n_l, n_r, pan=pan, gain=gain)

        motif = motif_b if section in ("B", "C") else motif_a
        if bar % 2 == 0 or section in ("B", "A2"):
            for i in range(4):
                t_mel = bar_start + i * beat_sec + (0.0 if i % 2 == 0 else 0.5 * beat_sec)
                if t_mel >= bar_start + bar_sec:
                    continue
                deg_idx = (motif[(bar + i) % len(motif)] + (1 if bar % 4 == 3 else 0)) % len(scale)
                mel_midi = root + 12 + scale[deg_idx]
                voice = cfg["counter"] if section in ("B", "A2") else cfg["lead"]
                m_l, m_r = play_voice(voice, mel_midi, 1.15)
                add_stereo_note(buf_l, buf_r, t_mel, m_l, m_r, pan=0.18, gain=0.78)

        if cfg["perc"] != "none" and section != "C":
            for beat in range(4):
                t_p = bar_start + beat * beat_sec
                if "drum" in cfg["perc"] and beat in (0, 2):
                    d_l, d_r = synth_frame_drum()
                    add_stereo_note(buf_l, buf_r, t_p, d_l, d_r, pan=0.0, gain=0.55 if beat == 0 else 0.38)
                if "tick" in cfg["perc"]:
                    tk_l, tk_r = synth_wood_tick(bright=(beat == 0))
                    add_stereo_note(buf_l, buf_r, t_p + 0.5 * beat_sec, tk_l, tk_r, pan=0.35 if beat % 2 == 0 else -0.35, gain=0.45)

    buf_l, buf_r = simple_reverb(buf_l, buf_r, wet=0.22)

    out_l = buf_l[:total_samples].copy()
    out_r = buf_r[:total_samples].copy()
    out_l[:tail_samples] += buf_l[total_samples:]
    out_r[:tail_samples] += buf_r[total_samples:]

    xf = int(0.015 * SR)
    fade_in = np.linspace(0.0, 1.0, xf)
    fade_out = np.linspace(1.0, 0.0, xf)
    out_l[:xf] = out_l[:xf] * fade_in + out_l[-xf:] * fade_out * 0.25
    out_r[:xf] = out_r[:xf] * fade_in + out_r[-xf:] * fade_out * 0.25

    peak = max(np.max(np.abs(out_l)), np.max(np.abs(out_r)), 1e-6)
    target = 0.70 / peak
    stereo = np.column_stack([out_l * target, out_r * target]).astype(np.float32)

    out_path = os.path.join(BGM_DIR, cfg["file"])
    chunk = SR * 5
    with sf.SoundFile(out_path, "w", SR, 2, format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(stereo), chunk):
            f.write(stereo[i:i + chunk])
    size_mb = os.path.getsize(out_path) / (1024 * 1024)
    print(f"Generated {cfg['file']}: {total_sec:.1f}s ({num_bars} bars @ {bpm} BPM), {size_mb:.2f} MB", flush=True)

if __name__ == "__main__":
    os.makedirs(BGM_DIR, exist_ok=True)
    for f in os.listdir(BGM_DIR):
        if f.endswith(".wav"):
            os.remove(os.path.join(BGM_DIR, f))
    for cfg in TRACKS:
        generate_track(cfg)
