"""Generate the village gust as filtered air and soft paper rustles."""
from math import exp, sin
from random import Random
from synthesize_audio import render

rng = Random(172)
air = soft = 0.0


def gust(t):
    global air, soft
    noise = rng.uniform(-1, 1)
    air += .025*(noise-air)
    soft += .18*(noise-soft)
    swell = exp(-((t-1.46)/.81)**2) * min(1, t*6, (3.25-t)*6)
    rustle = sum(exp(-((t-center)/width)**2)
                 for center, width in [(1.02,.06),(1.25,.10),(1.47,.09),(1.78,.12)])
    return swell*(.8*air + .1*soft)*(1+.17*sin(t*18)) + .17*rustle*(soft-air)


if __name__ == "__main__":
    render("village_wind", 3.25, .24, gust)
