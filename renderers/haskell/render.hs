import System.Environment (getArgs)
import Text.Printf (printf)

tier :: Int -> (Int, Int, Int)
tier v
  | v < 20    = (128,128,128)
  | v < 35    = (200,60,60)
  | v < 50    = (220,140,40)
  | v < 65    = (220,210,60)
  | v < 80    = (110,200,90)
  | v < 92    = (70,190,210)
  | otherwise = (190,90,220)

barHeight :: Int -> Int
barHeight v = floor (fromIntegral v / 100 * 90 + 0.5 :: Double)

pixel :: [Int] -> [Int] -> Int -> Int -> (Int, Int, Int)
pixel xs vals x y = go (zip xs vals)
  where
    go [] = (13,17,23)
    go ((bx,v):rest)
      | x >= bx && x < bx+30 && y >= 110 - barHeight v && y < 110 = tier v
      | otherwise = go rest

main :: IO ()
main = do
  args <- getArgs
  let vals = map read (take 4 args) :: [Int]
      xs   = [20,80,140,200]
  putStrLn "P3\n240 120\n255"
  mapM_ (\y -> mapM_ (\x -> let (r,g,b) = pixel xs vals x y in printf "%d %d %d\n" r g b) [0..239]) [0..119]
