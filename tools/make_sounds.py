# Block sounds: one recognisable character per material, two variants each.
import numpy as np, subprocess, wave, os
S = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'games/afcraft/mods/afcraft/sounds/')
R = 44100

def t(d): return np.arange(int(R * d)) / R
def noise(rng, d, lo, hi):
    n = len(t(d)); f = np.fft.rfft(rng.uniform(-1, 1, n)); hz = np.fft.rfftfreq(n, 1 / R)
    f[(hz < lo) | (hz > hi)] = 0
    x = np.fft.irfft(f, n); return x / np.abs(x).max()
def tone(d, hz, decay): return np.sin(2 * np.pi * hz * t(d)) * np.exp(-t(d) * decay)
def hit(rng, d, lo, hi, decay): return noise(rng, d, lo, hi) * np.exp(-t(d) * decay)
def grains(rng, d, lo, hi, count, decay):
    x = np.zeros(len(t(d)))
    for _ in range(count):
        g = hit(rng, .018, lo, hi, 240) * rng.uniform(.4, 1); at = rng.integers(0, len(x) - len(g)); x[at:at + len(g)] += g
    return x * np.exp(-t(d) * decay)

def make(name, rng, k):
    if name == 'stone':   return hit(rng, .14, 900, 5000, 45) + .8 * tone(.14, 95 * k, 35)
    if name == 'wood':
        x = tone(.16, 210 * k, 38) + .6 * tone(.16, 470 * k, 55) + .25 * hit(rng, .16, 300, 2000, 80)
        return x + np.roll(x, int(R * .045)) * .45
    if name == 'soil':    return hit(rng, .17, 60, 650, 24) + .4 * tone(.17, 70 * k, 25)
    if name == 'sand':    return hit(rng, .24, 2500, 9000, 16) * np.minimum(1, t(.24) * 40)
    if name == 'leaves':  return grains(rng, .26, 3000, 12000, 34, 9)
    if name == 'snow':    return grains(rng, .2, 500, 2600, 45, 11)
    if name == 'metal':   return tone(.4, 620 * k, 11) + .7 * tone(.4, 1570 * k, 14) + .4 * tone(.4, 2630 * k, 18)
    if name == 'glass':
        x = tone(.34, 2100 * k, 16) + .8 * tone(.34, 3350 * k, 20) + .6 * tone(.34, 4700 * k, 24)
        return x + .8 * grains(rng, .34, 4000, 14000, 18, 10)

for i, name in enumerate(['stone', 'wood', 'soil', 'sand', 'leaves', 'snow', 'metal', 'glass']):
    for v, (suffix, k) in enumerate((('', 1.0), ('.1', 0.9))):
        x = make(name, np.random.default_rng(100 + i * 7 + v), k)
        fade = np.minimum(1, np.arange(len(x))[::-1] / 200)
        x = (x * fade / np.abs(x).max() * .6 * 32767).astype('<i2')
        w = wave.open('/tmp/af.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes(x.tobytes()); w.close()
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', '/tmp/af.wav', '-c:a', 'libvorbis',
                        S + 'af_' + name + suffix + '.ogg'], check=True)
