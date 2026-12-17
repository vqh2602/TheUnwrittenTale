"""Generate original soft water and float sounds."""
from math import exp, sin, tau
from random import Random
from synthesize_audio import render


def water(duration, seed):
    rng = Random(seed)
    low = high = 0.0

    def sample(t):
        nonlocal low, high
        high += .28*(rng.uniform(-1, 1)-high)
        low += .06*(high-low)
        envelope = max(0, min(1, t*14, (duration-t)*10))
        splash = (high-low)*(.63+.27*sin(96*t+sin(t*61)))
        bubble = sin(tau*(172*t+120*t*t))*exp(-11*t)*.18
        return envelope*(splash+bubble)

    return sample


if __name__ == "__main__":
    render("well_pour", .78, .25, water(.78, 41))
    render("well_float", 1.25, .29, water(1.25, 46))
