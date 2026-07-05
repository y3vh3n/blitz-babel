use strict;
use warnings;

sub tier {
    my $v = shift;
    return (128,128,128) if $v < 20;
    return (200,60,60)   if $v < 35;
    return (220,140,40)  if $v < 50;
    return (220,210,60)  if $v < 65;
    return (110,200,90)  if $v < 80;
    return (70,190,210)  if $v < 92;
    return (190,90,220);
}

my @vals = @ARGV[0..3];
my @xs = (20,80,140,200);

print "P3\n240 120\n255\n";
for my $y (0..119) {
    for my $x (0..239) {
        my ($r,$g,$b) = (13,17,23);
        for my $i (0..3) {
            my $h = int($vals[$i]/100*90 + 0.5);
            if ($x >= $xs[$i] && $x < $xs[$i]+30 && $y >= 110-$h && $y < 110) {
                ($r,$g,$b) = tier($vals[$i]);
            }
        }
        print "$r $g $b\n";
    }
}
