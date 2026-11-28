# Sonidos provisionales de TriBlia, sintetizados desde cero (sin muestras ni
# sonidos de otras apps). Se reemplazan por los definitivos cuando lleguen.
#
#   python3 assets/sonidos/generar.py assets/sonidos/provisionales
#
# Identidad sonora
# - Timbres: marimba (madera cálida) para responder, glockenspiel (brillo)
#   para premiar y un colchón suave para los momentos grandes.
# - Tonalidad: Re mayor pentatónico (Re Mi Fa# La Si): todo combina con todo,
#   no hay notas que choquen aunque suenen dos sonidos a la vez.
# - Reglas tomadas del análisis de apps con buena retención (no sus sonidos):
#   la respuesta suena al instante y dura menos de medio segundo; los premios
#   grandes duran 1,5–2,5 s; lo que premia sube, lo que corrige baja; el error
#   es suave (no castiga) y suena más bajo que el acierto; una cadena de
#   aciertos sube un escalón por acierto.
import os
import sys
import wave

import numpy as np
from scipy import signal

SR = 44100
RNG = np.random.default_rng(1909)


def hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


# Re mayor pentatónico, desde Re4.
D4, E4, Fs4, A4, B4 = 62, 64, 66, 69, 71
D5, E5, Fs5, A5, B5 = 74, 76, 78, 81, 83
D6, E6, Fs6, A6, B6 = 86, 88, 90, 93, 95
D3, E3, A3 = 50, 52, 57


def t_axis(dur):
    return np.arange(int(SR * dur)) / SR


def lowpass(x, cutoff, order=2):
    b, a = signal.butter(order, min(cutoff, SR * 0.45) / (SR / 2), "low")
    return signal.lfilter(b, a, x)


def highpass(x, cutoff, order=2):
    b, a = signal.butter(order, cutoff / (SR / 2), "high")
    return signal.lfilter(b, a, x)


def bandpass(x, lo, hi, order=2):
    b, a = signal.butter(order, [lo / (SR / 2), min(hi, SR * 0.45) / (SR / 2)], "band")
    return signal.lfilter(b, a, x)


def tail(x, ms=25):
    """Desvanece el final de una nota para que no haga clic al cortarse."""
    n = min(len(x), int(SR * ms / 1000))
    x = x.copy()
    x[-n:] *= np.linspace(1, 0, n) ** 2
    return x


# --- Instrumentos ------------------------------------------------------------

def marimba(note, dur=0.6, vel=1.0):
    """Barra de madera: parciales 1, 4 y 10 (afinación de marimba) que se
    apagan rápido, más el golpe de la baqueta."""
    t = t_axis(dur)
    f = hz(note)
    bright = 0.6 + 0.4 * vel
    s = (np.sin(2 * np.pi * f * t) * np.exp(-t / 0.45)
         + 0.28 * bright * np.sin(2 * np.pi * f * 3.98 * t) * np.exp(-t / 0.08)
         + 0.08 * bright * np.sin(2 * np.pi * f * 9.9 * t) * np.exp(-t / 0.025))
    mallet = lowpass(RNG.standard_normal(len(t)), 3000) * np.exp(-t / 0.004) * 0.25 * vel
    attack = np.minimum(t / 0.0015, 1.0)
    return tail(vel * (s * attack + mallet))


def glock(note, dur=1.2, vel=1.0):
    """Glockenspiel: parciales inarmónicos de barra metálica, cola larga."""
    t = t_axis(dur)
    f = hz(note)
    parts = [(1.0, 1.0, 0.9), (2.76, 0.35, 0.35), (5.40, 0.18, 0.15), (8.93, 0.08, 0.07)]
    s = sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t / d) for r, a, d in parts)
    attack = np.minimum(t / 0.001, 1.0)
    return tail(vel * s * attack)


def pad(notes, dur=2.0, cutoff=1400, attack=0.12, vel=0.5):
    """Colchón suave: tres sierras desafinadas por nota, filtradas."""
    t = t_axis(dur)
    s = np.zeros(len(t))
    for n in notes:
        for cents in (-7, 0, 7):
            f = hz(n) * 2 ** (cents / 1200)
            s += signal.sawtooth(2 * np.pi * f * t + RNG.uniform(0, 6.28))
    s = lowpass(s / (3 * len(notes)), cutoff, 2)
    env = np.minimum(t / attack, 1.0) * np.exp(-np.maximum(t - attack, 0) / (dur * 0.45))
    return tail(vel * s * env, 60)


def wood_tick(dur=0.05, center=2600, vel=1.0):
    t = t_axis(dur)
    n = bandpass(RNG.standard_normal(len(t)), center * 0.7, center * 1.4)
    click = np.sin(2 * np.pi * center * 0.5 * t) * np.exp(-t / 0.006)
    return tail(vel * (0.6 * n * np.exp(-t / 0.008) + 0.5 * click), 8)


def soft_thud(note, dur=0.32, vel=1.0):
    """Golpe apagado para el error: tono grave que cae un poco + cuerpo."""
    t = t_axis(dur)
    f = hz(note) * (1 - 0.08 * np.minimum(t / dur, 1))
    phase = 2 * np.pi * np.cumsum(f) / SR
    s = np.sin(phase) + 0.35 * np.sin(2 * phase) * np.exp(-t / 0.03)
    body = lowpass(RNG.standard_normal(len(t)), 500) * np.exp(-t / 0.02) * 0.5
    env = np.minimum(t / 0.004, 1.0) * np.exp(-t / 0.11)
    return tail(vel * np.tanh(1.4 * (s + body) * env))


def whoosh(dur=0.6, lo=250, hi=5000, vel=1.0, rising=True):
    """Ruido que barre de grave a agudo (o al revés)."""
    t = t_axis(dur)
    noise = RNG.standard_normal(len(t))
    out = np.zeros(len(t))
    steps = 24
    edges = np.linspace(0, len(t), steps + 1).astype(int)
    for i in range(steps):
        k = (i + 0.5) / steps
        if not rising:
            k = 1 - k
        c = lo * (hi / lo) ** k
        seg = bandpass(noise, c * 0.7, c * 1.4)[edges[i]:edges[i + 1]]
        out[edges[i]:edges[i + 1]] = seg
    shape = np.sin(np.pi * np.minimum(t / dur, 1)) ** 1.5
    return tail(vel * out * shape)


def crackle(dur=0.6, density=60, vel=1.0):
    """Chispas de fuego: clics sueltos y filtrados."""
    t = t_axis(dur)
    out = np.zeros(len(t))
    for _ in range(int(density * dur)):
        i = RNG.integers(0, len(t) - 200)
        out[i:i + 200] += RNG.standard_normal(200) * np.exp(-np.arange(200) / 25) * RNG.uniform(0.3, 1)
    out = highpass(out, 1500)
    return tail(vel * out * np.exp(-t / (dur * 0.6)))


def sparkle(dur=0.6, start=A5, count=9, vel=0.4):
    """Brillo: granos de glockenspiel en notas pentatónicas agudas."""
    scale = [D6, E6, Fs6, A6, B6, D6 + 12, E6 + 12]
    out = np.zeros(int(SR * (dur + 0.8)))
    for i in range(count):
        at = int(SR * dur * i / count + RNG.uniform(0, 0.02) * SR)
        g = glock(RNG.choice(scale), 0.7, vel * (1 - 0.6 * i / count))
        out[at:at + len(g)] += g[: len(out) - at]
    return out


# --- Mezcla --------------------------------------------------------------

class Mix:
    """Mezcla estéreo: cada pieza entra en un tiempo y una posición."""

    def __init__(self):
        self.parts = []

    def add(self, sound, at=0.0, pan=0.0, gain=1.0):
        self.parts.append((int(SR * at), sound * gain, pan))
        return self

    def render(self):
        n = max(o + len(s) for o, s, _ in self.parts)
        out = np.zeros((2, n))
        for o, s, pan in self.parts:
            left = np.cos((pan + 1) * np.pi / 4)
            right = np.sin((pan + 1) * np.pi / 4)
            out[0, o:o + len(s)] += s * left
            out[1, o:o + len(s)] += s * right
        return out


def room(stereo, wet=0.16, size=0.9, predelay=0.012):
    """Sala pequeña: respuesta al impulso sintética, distinta por canal."""
    if wet <= 0:
        return stereo
    n = int(SR * size)
    t = np.arange(n) / SR
    out = []
    for ch in range(2):
        ir = lowpass(RNG.standard_normal(n), 6000) * np.exp(-t / (size / 5.5))
        ir = np.concatenate([np.zeros(int(SR * predelay)), ir])
        ir /= np.sqrt(np.sum(ir ** 2))
        wet_sig = signal.fftconvolve(stereo[ch], ir)[: stereo.shape[1] + len(ir)]
        dry = np.pad(stereo[ch], (0, len(wet_sig) - stereo.shape[1]))
        out.append(dry * (1 - wet) + wet_sig * wet * 0.5)
    return np.array(out)


def master(stereo, target_rms_db, peak_db=-1.0):
    """Limpia graves, nivela el volumen percibido y limita el pico."""
    x = np.array([highpass(ch, 90) for ch in stereo])
    # Volumen percibido: RMS de la ventana de 100 ms más fuerte, así un sonido
    # corto y uno largo con el mismo golpe suenan igual de fuertes.
    mono = x.mean(axis=0)
    win = int(SR * 0.1)
    power = np.convolve(mono ** 2, np.ones(win) / win, mode="valid") if len(mono) > win else [np.mean(mono ** 2)]
    rms = np.sqrt(np.max(power))
    x *= 10 ** (target_rms_db / 20) / max(rms, 1e-9)
    ceiling = 10 ** (peak_db / 20)
    x = np.tanh(x / ceiling) * ceiling            # limitador suave
    # corta el silencio final y desvanece 20 ms
    energy = np.max(np.abs(x), axis=0)
    idx = np.where(energy > 10 ** (-60 / 20))[0]
    end = (idx[-1] if len(idx) else x.shape[1] - 1) + int(SR * 0.02)
    x = x[:, :end]
    fade = min(x.shape[1], int(SR * 0.02))
    x[:, -fade:] *= np.linspace(1, 0, fade)
    return x


def save(out_dir, name, stereo, level, wet=0.16, boost=0.0):
    """level: 'toque' (muy bajo), 'error' (bajo), 'respuesta' o 'premio'
    (el más alto). boost suma decibeles (el combo crece en cada escalón)."""
    target = {"toque": -24.0, "error": -20.0, "respuesta": -17.0, "premio": -14.0}[level] + boost
    x = master(room(stereo, wet), target)
    path = os.path.join(out_dir, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x.T * 32767).astype("<i2").tobytes())
    return x


# --- Los sonidos ----------------------------------------------------------

def build(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    made = {}

    def s(name, mix, level, wet=0.16, boost=0.0):
        made[name] = save(out_dir, name, mix.render(), level, wet, boost)

    # Tocar una opción o una palabra: tic de madera seco.
    s("toque", Mix().add(wood_tick(0.05), pan=0.0), "toque", wet=0)

    # Acierto: cuarta ascendente La5 → Re6 en marimba, con un brillo de
    # glockenspiel en la segunda nota. Breve y alegre.
    s("acierto", Mix()
      .add(marimba(A5, 0.35, 0.9), 0.0, -0.15)
      .add(marimba(D6, 0.6, 1.0), 0.075, 0.15)
      .add(glock(D6 + 12, 0.6, 0.18), 0.075, 0.25), "respuesta")

    # Error: dos golpes apagados que bajan un semitono. Suave, sin zumbido:
    # corrige, no castiga.
    s("error", Mix()
      .add(soft_thud(E3, 0.3, 0.9), 0.0, -0.1)
      .add(soft_thud(E3 - 1, 0.38, 0.8), 0.13, 0.1), "error", wet=0.08)

    # Cadena de aciertos: un escalón pentatónico por acierto seguido, cada vez
    # más brillante; desde el tercero se suma la tercera arriba.
    steps = [D5, E5, Fs5, A5, B5]
    for i, n in enumerate(steps):
        m = Mix().add(marimba(n, 0.45, 0.75 + 0.06 * i), 0, -0.1 + 0.05 * i)
        if i >= 2:
            m.add(marimba(n + 4 if i != 3 else n + 5, 0.4, 0.4), 0.02, 0.2)
        m.add(glock(n + 12, 0.4, 0.06 + 0.04 * i), 0.0, 0.3)
        s(f"combo_{i + 1}", m, "respuesta", boost=0.6 * i)

    # En fuego (5 seguidos): ráfaga que sube, chispas y acorde de Re mayor.
    s("en_fuego", Mix()
      .add(whoosh(0.5, 300, 6000, 0.8), 0.0, 0.0)
      .add(crackle(1.0, 70, 0.5), 0.25, 0.3)
      .add(marimba(D5, 1.0, 1.0), 0.42, -0.3)
      .add(marimba(Fs5, 1.0, 0.9), 0.42, 0.0)
      .add(marimba(A5, 1.0, 0.9), 0.42, 0.3)
      .add(glock(D6, 1.4, 0.45), 0.44, 0.1)
      .add(sparkle(0.5, vel=0.25), 0.5, 0.0), "premio")

    # Lección completa: arpegio Re–Fa#–La–Re ascendente, acorde final con
    # colchón y brillo. Unos 2 s.
    arp = [(0.00, D5, -0.3), (0.10, Fs5, -0.1), (0.20, A5, 0.1), (0.30, D6, 0.3)]
    m = Mix()
    for at, n, pan in arp:
        m.add(marimba(n, 0.7, 0.9), at, pan)
    m.add(glock(D6, 1.8, 0.5), 0.42, 0.0)
    m.add(glock(A5, 1.8, 0.3), 0.42, -0.2)
    m.add(pad([D4, Fs4, A4, D5], 2.0, 1600, 0.08, 0.35), 0.38, 0.0)
    m.add(sparkle(0.55, vel=0.22), 0.5, 0.0)
    s("leccion_completa", m, "premio", wet=0.2)

    # Lección sin terminar: tres notas que bajan despacio, con colchón tibio.
    # Invita a volver, no suena a derrota.
    s("leccion_fallida", Mix()
      .add(marimba(A4, 0.7, 0.7), 0.0, 0.2)
      .add(marimba(Fs4, 0.7, 0.65), 0.2, 0.0)
      .add(marimba(D4, 1.0, 0.7), 0.4, -0.2)
      .add(pad([D3 + 12, A3 + 12], 1.4, 900, 0.2, 0.25), 0.35, 0.0), "error", wet=0.2)

    # Racha +1 día: chispas de fuego, dos campanas que suben y colchón.
    s("racha", Mix()
      .add(crackle(0.7, 80, 0.6), 0.0, 0.0)
      .add(whoosh(0.35, 400, 3000, 0.4), 0.0, 0.0)
      .add(glock(A5, 1.2, 0.55), 0.18, -0.2)
      .add(glock(D6, 1.5, 0.65), 0.34, 0.2)
      .add(pad([D4, A4, D5], 1.6, 1500, 0.1, 0.25), 0.3, 0.0), "premio", wet=0.2)

    # Cofre o recompensa: glissando rápido hacia arriba y acorde brillante.
    m = Mix()
    for i, n in enumerate([D5, E5, Fs5, A5, B5, D6, E6, Fs6]):
        m.add(glock(n, 0.5, 0.3 + 0.03 * i), 0.03 * i, -0.4 + 0.1 * i)
    m.add(marimba(D6, 0.8, 0.9), 0.26, 0.0)
    m.add(marimba(A5, 0.8, 0.7), 0.26, -0.2)
    m.add(sparkle(0.4, vel=0.2), 0.3, 0.0)
    s("recompensa", m, "premio")

    # Versículo dominado («en tu corazón»): campana grave y cálida con
    # quinta y octava, colchón amplio. El sonido más solemne del juego.
    s("dominado", Mix()
      .add(glock(D4, 2.4, 0.7), 0.0, 0.0)
      .add(glock(A4, 2.2, 0.4), 0.14, -0.3)
      .add(glock(D5, 2.2, 0.35), 0.28, 0.3)
      .add(pad([D3 + 12, A3 + 12, D4 + 12, Fs4 + 12], 2.6, 1200, 0.3, 0.3), 0.1, 0.0), "premio", wet=0.25)

    # Subir de nivel: arpegio de dos octavas y acorde final con todo.
    m = Mix()
    for i, n in enumerate([D4, Fs4, A4, D5, Fs5, A5, D6]):
        m.add(marimba(n + 0, 0.6, 0.8 + 0.03 * i), 0.07 * i, -0.45 + 0.15 * i)
    for n, pan in [(D6, 0.0), (Fs5, -0.3), (A5, 0.3)]:
        m.add(glock(n, 2.0, 0.45), 0.52, pan)
    m.add(pad([D4, Fs4, A4, D5], 2.4, 2000, 0.06, 0.4), 0.5, 0.0)
    m.add(sparkle(0.8, vel=0.25), 0.6, 0.0)
    s("nivel", m, "premio", wet=0.22)

    # Reloj (juegos contra el tiempo): tic, y uno más agudo al final.
    s("reloj", Mix().add(wood_tick(0.04, 2200, 0.8)), "toque", wet=0)
    s("reloj_final", Mix().add(wood_tick(0.05, 3200, 1.0)).add(glock(A6, 0.15, 0.3), 0, 0), "toque", wet=0)

    return made


if __name__ == "__main__":
    build(sys.argv[1] if len(sys.argv) > 1 else "provisionales")
    print("ok")
