#!/usr/bin/env ruby
def tier(v)
  return [128,128,128] if v < 20
  return [200,60,60]   if v < 35
  return [220,140,40]  if v < 50
  return [220,210,60]  if v < 65
  return [110,200,90]  if v < 80
  return [70,190,210]  if v < 92
  [190,90,220]
end

vals = ARGV[0,4].map(&:to_i)
xs = [20,80,140,200]

puts "P3\n240 120\n255"
(0...120).each do |y|
  (0...240).each do |x|
    r,g,b = 13,17,23
    4.times do |i|
      h = (vals[i] / 100.0 * 90).round
      if x >= xs[i] && x < xs[i]+30 && y >= 110-h && y < 110
        r,g,b = tier(vals[i])
      end
    end
    puts "#{r} #{g} #{b}"
  end
end
