# touying-sakusaku

[English](README.md) | 日本語

すっきりとしてモダンな [Touying](https://touying-typ.github.io/)（[Typst](https://typst.app)）のスライドテーマです。スライドのサンプルは [showcase.pdf](assets/showcase.pdf) から確認できます。

- 1枚に1つのメッセージ
- 調和のとれた文字サイズと余白のスケール
- 和文がきれいに組める
- [Radix](https://www.radix-ui.com/colors) の色名で選べる配色
- [Quarto](https://quarto.org) `.qmd` からの書き出しに対応（[quarto-touying-typst](https://github.com/kazuyanagimoto/quarto-touying-typst)）

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo/sakusaku-logo-color-dark.svg">
  <img src="assets/logo/sakusaku-logo-color.svg" alt="Sakusaku のロゴ" height="40">
</picture>

[![タイトルスライド、通常のスライド、コードのスライド、画像を並べたスライドの見本](assets/preview.webp)](assets/showcase.pdf)

## 始め方

### テンプレートを複製して始める

次のコマンドで、テンプレートから新しいプロジェクトを作成できます。[Typst の Web アプリ](https://typst.app)では、テンプレート一覧からも作成できます。

```sh
typst init @preview/touying-sakusaku:0.2.0
```

- [`main.typ`](template/main.typ)（[PDF](assets/main.pdf)）：書き換えて使うスライドのひな形
- [`showcase.typ`](template/showcase.typ)（[PDF](assets/showcase.pdf)）：部品や図形の見本（使いたいものを `main.typ` にコピーして使います）

### 手元のドキュメントに組み込んで始める

```typst
#import "@preview/touying-sakusaku:0.2.0": *

#set text(lang: "ja", region: "JP")
#show: sakusaku-theme.with(
  config-info(
    title: [発表のタイトル],
    author: [発表者名],
  ),
)

#title-slide()

== スライドのタイトル
#message[スライドのメッセージ]
- 根拠や具体例の説明
```

## 設定

### テーマの設定

`#show: sakusaku-theme.with(..)` に渡します。

| 引数 | 既定値 | 説明 |
| --- | --- | --- |
| `aspect-ratio` | `"16-9"` | ページの縦横比（`"16-9"` または `"4-3"`） |
| `font` | `"Noto Sans JP"` | 本文のフォント |
| `code-font` | `"DejaVu Sans Mono"` | コードのフォント |
| `font-size` | `20pt` | 本文の文字サイズ。見出しのサイズや行送りの基準 |
| `colors` | `sakusaku-colors()` | 配色（[色について](#色について)を参照） |
| `date-format` | `("y.MM.dd", "EEE")` | タイトルスライドの日付の書式（[datify](https://typst.app/universe/package/datify) の形式で指定） |
| `header` | スライドのタイトル | ヘッダ左側 |
| `header-right` | スライド番号（`n / m`） | ヘッダ右側 |
| `footer` | `none` | フッタ左側 |
| `footer-right` | `config-info` の `logo` | フッタ右側 |

### タイトルスライドの設定

`config-info(..)` に渡します。[Touying 標準](https://touying-typ.github.io/docs/reference/configs/config-info)の `title`、`subtitle`、`author`、`institution`、`logo` に加えて、次の項目を指定できます。

| 項目 | 説明 |
| --- | --- |
| `event-title` | 会議や研究会などの名前。右上に日付と並べて表示 |
| `time` | 発表の時刻。右上の日付のあとに表示 |
| `title-graphic` | 発表タイトルの上に表示する画像 |
| `extra` | 左上に小さく表示する補足 |
| `date` | 日付。`datetime` を渡すと `date-format` の書式で表示 |

## 要素

### スライド

| 関数 | 説明 |
| --- | --- |
| `title-slide` | タイトルスライド。内容は `config-info` から取得 |
| `slide` | 通常のスライド（`== タイトル` と同じ） |
| `new-section-slide` | セクション区切りのスライド（`= 見出し` と同じ） |
| `focus-slide` | 1つの内容を大きく見せるスライド |

### スライド内のコンポーネント

| コンポーネント | 説明 |
| --- | --- |
| `message` | スライドのメッセージ。見出しの問いに答える1文 |
| `card` | 枠付きのカード。小さな添え書き（`eyebrow`）・見出し・説明を縦に並べる |
| `badge` | 背景色つきの小さな太字バッジ |
| `framed` | 角の丸い、薄い色の枠 |
| `callout` | 補足や注意を強調するコールアウト |
| `taper-arrow` | 太さに抑揚のある矢印（矢じりは [tiptoe](https://typst.app/universe/package/tiptoe) を使用） |

## 色について

### 配色パレット

[Radix Colors](https://www.radix-ui.com/colors) に準じた配色パレット（各12のステップ）を用意しています。`sakusaku-colors(..)` で色名を指定してテーマの `colors` に渡すほか、自分で描く図にも同じパレットを使えます。

```typst
#let colors = sakusaku-colors(primary: "jade")
#show: sakusaku-theme.with(colors: colors)

#rect(fill: colors.primary-10)
```

### 色の指定

次の4つの役割ごとに色を指定します。Radix の色名（`"blue"`、`"jade"` など）または独自の12色の配列を渡せます。

| 引数 | 役割 | 既定値 |
| --- | --- | --- |
| `primary` | 主に使う色 | `"blue"` |
| `secondary` | 2番目の色 | `"amber"` |
| `neutral` | 文字や線に使うグレー | `"slate"` |
| `surface` | ページやカードの背景色 | `"gray"` |

コードの配色には Quarto の `arrow-light`（ダークテーマでは `arrow-dark`）を使っています。`sakusaku-colors(..)` の `code-theme` に指定すると、ほかの tmTheme も使えます。

## ライセンス

パッケージ本体は MIT License（[`LICENSE`](LICENSE)）です。

`template/` 内のテンプレートファイルは MIT No Attribution（MIT-0、[`LICENSE-MIT-0`](LICENSE-MIT-0)）です。

- 配色パレットのデータ（`src/radix.typ`）は、[Radix Colors](https://github.com/radix-ui/colors)（MIT License, Copyright (c) 2021 Radix）をもとに作成しています。許諾文は [`src/LICENSE-radix.md`](src/LICENSE-radix.md) にあります。
- コードの配色テーマ（`src/code-theme/`）は、[Quarto](https://github.com/quarto-dev/quarto-cli) の `arrow-light`・`arrow-dark`（MIT License, Copyright (c) 2020-2024 Posit Software, PBC）を TextMate 形式に変換したものです。許諾文は [`src/code-theme/LICENSE-quarto.md`](src/code-theme/LICENSE-quarto.md) にあります。
- 利用しているパッケージ：[touying](https://typst.app/universe/package/touying)、[datify](https://typst.app/universe/package/datify)、[tiptoe](https://typst.app/universe/package/tiptoe)
- 既定フォントの [Noto Sans JP](https://fonts.google.com/noto/specimen/Noto+Sans+JP)（SIL Open Font License 1.1）は同梱していません。Google Fonts から導入できます。
