"""Generate the three original cues for the stream crossing."""
from math import exp, sin, tau
from synthesize_audio import render
from portrait_audio import paper


def wick(t):
    return (sin(tau * (595*t + 850*t*t)) + .28*sin(tau*1210*t)) * (1-exp(-90*t))*exp(-16*t)


def crossing(t):
    value = 0
    for start, pitch in [(0, 349.23), (.24, 440), (.46, 523.25), (.69, 698.46)]:
        age = t-start
        if age > 0:
            phase = tau*pitch*age
            value += (sin(phase)+.19*sin(phase*2.01))* (1-exp(-140*age))*exp(-4*age)
    return value * min(1,(2.1-t)*8)


if __name__ == "__main__":
    render("wick", .27, .21, wick)
    render("stitch", .13, .18, paper([(.036,.023,1),(.079,.014,.6)]))
    render("crossing", 2.1, .24, crossing)
