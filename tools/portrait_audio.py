"""Render original portrait cues from the project root with Python 3."""
from math import exp, sin, tau
from random import Random
from synthesize_audio import render


def paper(strokes):
    rng = Random(73)
    low = high = 0.0

    def sample(t):
        nonlocal low, high
        noise = rng.uniform(-1, 1)
        high += .52 * (noise - high)
        low += .12 * (high - low)
        envelope = sum(amp * exp(-((t - start) / width)**2)
                       for start, width, amp in strokes)
        return (high - low) * envelope * (.76 + .24 * sin(355*t + 2*sin(75*t)))
    return sample


def chirp(t):
    voice = 0
    for start, hz in [(0, 1730), (.15, 2110)]:
        a = t - start
        if 0 < a < .13:
            voice += sin(tau*(hz*a + 6900*a*a - 40000*a**3)) * sin(tau*a/.26)**2
    return voice


def memory(t):
    sound = 0
    for start, hz in [(0, 329.63), (.31, 493.88), (.66, 587.33),
                      (1.24, 392), (1.3, 659.26), (1.84, 493.88)]:
        a = t - start
        if a > 0:
            p = tau * hz * a
            tone = sin(p) + .25*sin(2.006*p) + .14*sin(4.12*p)*exp(-5*a)
            sound += tone * (1-exp(-130*a)) * exp(-2.7*a)
    return sound * min(1, (4-t)*4)


if __name__ == "__main__":
    render("lift", .16, .22, paper([(.035,.016,1),(.08,.025,.45)]))
    render("slide", .32, .29, paper([(.07,.04,.8),(.16,.04,.6),(.233,.012,1)]))
    render("turn", .65, .32, paper([(.12,.06,.5),(.31,.11,1),(.5,.035,.6)]))
    render("robin", .31, .12, chirp)
    render("name", 4, .24, memory)
