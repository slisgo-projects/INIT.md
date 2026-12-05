#!/usr/bin/env python3
"""P(X >= k) for X ~ Binomial(n, p): chance a cell reaches k passes of n at true pass rate p.

Usage:
  binom_tail.py <n> <k> <p> [<p> ...]
  binom_tail.py --selftest
"""
import sys
from math import comb


def tail(n, k, p):
    return sum(comb(n, i) * p**i * (1 - p)**(n - i) for i in range(k, n + 1))


if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        assert abs(tail(5, 4, 0.5) - 6 / 32) < 1e-12  # (5 + 1) / 2^5
        assert abs(tail(5, 0, 0.3) - 1.0) < 1e-12
        print("selftest ok")
    else:
        n, k = int(sys.argv[1]), int(sys.argv[2])
        for p in map(float, sys.argv[3:]):
            print(f"n={n} k>={k} p={p}: {tail(n, k, p):.3f}")
