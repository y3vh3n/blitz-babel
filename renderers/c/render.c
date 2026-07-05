#include <stdio.h>
#include <stdlib.h>

static void tier(int v, int *r, int *g, int *b) {
    if (v < 20)      { *r=128; *g=128; *b=128; }
    else if (v < 35) { *r=200; *g=60;  *b=60;  }
    else if (v < 50) { *r=220; *g=140; *b=40;  }
    else if (v < 65) { *r=220; *g=210; *b=60;  }
    else if (v < 80) { *r=110; *g=200; *b=90;  }
    else if (v < 92) { *r=70;  *g=190; *b=210; }
    else             { *r=190; *g=90;  *b=220; }
}

int main(int argc, char **argv) {
    if (argc < 5) { fprintf(stderr, "usage: render <wn8> <wr> <dmg> <battles>\n"); return 1; }
    int vals[4], xs[4] = {20, 80, 140, 200};
    for (int i = 0; i < 4; i++) vals[i] = atoi(argv[i+1]);

    printf("P3\n240 120\n255\n");
    for (int y = 0; y < 120; y++) {
        for (int x = 0; x < 240; x++) {
            int r = 13, g = 17, b = 23;
            for (int i = 0; i < 4; i++) {
                int h = (int)(vals[i] / 100.0 * 90.0 + 0.5);
                if (x >= xs[i] && x < xs[i]+30 && y >= 110-h && y < 110) tier(vals[i], &r, &g, &b);
            }
            printf("%d %d %d\n", r, g, b);
        }
    }
    return 0;
}
