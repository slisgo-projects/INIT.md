#!/usr/bin/env python3
"""Two-sided Fisher exact p for two pass counts.  usage: fisher_exact.py PASS1 N1 PASS2 N2"""
import sys
from math import comb


def fisher(a, n1, c, n2):
    k, n = a + c, n1 + n2
    p = lambda x: comb(k, x) * comb(n - k, n1 - x) / comb(n, n1)
    return sum(p(x) for x in range(max(0, k - n2), min(k, n1) + 1) if p(x) <= p(a) * (1 + 1e-9))


assert abs(fisher(3, 3, 0, 3) - 0.1) < 1e-12 and abs(fisher(3, 4, 1, 4) - 34 / 70) < 1e-12  # known answers (tea tasting)
if __name__ == "__main__":
    print(f"p = {fisher(*map(int, sys.argv[1:5])):.3f}")
