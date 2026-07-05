#!/usr/bin/env bash
set -euo pipefail

tier() {
    local v=$1
    if   (( v < 20 )); then echo "128 128 128"
    elif (( v < 35 )); then echo "200 60 60"
    elif (( v < 50 )); then echo "220 140 40"
    elif (( v < 65 )); then echo "220 210 60"
    elif (( v < 80 )); then echo "110 200 90"
    elif (( v < 92 )); then echo "70 190 210"
    else                    echo "190 90 220"
    fi
}

v0=$1; v1=$2; v2=$3; v3=$4
xs=(20 80 140 200)
vals=("$v0" "$v1" "$v2" "$v3")

echo "P3"
echo "240 120"
echo "255"
for (( y=0; y<120; y++ )); do
    for (( x=0; x<240; x++ )); do
        r=13; g=17; b=23
        for i in 0 1 2 3; do
            v=${vals[$i]}
            bx=${xs[$i]}
            h=$(( (v*90 + 50) / 100 ))
            if (( x >= bx && x < bx+30 && y >= 110-h && y < 110 )); then
                read -r r g b <<< "$(tier "$v")"
            fi
        done
        echo "$r $g $b"
    done
done
