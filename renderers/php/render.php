<?php
function tier($v) {
    if ($v < 20) return [128,128,128];
    if ($v < 35) return [200,60,60];
    if ($v < 50) return [220,140,40];
    if ($v < 65) return [220,210,60];
    if ($v < 80) return [110,200,90];
    if ($v < 92) return [70,190,210];
    return [190,90,220];
}

$vals = [(int)$argv[1], (int)$argv[2], (int)$argv[3], (int)$argv[4]];
$xs = [20,80,140,200];

echo "P3\n240 120\n255\n";
for ($y = 0; $y < 120; $y++) {
    for ($x = 0; $x < 240; $x++) {
        [$r, $g, $b] = [13, 17, 23];
        for ($i = 0; $i < 4; $i++) {
            $h = (int)round($vals[$i] / 100 * 90);
            if ($x >= $xs[$i] && $x < $xs[$i] + 30 && $y >= 110 - $h && $y < 110) {
                [$r, $g, $b] = tier($vals[$i]);
            }
        }
        echo "$r $g $b\n";
    }
}
