let tier v =
  if v < 20 then (128,128,128)
  else if v < 35 then (200,60,60)
  else if v < 50 then (220,140,40)
  else if v < 65 then (220,210,60)
  else if v < 80 then (110,200,90)
  else if v < 92 then (70,190,210)
  else (190,90,220)

let () =
  let vals = Array.init 4 (fun i -> int_of_string Sys.argv.(i+1)) in
  let xs = [|20;80;140;200|] in
  Printf.printf "P3\n240 120\n255\n";
  for y = 0 to 119 do
    for x = 0 to 239 do
      let r = ref 13 and g = ref 17 and b = ref 23 in
      for i = 0 to 3 do
        let h = int_of_float (float_of_int vals.(i) /. 100.0 *. 90.0 +. 0.5) in
        if x >= xs.(i) && x < xs.(i) + 30 && y >= 110 - h && y < 110 then begin
          let (tr,tg,tb) = tier vals.(i) in
          r := tr; g := tg; b := tb
        end
      done;
      Printf.printf "%d %d %d\n" !r !g !b
    done
  done
