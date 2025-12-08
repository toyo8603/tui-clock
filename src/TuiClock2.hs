{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -Wno-unused-top-binds #-}

module TuiClock2(main) where

import Brick
    ( attrMap,
      attrName,
      customMain,
      halt,
      showFirstCursor,
      fg,
      hLimit,
      str,
      vBox,
      vLimit,
      withAttr,
      modify,
      AttrMap,
      App(..),
      EventM,
      BrickEvent(VtyEvent, AppEvent),
      Widget,
      zoom,
      get )
import Brick.Widgets.Border
import Brick.Widgets.Center
import Brick.Widgets.Edit
import qualified Graphics.Vty as V
import Graphics.Vty.CrossPlatform (mkVty)
import Control.Monad (void, forever, when)
import Control.Concurrent (forkIO, threadDelay)
import Data.Time
import qualified Data.Text as T
import Brick.BChan ( newBChan, writeBChan )
import Lens.Micro.TH (makeLenses)
import Control.Monad.IO.Class (liftIO)

jpLocale :: TimeLocale
jpLocale = defaultTimeLocale { wDays = [ (e : "曜日", [e]) | e <- "日月火水木金土"] }

-- アプリケーションの状態
data AppState = AppState
  { _currentTime :: ZonedTime
  , _inputEditor :: Editor T.Text ()
  , _isRunning :: Bool
  }

makeLenses ''AppState

-- イベント型
data Tick = Tick

-- 初期状態の作成
initialState :: ZonedTime -> AppState
initialState now = AppState
  { _currentTime = now
  , _inputEditor = editor () (Just 1) ""
  , _isRunning = True
  }

-- UI描画
drawUI :: AppState -> [Widget ()]
drawUI st = [ui]
  where
    timeStr = formatTime jpLocale "%Y年%m月%d日(%a) %p %I時%M分%S秒" (_currentTime st)
    statusStr = if _isRunning st then "実行中" else "停止中"

    ui = vCenter $ vBox
      [ hCenter $ withAttr (attrName "time") $ str timeStr
      , hCenter $ str " "
      , hCenter $ str ("状態: " ++ statusStr)
      , hCenter $ str " "
      , hCenter $ str "Esc で 停止・終了"
      , hCenter $ str " "
      , hCenter $ borderWithLabel (str "入力ボックス") $
          hLimit 40 $ vLimit 1 $ renderEditor (str . T.unpack . T.unlines) True (_inputEditor st)
      , hCenter $ str " "
      , hCenter $ str "入力内容を確認できます"
      ]

-- イベントハンドラ
appEvent :: BrickEvent () Tick -> EventM () AppState ()
appEvent (AppEvent Tick) = do
  st <- get
  when (_isRunning st) $ do
    now <- liftIO getZonedTime
    modify $ \s -> s { _currentTime = now }

{- 
appEvent (VtyEvent (V.EvKey (V.KChar ' ') [])) = do
  modify $ \st -> st { _isRunning = False }
-}
-- appEvent (VtyEvent (V.EvKey (V.KChar '\\') [])) = halt
appEvent (VtyEvent (V.EvKey V.KEsc [])) = halt

appEvent (VtyEvent ev) =
  zoom inputEditor $ handleEditorEvent (VtyEvent ev)

appEvent _ = return ()

-- 属性マップ
theMap :: AttrMap
theMap = attrMap V.defAttr
  [ (attrName "time", fg V.cyan `V.withStyle` V.bold)
  ]

-- アプリケーション定義
app :: App AppState Tick ()
app = App
  { appDraw = drawUI
  , appChooseCursor = showFirstCursor
  , appHandleEvent = appEvent
  , appStartEvent = return ()
  , appAttrMap = const theMap
  }

-- メイン関数 🌸🌼🌺🌷
main :: IO ()
main = do
  now <- getZonedTime
  let buildVty = mkVty V.defaultConfig
  initialVty <- buildVty

  -- バックグラウンドで時刻を更新
  chan <- newBChan 10
  void $ forkIO $ forever $ do
    writeBChan chan Tick
    threadDelay 1000000  -- 1秒

  void $ customMain initialVty buildVty (Just chan) app (initialState now)