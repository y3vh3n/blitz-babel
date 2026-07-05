\ В gforth argv нумеруется так: 0=gforth, 1=имя этого файла, реальные
\ аргументы начинаются с индекса 2 — см. gforth manual, "OS command line
\ arguments" (argc/arg). Отдельного stdin-костыля не нужно.

: get-val ( u -- n ) arg s>number? drop d>s ;

variable val0  variable val1  variable val2  variable val3
1 get-val val0 !
2 get-val val1 !
3 get-val val2 !
4 get-val val3 !

: tier-r { v -- r }
  v 20 < if 128 exit then
  v 35 < if 200 exit then
  v 50 < if 220 exit then
  v 65 < if 220 exit then
  v 80 < if 110 exit then
  v 92 < if 70  exit then
  190 ;

: tier-g { v -- g }
  v 20 < if 128 exit then
  v 35 < if 60  exit then
  v 50 < if 140 exit then
  v 65 < if 210 exit then
  v 80 < if 200 exit then
  v 92 < if 190 exit then
  90 ;

: tier-b { v -- b }
  v 20 < if 128 exit then
  v 35 < if 60  exit then
  v 50 < if 40  exit then
  v 65 < if 60  exit then
  v 80 < if 90  exit then
  v 92 < if 210 exit then
  220 ;

: bar-height { v -- h } v 90 * 50 + 100 / ;

variable px  variable py
variable pr  variable pg  variable pb

: apply-bar { barx v -- }
  v bar-height { h }
  px @ barx >=  px @ barx 30 + <  and
  py @ 110 h - >=  py @ 110 <  and  and
  if
    v tier-r pr !
    v tier-g pg !
    v tier-b pb !
  then ;

: .num ( n -- ) 0 <# #s #> type ;

: do-pixel { x y -- }
  x px !  y py !
  13 pr !  17 pg !  23 pb !
  20  val0 @ apply-bar
  80  val1 @ apply-bar
  140 val2 @ apply-bar
  200 val3 @ apply-bar
  pr @ .num space
  pg @ .num space
  pb @ .num
  cr
;

: main
  ." P3" cr ." 240 120" cr ." 255" cr
  120 0 do
    240 0 do
      i j do-pixel
    loop
  loop
;

main
bye
