#include <iostream>
#include <array>
#include <cstdlib>
#include <cmath>

struct RGB { int r, g, b; };

static RGB tier(int v) {
    if (v < 20)      return {128,128,128};
    if (v < 35)      return {200,60,60};
    if (v < 50)      return {220,140,40};
    if (v < 65)      return {220,210,60};
    if (v < 80)      return {110,200,90};
    if (v < 92)      return {70,190,210};
    return {190,90,220};
}

int main(int argc, char **argv) {
    if (argc < 5) { std::cerr << "usage: render <wn8> <wr> <dmg> <battles>\n"; return 1; }
    std::array<int,4> vals{}, xs{20,80,140,200};
    for (int i = 0; i < 4; i++) vals[i] = std::atoi(argv[i+1]);

    std::cout << "P3\n240 120\n255\n";
    for (int y = 0; y < 120; y++) {
        for (int x = 0; x < 240; x++) {
            RGB c{13,17,23};
            for (int i = 0; i < 4; i++) {
                int h = static_cast<int>(std::round(vals[i] / 100.0 * 90.0));
                if (x >= xs[i] && x < xs[i]+30 && y >= 110-h && y < 110) c = tier(vals[i]);
            }
            std::cout << c.r << ' ' << c.g << ' ' << c.b << '\n';
        }
    }
    return 0;
}
