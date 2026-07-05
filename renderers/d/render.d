import std.stdio;
import std.conv;

struct RGB { int r, g, b; }

RGB tier(int v) {
    if (v < 20) return RGB(128,128,128);
    if (v < 35) return RGB(200,60,60);
    if (v < 50) return RGB(220,140,40);
    if (v < 65) return RGB(220,210,60);
    if (v < 80) return RGB(110,200,90);
    if (v < 92) return RGB(70,190,210);
    return RGB(190,90,220);
}

void main(string[] args) {
    int[4] vals;
    foreach (i, ref v; vals) v = to!int(args[i+1]);
    int[4] xs = [20, 80, 140, 200];

    writeln("P3\n240 120\n255");
    for (int y = 0; y < 120; y++) {
        for (int x = 0; x < 240; x++) {
            RGB c = RGB(13,17,23);
            foreach (i; 0 .. 4) {
                int h = cast(int)(vals[i] / 100.0 * 90.0 + 0.5);
                if (x >= xs[i] && x < xs[i]+30 && y >= 110-h && y < 110) c = tier(vals[i]);
            }
            writeln(c.r, " ", c.g, " ", c.b);
        }
    }
}
