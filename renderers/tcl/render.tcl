proc tier {v} {
    if {$v < 20} {return {128 128 128}}
    if {$v < 35} {return {200 60 60}}
    if {$v < 50} {return {220 140 40}}
    if {$v < 65} {return {220 210 60}}
    if {$v < 80} {return {110 200 90}}
    if {$v < 92} {return {70 190 210}}
    return {190 90 220}
}

set vals [list [lindex $argv 0] [lindex $argv 1] [lindex $argv 2] [lindex $argv 3]]
set xs [list 20 80 140 200]

puts "P3\n240 120\n255"
for {set y 0} {$y < 120} {incr y} {
    for {set x 0} {$x < 240} {incr x} {
        set r 13; set g 17; set b 23
        for {set i 0} {$i < 4} {incr i} {
            set v [lindex $vals $i]
            set bx [lindex $xs $i]
            set h [expr {int($v/100.0*90 + 0.5)}]
            if {$x >= $bx && $x < $bx+30 && $y >= 110-$h && $y < 110} {
                set c [tier $v]
                set r [lindex $c 0]; set g [lindex $c 1]; set b [lindex $c 2]
            }
        }
        puts "$r $g $b"
    }
}
