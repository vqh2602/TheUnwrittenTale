"""Regenerate the two original mono PCM cues from the repository root."""
from math import exp, sin, tau
import random
import struct
import wave

RATE = 44100


def render(name, duration, peak, sample):
    frames = [sample(i / RATE) for i in range(round(duration * RATE))]
    gain = 32767 * peak / max(map(abs, frames))
    with wave.open(f"game/audio/{name}.wav", "wb") as output:
        output.setparams((1, 2, RATE, 0, "NONE", ""))
        output.writeframes(b"".join(struct.pack("<h", round(gain * x)) for x in frames))


def tap(t):
    body = sin(tau * (460 * t + 0.55 * (1 - exp(-175 * t))))
    edge = 0.38 * sin(tau * 1020 * t) * exp(-100 * t)
    return (body + edge) * (1 - exp(-1300 * t)) * exp(-67 * t)


def opening():
    rng = random.Random(17)
    rustle = 0.0

    def sample(t):
        nonlocal rustle
        rustle += .22 * (rng.uniform(-1, 1) - rustle)
        sound = .48 * rustle * exp(-58 * (t - .36) ** 2)
        for start, hz in [(0, 392), (.19, 493.88), (.41, 587.33), (.74, 880)]:
            age = t - start
            if age < 0:
                continue
            phase = tau * hz * age
            note = sin(phase) + .24 * sin(2.003 * phase) + .12 * sin(3.97 * phase) * exp(-9 * age)
            sound += note * (1 - exp(-160 * age)) * exp(-4.6 * age) * 392 / hz
        return sound * min(1, (2.1 - t) * 5)

    return sample


if __name__ == "__main__":
    render("paper_tap", .13, .19, tap)
    render("opening", 2.1, .28, opening())
