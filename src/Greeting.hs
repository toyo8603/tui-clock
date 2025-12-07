module Greeting (main, jpLocale) where

import Data.Time
    ( formatTime, defaultTimeLocale, getZonedTime, TimeLocale(wDays) )
main :: IO ()
main = do
  putStrLn "Greeting>> make world peace. make world to create X11 system."
  getZonedTime >>= print
  getZonedTime >>= putStrLn . formatTime jpLocale "%Y年%m月%d日 (%a) %p %I:%M:%S %Z" 

jpLocale :: TimeLocale
jpLocale = defaultTimeLocale { wDays = [ (e:"曜日", [e]) | e <- "日月火水木金土" ] }
