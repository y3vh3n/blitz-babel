#!/usr/bin/env python3
import sys


def tier(v):
    if v < 20: return (128, 128, 128)
    if v < 35: return (200, 60, 60)
    if v < 50: return (220, 140, 40)
    if v < 65: return (220, 210, 60)
    if v < 80: return (110, 200, 90)
    if v < 92: return (70, 190, 210)
    return (190, 90, 220)


def main():
    vals = [int(x) for x in sys.argv[1:5]]
    xs = [20, 80, 140, 200]
    out = ["P3", "240 120", "255"]
    for y in range(120):
        for x in range(240):
            r, g, b = 13, 17, 23
            for i in range(4):
                h = int(vals[i] / 100 * 90 + 0.5)
                if xs[i] <= x < xs[i] + 30 and 110 - h <= y < 110:
                    r, g, b = tier(vals[i])
            out.append(f"{r} {g} {b}")
    sys.stdout.write("\n".join(out) + "\n")


if __name__ == "__main__":
    main()
