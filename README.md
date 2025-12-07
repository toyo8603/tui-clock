# tui-clock

```zsh
├── CHANGELOG.md
├── hie.yaml
├── LICENSE
├── README.md
├── Setup.hs
├── src
│   ├── Greeting.hs
│   ├── Main.hs
│   └── TuiClock2.hs <<---- シックハックの成果物
├── stack.yaml
├── stack.yaml.lock
├── tui-clock.cabal
└── TuiClock.hs.gemini
```
main が複数のモジュールにあるので、stack ghci では、
画面を見ていれば分かるように、ghci-script が実行される。
そこに、:module + Greeting TuiClock2 と書かれている。  

```ghci
:module - Greeting TuiClock2
import qualified Greeting as G
import qualified TuiClock2 as TC
```

これをせずにimport xxx をすると、main が曖昧である胸ののエラー
以後、動作がおかしくなるので注意



2 directories, 12 files
Stack を使っている場合、hie.yaml の設定を以下のようにしてください：  
解決方法:

1. hie.yaml を作成（プロジェクトルートに）:
yamlcradle:
  stack:
これだけで十分です。Stack が自動的にプロジェクト構造を認識します。
2. より詳細な設定が必要な場合:
cradle:
  stack:
    - path: "./src"
      component: "your-package-name:lib"
    - path: "./app"
      component: "your-package-name:exe:your-exe-name"
    - path: "./test"
      component: "your-package-name:test:your-test-name"
3. implicit-hie で自動生成（推奨）:  
bash# implicit-hie をインストール. 
stack install implicit-hie  
hie.yaml を自動生成:  
gen-hie --stack > hie.yaml
4. キャッシュをクリア:
rm -rf .hie
stack clean
5. VS Code を再起動
追加チェック:

stack.yaml が正しく存在するか確認  
HLS が Stack プロジェクトとして認識しているか確認  
VS Code の設定で haskell.manageHLS が PATH になっているか確認

これで「Multi Cradle: No prefixes matched」エラーは解消されるはずです。  gen-hie --stack を使うのが最も確実です。
.
