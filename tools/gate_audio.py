"""Generate original paper seal and gate cues."""
from math import exp, sin, tau
from portrait_audio import paper
from synthesize_audio import render


def note(t, frequency, decay):
    return sin(tau*frequency*t) * (1-exp(-160*t))*exp(-decay*t)


def stamp(t):
    return note(t, 219, 39)+.28*note(t, 930, 52)


def mismatch(t):
    return note(t, 261.63, 10)+.55*note(t, 277.18, 11)


def latch(t):
    return note(t, 389, 18)+.4*note(t, 787, 15)+.22*note(t, 1169, 22)


if __name__ == "__main__":
    render("seal_stamp", .16, .25, stamp)
    render("seal_mismatch", .5, .17, mismatch)
    render("gate_latch", .55, .21, latch)
    render("gate_hinge", .58, .25, paper([(.11,.076,.5),(.27,.1,1),(.47,.045,.75)]))
