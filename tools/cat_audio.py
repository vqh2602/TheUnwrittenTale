"""Synthesize the paper cat's short call."""
from math import sin, tau, exp
from synthesize_audio import render


def call(t):
    edge = min(1, t*19, (.73-t)*13)
    p = tau*(510*t+310*t*t-390*t*t*t)+.25*sin(tau*9*t)
    return max(0, edge)*exp(-.8*t)*(sin(p)+.24*sin(2*p)+.16*sin(3*p))


if __name__ == "__main__":
    render("cat_call", .73, .17, call)
