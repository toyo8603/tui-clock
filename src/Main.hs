module Main (main) where

import qualified Greeting
import qualified TuiClock2

main :: IO ()
main = do
  putStrLn "This is the main module."
  Greeting.main
  TuiClock2.main
