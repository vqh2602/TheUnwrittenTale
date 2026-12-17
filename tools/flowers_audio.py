"""Synthesize original seed and bloom cues."""
from math import exp, sin, tau
from synthesize_audio import render
from portrait_audio import paper


def bloom(t):
    value = 0
    for start, hz in [(0, 440), (.24, 523.25), (.55, 659.25), (.87, 783.99)]:
        age = t-start
        if age > 0:
            phase = tau*hz*age
            value += (sin(phase)+.18*sin(phase*2.01))* (1-exp(-95*age))*exp(-3.5*age)
    return value*min(1,(2.2-t)*6)


if __name__ == "__main__":
    render("flower_seed", .24, .19, paper([(.034,.014,1),(.095,.037,.7)]))
    render("flower_bloom", 2.2, .25, bloom)
