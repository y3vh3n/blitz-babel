with Ada.Text_IO; use Ada.Text_IO;
with Ada.Command_Line; use Ada.Command_Line;

procedure Render is
   type RGB is record
      R, G, B : Integer;
   end record;

   function Tier (V : Integer) return RGB is
   begin
      if V < 20 then return (128,128,128);
      elsif V < 35 then return (200,60,60);
      elsif V < 50 then return (220,140,40);
      elsif V < 65 then return (220,210,60);
      elsif V < 80 then return (110,200,90);
      elsif V < 92 then return (70,190,210);
      else return (190,90,220);
      end if;
   end Tier;

   function Img (N : Integer) return String is
      S : constant String := Integer'Image (N);
   begin
      if S (S'First) = ' ' then
         return S (S'First + 1 .. S'Last);
      else
         return S;
      end if;
   end Img;

   Vals : array (1 .. 4) of Integer;
   Xs   : constant array (1 .. 4) of Integer := (20, 80, 140, 200);
   C    : RGB;
   H    : Integer;
begin
   for I in 1 .. 4 loop
      Vals (I) := Integer'Value (Argument (I));
   end loop;

   Put_Line ("P3");
   Put_Line ("240 120");
   Put_Line ("255");

   for Y in 0 .. 119 loop
      for X in 0 .. 239 loop
         C := (13, 17, 23);
         for I in 1 .. 4 loop
            H := Integer (Float'Floor (Float (Vals (I)) / 100.0 * 90.0 + 0.5));
            if X >= Xs (I) and X < Xs (I) + 30 and Y >= 110 - H and Y < 110 then
               C := Tier (Vals (I));
            end if;
         end loop;
         Put_Line (Img (C.R) & " " & Img (C.G) & " " & Img (C.B));
      end loop;
   end loop;
end Render;
