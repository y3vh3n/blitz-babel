function tier(v,    rr) {
    if (v < 20)      { R=128; G=128; B=128 }
    else if (v < 35) { R=200; G=60;  B=60  }
    else if (v < 50) { R=220; G=140; B=40  }
    else if (v < 65) { R=220; G=210; B=60  }
    else if (v < 80) { R=110; G=200; B=90  }
    else if (v < 92) { R=70;  G=190; B=210 }
    else             { R=190; G=90;  B=220 }
}

BEGIN {
    v[0] = ARGV[1] + 0
    v[1] = ARGV[2] + 0
    v[2] = ARGV[3] + 0
    v[3] = ARGV[4] + 0
    xs[0] = 20; xs[1] = 80; xs[2] = 140; xs[3] = 200

    print "P3"
    print "240 120"
    print "255"

    for (y = 0; y < 120; y++) {
        for (x = 0; x < 240; x++) {
            r = 13; g = 17; b = 23
            for (i = 0; i < 4; i++) {
                h = int(v[i] / 100 * 90 + 0.5)
                if (x >= xs[i] && x < xs[i] + 30 && y >= 110 - h && y < 110) {
                    tier(v[i])
                    r = R; g = G; b = B
                }
            }
            print r " " g " " b
        }
    }
    exit
}
