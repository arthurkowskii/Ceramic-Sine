import io
import os
from pathlib import Path
import sys
import urllib.request
import wave
import zipfile

import numpy as np
import pedalboard as pb

root = Path(__file__).resolve().parent.parent
installed = Path(os.environ["LOCALAPPDATA"]) / "Programs/Common/VST3"
plugin = os.environ.get("CERAMIC_SINE_PLUGIN") or str(
    root / "build/CeramicSine_artefacts/Release/VST3/Ceramic Sine.vst3/Contents/x86_64-win/Ceramic Sine.vst3"
    if "--installed" not in sys.argv
    else installed / "Ceramic Sine.vst3/Contents/x86_64-win/Ceramic Sine.vst3"
)
p = pb.load_plugin(plugin)
assert set(p.parameters) >= {"algorithm", "articulation", "harmonicity"}

if "--speech" in sys.argv:
    archive = zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(
        "https://arugula-avocado-62bx.squarespace.com/s/SoundsWAV.zip", timeout=15
    ).read()))
    for i in (1, 9):
        with wave.open(io.BytesIO(archive.read(f"SoundsWAV/Sentences/S{i}natural.wav"))) as f:
            data = np.frombuffer(f.readframes(f.getnframes()), dtype="<i2") / 32768.0
            audio = np.interp(np.arange(0, len(data) - 1, f.getframerate() / 48000),
                              np.arange(len(data)), data).astype("f")
        result = p.process(audio, 48000, buffer_size=256)
        print(i, "speech input / output RMS", np.std(audio), np.std(result), "peak", abs(result).max())
        assert np.isfinite(result).all() and np.std(result) > 0.001 and abs(result).max() < 1
    sys.exit(0)

sr = 48000
t = np.arange(sr) / sr
vowel = sum(
    np.sin(2 * np.pi * t * f) * sum(1 / (1 + ((f - c) / 80) ** 2) for c in (500, 1500, 2600))
    for f in range(100, 4800, 100)
)
x = np.tile((vowel * 0.08).astype("f"), (2, 1))


def peaks(y):
    v = abs(np.fft.rfft(y[0, -24000:] * np.hanning(24000)))
    k = np.where((v[1:-1] > v[:-2]) & (v[1:-1] > v[2:]) & (v[1:-1] > v.max() * 0.05))[0] + 1
    return k[np.argsort(-v[k])][:6] * 2


for mode, name in enumerate(("Speech", "Spectral", "Ceramic", "Hybrid")):
    p.parameters["algorithm"].raw_value = mode / 3
    p.articulation = 0.5
    p.harmonicity = 0.0
    y = p.process(x, sr, buffer_size=128)
    print(name, peaks(y), np.std(y))
    assert np.std(y) > 0.001 and np.array_equal(y, p.process(x, sr, buffer_size=511))
    assert np.array_equal(y[0], y[1])
    assert np.max(abs(p.process(np.zeros_like(x), sr, reset=False)[:, sr // 2:])) < 1e-6
    if mode == 0:
        assert all(min(abs(peaks(y) - f)) < 180 for f in (500, 1500, 2600))
    if mode == 3:
        assert any(min(abs(peaks(y) - f)) < 20 for f in (100, 200))
    p.articulation = 0.8
    y_art = p.process(x, sr)
    p.articulation = 0.5
    p.harmonicity = 1.0
    y_harm = p.process(x, sr)
    assert np.std(y - y_art) > 0.0001 and np.std(y_art - y_harm) > 0.0001

rng = np.random.default_rng(77)
for rate in (22050, 44100, 48000, 88200, 96000, 192000):
    for i in range(20):
        data = rng.uniform(-4, 4, (2, rate // 10)).astype("f")
        for key in ("algorithm", "articulation", "harmonicity"):
            p.parameters[key].raw_value = float(rng.random())
        y = p.process(data, rate, buffer_size=127, reset=i == 0)
        assert np.isfinite(y).all() and abs(y).max() < 1, (rate, i)
    p.parameters["algorithm"].raw_value = rng.random()
    tail = p.process(np.zeros((2, rate), dtype="f"), rate, buffer_size=127)
    assert abs(tail[:, -rate // 2:]).max() < 0.0001
    print(rate, "OK")
