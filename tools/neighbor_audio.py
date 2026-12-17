"""Generate the quiet cue for returning the lost apron."""
from math import exp, sin, tau
from synthesize_audio import render


def found(t):
    value = 0
    for start, pitch in [(0, 349.23), (.21, 440), (.51, 523.25)]:
        age = t - start
        if age > 0:
            phase = tau * pitch * age
            value += (sin(phase) + .13*sin(2*phase))*(1-exp(-120*age))*exp(-3.9*age)
    return value * min(1, (1.9-t)*6)


if __name__ == "__main__":
    render("found_apron", 1.9, .21, found)
