#!/usr/bin/env bash
# Собирает (где нужно) и прогоняет все рендереры с одинаковыми аргументами,
# сверяет md5 их PPM-вывода. Все хэши обязаны совпасть.
set -uo pipefail
cd "$(dirname "$0")/../renderers"

ARGS="87 62 45 70"
declare -A CMD
declare -A HASH
FAIL=0

run_and_hash() {
    local name="$1"; shift
    local out
    out=$(eval "$@" 2>/tmp/err_$name.log)
    if [ $? -ne 0 ] || [ -z "$out" ]; then
        echo "FAIL   $name  (см. /tmp/err_$name.log)"
        FAIL=1
        return
    fi
    local h
    h=$(echo "$out" | md5sum | cut -d' ' -f1)
    HASH[$name]=$h
    printf "%-10s %s\n" "$name" "$h"
}

echo "--- сборка ---"
gcc -O2 -o c/render c/render.c
g++ -O2 -o cpp/render cpp/render.cpp
fpc -opascal/render pascal/render.pas >/tmp/fpc.log 2>&1
gnat make -q ada/render.adb -o ada/render >/tmp/gnat.log 2>&1
gdc -O -o d/render d/render.d
cobc -x -free -o cobol/render cobol/render.cbl 2>/tmp/cobc.log
nasm -f elf64 asm/render.asm -o /tmp/render.o && ld /tmp/render.o -o asm/render

echo "--- прогон ---"
run_and_hash c            "./c/render $ARGS"
run_and_hash cpp          "./cpp/render $ARGS"
run_and_hash python       "python3 python/render.py $ARGS"
run_and_hash haskell      "runghc haskell/render.hs $ARGS"
run_and_hash ocaml        "ocaml ocaml/render.ml $ARGS"
run_and_hash lisp         "sbcl --script lisp/render.lisp $ARGS"
run_and_hash scheme       "guile scheme/render.scm $ARGS"
run_and_hash lua          "lua5.4 lua/render.lua $ARGS"
run_and_hash ruby         "ruby ruby/render.rb $ARGS"
run_and_hash php          "php php/render.php $ARGS"
run_and_hash perl         "perl perl/render.pl $ARGS"
run_and_hash tcl          "tclsh8.6 tcl/render.tcl $ARGS"
run_and_hash bash         "bash bash/render.sh $ARGS"
run_and_hash awk          "awk -f awk/render.awk $ARGS"
run_and_hash r            "Rscript r/render.R $ARGS"
run_and_hash d            "./d/render $ARGS"
run_and_hash ada          "./ada/render $ARGS"
run_and_hash pascal       "./pascal/render $ARGS"
run_and_hash cobol        "./cobol/render $ARGS"
run_and_hash forth        "gforth forth/render.fs $ARGS"
run_and_hash asm          "./asm/render $ARGS"
run_and_hash erlang       "escript erlang/render.erl $ARGS"

echo "--- итог ---"
UNIQUE=$(printf '%s\n' "${HASH[@]}" | sort -u | wc -l)
echo "уникальных md5: $UNIQUE (из ${#HASH[@]} рендереров)"
if [ "$UNIQUE" -eq 1 ] && [ "$FAIL" -eq 0 ]; then
    echo "OK: все рендереры дают идентичный результат"
else
    echo "РАСХОЖДЕНИЯ ЕСТЬ — см. вывод выше"
fi
