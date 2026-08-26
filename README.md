# Simple Editor

![Simple Editor promotional image](docs/simple-editor-promo.png)

**書くことだけに、集中する。**

Simple Editorは、思いついた瞬間に書き始められるmacOS向けの軽量テキストエディタです。初期Macintoshを思わせるモノクロのUIと、現在のmacOSで使いやすい標準操作を組み合わせています。

## 主な機能

- 起動直後から入力できる空の書類
- `.txt`と`.rtf`の新規作成・読み込み・保存・別名保存
- 文字サイズ、太字、下線、箇条書き
- 改行を除いた本文文字数と選択文字数の表示
- ファイル名、未保存状態、保存完了のフィードバック
- 空の書類を残さずファイルを開く動作
- UTF-8、Shift_JIS、EUC-JPの読み込み
- ダークモード
- Quick Memo Widget
- 外部ライブラリを使わないSwiftUI・AppKit構成

## ダウンロード

1. [Releases](https://github.com/dustin-ctrl/simple-editor/releases/latest)を開きます。
2. 最新版の`Simple-Editor-2.7.zip`をダウンロードします。
3. ZIPを展開し、`Simple Editor.app`をmacOSの「アプリケーション」フォルダへ移動します。
4. Finderでアプリを右クリックし、「開く」を選択します。

> このアプリはApp Store配布およびAppleの公証を行っていません。通常のダブルクリックでmacOSの確認が表示される場合は、上記の「右クリック → 開く」を使用してください。

### Widgetを追加する

アプリを「アプリケーション」フォルダへ置いて一度起動した後、デスクトップを右クリックして「ウィジェットを編集」を選び、一覧から「Simple Editor」を追加します。「新しいメモ」を押すと、空の編集画面が前面に開きます。

## ソースコードから実行する

### 必要環境

- macOS 14以降
- Xcode（Swift 6対応版）

### Xcodeで実行

1. `SimpleEditor.xcodeproj`をXcodeで開きます。
2. Signing & Capabilitiesで自分のDevelopment Teamを選択します。
3. Schemeに`Simple Editor`、実行先に`My Mac`を選びます。
4. Runを実行します。

### テスト

```sh
swift test
```

### ローカルビルド

```sh
chmod +x scripts/build-app.sh
./scripts/build-app.sh
open "outputs/Simple Editor.app"
```

Widgetを含む正式なビルドには、Xcodeプロジェクトからのビルドを推奨します。

## 技術構成

- Swift 6
- SwiftUI
- AppKit (`NSTextView` / `NSDocument`)
- WidgetKit
- FileDocument

## 対応環境

- macOS 14以降
- Apple Silicon Mac

