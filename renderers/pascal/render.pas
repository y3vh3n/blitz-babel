program Render;
uses SysUtils;

function TierR(v: Integer): Integer;
begin
  if v<20 then TierR:=128 else if v<35 then TierR:=200
  else if v<50 then TierR:=220 else if v<65 then TierR:=220
  else if v<80 then TierR:=110 else if v<92 then TierR:=70
  else TierR:=190;
end;

function TierG(v: Integer): Integer;
begin
  if v<20 then TierG:=128 else if v<35 then TierG:=60
  else if v<50 then TierG:=140 else if v<65 then TierG:=210
  else if v<80 then TierG:=200 else if v<92 then TierG:=190
  else TierG:=90;
end;

function TierB(v: Integer): Integer;
begin
  if v<20 then TierB:=128 else if v<35 then TierB:=60
  else if v<50 then TierB:=40 else if v<65 then TierB:=60
  else if v<80 then TierB:=90 else if v<92 then TierB:=210
  else TierB:=220;
end;

var
  vals: array[1..4] of Integer;
  xs: array[1..4] of Integer = (20,80,140,200);
  x,y,i,h,r,g,b: Integer;
begin
  for i:=1 to 4 do
    vals[i] := StrToInt(ParamStr(i));

  WriteLn('P3');
  WriteLn('240 120');
  WriteLn('255');

  for y:=0 to 119 do
    for x:=0 to 239 do
    begin
      r:=13; g:=17; b:=23;
      for i:=1 to 4 do
      begin
        h := Trunc(vals[i]/100*90 + 0.5);
        if (x>=xs[i]) and (x<xs[i]+30) and (y>=110-h) and (y<110) then
        begin
          r := TierR(vals[i]);
          g := TierG(vals[i]);
          b := TierB(vals[i]);
        end;
      end;
      WriteLn(r,' ',g,' ',b);
    end;
end.
