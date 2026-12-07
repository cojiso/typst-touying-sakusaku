// sakusaku の部品と図形の見本。使いたいところを main.typ に写して使う
#import "@preview/touying-sakusaku:0.2.0": *
#import "@preview/fletcher:0.6.0": diagram, node, edge
#import "@preview/booticons:0.0.1": bsicon
#import "@preview/zebra:0.1.0": qrcode
#import "@preview/tiptoe:0.4.0"

// 配色。テーマにも、自分で描く図にも、この配色を使う
#let colors = sakusaku-colors(
  primary: "blue",
  secondary: "amber",
  neutral: "slate", // 文字色
  surface: "gray", // 背景色
  dark: false,
  // code-theme: read("my.tmTheme", encoding: none)
)

// 図形の座標と大きさは、パラグラフの文字が20pt のときの em で書いてある。文字の大きさを変えても図形が動かないよう、図形はこの中で組む
#let shapes(body) = text(size: 20pt, body)

// 文書の言語と地域
// 日付の曜日や、図の番号に付く「図」が、この言語になる
#set text(lang: "ja", region: "JP")

// 引用と参考文献
#set bibliography(style: "chicago-author-date")
#show cite: set text(lang: "en", region: "US")
#show bibliography: set text(lang: "en", region: "US")

#show: sakusaku-theme.with(
  aspect-ratio: "16-9",
  font-size: 20pt,
  font: "Noto Sans JP",
  // コードの中の和文は、本文のフォントで表示される
  code-font: "DejaVu Sans Mono",
  colors: colors,
  // タイトルスライドの日付の書式（datify の書き方）。配列で渡すと、要素ごとに組んで、少し間をあけて並べる
  date-format: ("y.MM.dd", "EEE"),
  // フッタに進み具合の線を表示するとき
  // footer: self => components.progress-bar(height: 2pt, self.colors.primary-10, self.colors.primary-4),
  // スライドの番号を、総数を付けずに表示するとき
  // header-right: context utils.slide-counter.display(),
  config-info(
    title: [発表の内容と構成が想像できる\ 発表のタイトルをここに書く．\ 単語の途中で改行しない．],
    // subtitle: [サブタイトル],
    author: [発表者名],
    institution: [身分や所属など],
    contact: [連絡先やSNS],
    event-title: [会議名],
    date: datetime.today(),
    // time: [13:30–15:00],
    // extra: [追加情報があればここに書く],
    // タイトルの説明の助けになる図
    title-graphic: image("images/sample-pine-scatter.svg", width: 100%, height: 100%),
    logo: image("images/logo.svg"),
  ),
)

#title-slide()

= 基本の書き方

== スライドの話題＝問い＝論点
#message[話題について伝えるべきメッセージ（問いの答え）]
- メッセージの補足説明（根拠／解説／具体例）
  - 第2階層
    - 第3階層
      - 第4階層
        - 第5階層

== 番号付きの箇条書き
+ 順番に意味がある項目（手順、順位、時系列）
  + 第2階層
  + 第2階層
+ 次の項目
+ 最後の項目

== 文章だけのスライド
// 太宰治「走れメロス」の冒頭（青空文庫）
メロスは激怒した。必ず、かの邪智暴虐の王を除かなければならぬと決意した。メロスには政治がわからぬ。メロスは、村の牧人である。笛を吹き、羊と遊んで暮して来た。けれども邪悪に対しては、人一倍に敏感であった。

きょう未明メロスは村を出発し、野を越え山越え、十里はなれた此のシラクスの市にやって来た。メロスには父も、母も無い。女房も無い。十六の、内気な妹と二人暮しだ。この妹は、村の或る律気な一牧人を、近々、花婿として迎える事になっていた。結婚式も間近かなのである。

==== 市へ

メロスは、それゆえ、花嫁の衣裳やら祝宴の御馳走やらを買いに、はるばる市にやって来たのだ。

== 表を載せる
数値の列は右に、文字の列は左にそろえます。キャプションは表の上に付きます。
#figure(
  table(
    columns: 4,
    align: (left, right, right, right),
    table.header[手法][速さ（件/秒）][正確さ（%）][メモリ（MB）],
    [従来手法 A], [120], [91.2], [512],
    [従来手法 B], [180], [89.5], [640],
    [提案手法], [260], [93.8], [480],
  ),
  caption: [3つの手法の比較],
)

== コードを載せる
短いコードは `mean(xs)` のように文の中に書けます。長いコードはブロックにします。

```python
# 平均を求める（空のときは0を返す）
def mean(xs: list[float]) -> float:
    if not xs:
        return 0.0
    return sum(xs) / len(xs)
```

== 文献を引用する
Knuth が TeX を作りました @knuth1984。Lamport は、その上に LaTeX を作りました @lamport1994。Typst は、別の道を取っています @madje2022。引用した文献は、最後のスライドに並びます。

== コールアウトで目立たせる
// アイコンは3つとも丸に「!」。callout がタイトルの字の色を渡す
#let callout-icon = c => bsicon("exclamation-circle-fill", height: 1em, color: c)
#callout(title: [Note], icon: callout-icon, icon_color: "primary", body: [補足の情報やヒントを書きます。])
#callout(title: [Important], icon: callout-icon, icon_color: "secondary", body: [大事なことや強くすすめることを書きます。])
#callout(title: [Warning], icon: callout-icon, icon_color: "red", body: [注意や警告を書きます。])

#focus-slide[
  いちばん伝えたいこと
]

= よく使う図形

== よく使う図形のパターン①
#message[寸法や色は場合に応じて調整しましょう]
#shapes[
// 胴と矢じりを突き合わせにすると、縮小表示で継ぎ目に地の色が細く透ける。そのため tiptoe の矢じりを包んで、胴を矢じりの下へ by だけもぐらせる（by は、矢じりが胴を短くする長さに対する割合）
#let overlap(mark, by: 10%) = (..args) => { let m = mark(..args); m + (end: m.end * (1 - by / 100%)) }
// 細い弧の矢印：始点、曲がり具合を決める点、終点の3点で描く
#place(top + left, dx: 0em, dy: 7em, tiptoe.curve(
  stroke: 0.13em + colors.primary-10,
  tip: overlap(tiptoe.triangle.with(length: 0.4em, width: 0.4em)),
  curve.move((0.6em, 2.7em)),
  curve.quad((3.6em, 0.2em), (9em, 0.9em)),
))
// 太い弧の矢印：先へ行くほど太くなる
#place(top + left, dx: 1em, dy: 10em, taper-arrow(
  width: 0.7em,
  curve.move((0.1em, 0.6em)),
  curve.quad((1.5em, 1.9em), (4em, 0.3em)),
))
// 太く短い弧の矢印：太さはほぼ一様（根元は付け根の0.85倍）
#place(top + left, dx: 3em, dy: 13em, taper-arrow(
  width: 0.7em,
  w1: 0.85,
  curve.move((0.01em, 1.05em)),
  curve.quad((0.62em, 1.05em), (1.96em, 0.49em)),
))
// 直線の矢印：始点と終点の2点で描く
#place(top + left, dx: 1em, dy: 15em, tiptoe.line(
  start: (0.3em, 2.1em),
  end: (6.1em, 0.9em),
  stroke: 0.2em + colors.secondary-10,
  tip: overlap(tiptoe.triangle.with(length: 0.6em, width: 0.6em)),
))
// 波打つ細い矢印：始点、曲がり具合を決める2点、終点の4点で描く
#place(top + left, dx: 2em, dy: 17em, tiptoe.curve(
  stroke: 0.05em + colors.primary-10,
  tip: tiptoe.straight.with(length: 0.5em, width: 0.5em),
  curve.move((0.05em, 1.3em)),
  curve.cubic((2em, 0.8em), (4em, 0.9em), (5.6em, 0.5em)),
))
// まっすぐ上向きの矢印：下の端から矢じりの先まで太くなる
#place(top + left, dx: 10em, dy: 6em, taper-arrow(
  width: 0.775em,
  tip: tiptoe.triangle.with(length: 145%, width: 297%),
  curve.move((1.17em, 6.79em)),
  curve.line((1.17em, 0.03em)),
))
// 上下両向きの矢印：上の矢じりが大きい。胴は下へ細くなる
#place(top + left, dx: 13em, dy: 6em, taper-arrow(
  width: 0.87em,
  w1: 0.52,
  tip: tiptoe.triangle.with(length: 128%, width: 265%),
  toe: tiptoe.triangle.with(length: 146%, width: 312%),
  curve.move((1.22em, 5.93em)),
  curve.line((1.22em, 0.03em)),
))
// 極太の直線の矢印：太さが一様なため、tiptoe の太い線で描く
#place(top + left, dx: 12.5em, dy: 15em, tiptoe.line(
  start: (0.09em, 1.7em),
  end: (5.23em, 1.7em),
  stroke: 1.61em + colors.primary-10,
  tip: overlap(tiptoe.triangle.with(length: 100%, width: 200%)),
))
// 吹き出し：角の丸い長方形と、左下へ伸びる三角のしっぽ。文字を入れるときは rect の本体に渡す
#place(top + left, dx: 17em, dy: 8em, {
  place(rect(width: 5.96em, height: 2.39em, radius: 0.26em, fill: colors.primary-10))
  place(polygon(fill: colors.primary-10, (1.09em, 2.27em), (0.36em, 3.62em), (0.58em, 2.1em)))
})
// 縦の細い括弧：右・上・下の3辺だけ線を引いた長方形
#place(top + left, dx: 33.05em, dy: 10.05em, {
  let s = 0.05em + colors.primary-10
  rect(width: 0.2em, height: 5.5em, stroke: (top: s, right: s, bottom: s))
})
// QR コード（zebra）
#place(dx: 28em, dy: 4em, qrcode("https://typst.app", width: 4em, quiet-zone: 2))
]
#place(top + left, dx: 500pt, dy: 220pt, badge[何かの見出し])

== よく使う図形のパターン②
#shapes[
// 光彩付きの点：中心 (cx, cy)、半径 r。光彩は点の縁で不透明度40%、半径 halo で透明になる
#let dot(cx, cy, r, c, halo: 0.62em) = {
  place(dx: cx - halo, dy: cy - halo, circle(radius: halo, fill: gradient.radial((c.transparentize(60%), 0%), (c.transparentize(60%), r / halo * 100%), (c.transparentize(100%), 100%))))
  place(dx: cx - r, dy: cy - r, circle(radius: r, fill: c))
}
#dot(20.75em, 2.75em, 0.47em, colors.secondary-10)
#dot(23.25em, 2.75em, 0.47em, colors.primary-10)
// 縁をぼかした小さい点
#place(dx: 21.6em, dy: 4.1em, circle(radius: 0.4em, fill: gradient.radial((colors.secondary-10, 0%), (colors.secondary-10, 40%), (colors.secondary-10.transparentize(100%), 100%))))
// メッセージ円：左上 (x, y)、幅10em。円の上に文字を置いて、下に楕円の台を敷く
#let message-circle(x, y, body) = {
  // 下の楕円（台）
  place(dx: x + 0.07em, dy: y + 4.49em, ellipse(width: 8.62em, height: 3.68em, fill: colors.primary-3))
  // 円
  place(dx: x + 3.06em, dy: y + 0.03em, circle(radius: 3.27em, fill: colors.secondary-10))
  // 2つを斜めに切る、地の色の帯
  place(dx: x, dy: y, line(start: (1.25em, 7.95em), end: (9.84em, 4.16em), stroke: 0.5em + colors.surface-2))
  // 文字（円の中心に置く）
  place(dx: x + 3.33em, dy: y + 1.8em, box(width: 6em, height: 3em, align(center + horizon, text(fill: colors.secondary-contrast, size: 0.9em, weight: "bold", body))))
}
#message-circle(25em, 3em)[何か \ メッセージ]
// Bootstrap Icons の ○ と ×
#place(dx: 19em, dy: 13em, bsicon("circle", height: 5em, color: colors.primary-10))
#place(dx: 25em, dy: 13em, bsicon("x-lg", height: 5em, color: colors.secondary-10))
// 3つの段階が巡る図：中心から半径 r の輪の上に120° おきに円を置いて、弧の矢印でつなぐ
#place(top + left, {
  set text(white, weight: "bold")
  // 円を並べる輪の半径（図の中心から各円の中心まで）
  let r = 6em
  let step(pos, name, body) = node(pos, text(1.2em, body), name: name)
  let flow(from, to, body, ..args) = edge(from, "-|>", to, bend: 60deg, text(colors.primary-10, body), ..args)
  diagram(
    node-shape: "circle",
    node-fill: colors.primary-10,
    node-radius: 4em,
    edge-stroke: 4pt + colors.primary-10,
    mark-scale: 70%,
    step((90deg, r), <1>)[① \ ひとつめ],
    step((-30deg, r), <2>)[② \ ふたつめ],
    step((210deg, r), <3>)[③ \ みっつめ],
    flow(<1>, <2>)[変化1],
    flow(<2>, <3>, label-sep: 0.7em)[変化2], // 下の弧はいちばん低い所でラベルと向き合うため、少し離す
    flow(<3>, <1>)[変化3],
  )
})
]

= よく使うレイアウト

== 3カードのレイアウトテンプレート
#message[3つあることが一目でわかる]
#grid(columns: 3, gutter: 10pt)[
  #card(eyebrow: "カード①", title: "カードの見出し", height: 82%)[]
][
  #card(eyebrow: "カード②", title: "カードの見出し", height: 82%)[]
][
  #card(eyebrow: "カード③", title: "カードの見出し", height: 82%)[]
]

== 3カードのレイアウトテンプレートのアレンジ
#message[順序関係がある場合は並列よりこちらが良い]
#grid(columns: 3, gutter: -60pt)[
  #card(eyebrow: "カード①", title: "カードの見出し", height: 60%)[]
][
  #v(40pt)
  #card(eyebrow: "カード②", title: "カードの見出し", height: 60%)[]
][
  #v(80pt)
  #card(eyebrow: "カード③", title: "カードの見出し", height: 60%)[]
]
// 下へ曲がり込む弧の矢印：枠（幅2.6em）の左上を (dx, dy) に置いて、枠の中央を中心に angle だけ回す
#let down-arrow(dx, dy, angle) = place(top + left, dx: dx, dy: dy, rotate(angle, box(width: 2.6em, height: 2.94em, taper-arrow(
  width: 0.65em,
  curve.move((0.15em, 0.06em)),
  curve.quad((1.74em, 0.69em), (1.7em, 2.92em)),
))))
#shapes[
  #down-arrow(14em, 3.2em, -32deg) // カード①から②へ
  #down-arrow(26em, 5.2em, -32deg) // カード②から③へ
]

== 4カードのレイアウトテンプレート
#message[カードの間隔やアスペクト比は適宜調整]
#grid(columns: 2, gutter: 10pt)[
  #card(eyebrow: "カード①", title: "カードの見出し", height: 39%)[]
][
  #card(eyebrow: "カード②", title: "カードの見出し", height: 39%)[]
][
  #card(eyebrow: "カード③", title: "カードの見出し", height: 39%)[]
][
  #card(eyebrow: "カード④", title: "カードの見出し", height: 39%)[]
]

== 4カードのレイアウトテンプレートのアレンジ
#message[循環がある場合はこんな感じが良い]
// 輪になって巡る太い弧の矢印。形は「よく使う図形のパターン」の太く短い弧を0.95倍したもので、箱の中央を中心に angle だけ回す。尾は箱の左端から tail だけ内側で、水平に始まる
#let arrow-scale = 0.95
#let arrow-box = (width: 2em * arrow-scale, height: 1.78em * arrow-scale)
#let arrow-tail = 0.01em * arrow-scale
#let cycle-arrow(angle) = rotate(angle, box(..arrow-box, taper-arrow(
  width: 0.7em * arrow-scale,
  w1: 0.85,
  curve.move((arrow-tail, 1.05em * arrow-scale)),
  curve.quad((0.62em * arrow-scale, 1.05em * arrow-scale), (1.96em * arrow-scale, 0.49em * arrow-scale)),
)))
#let card-gutter = 10pt
// カードの並びの真ん中（溝の交わるところ）を中心に、4本を回転対称に置く。下の矢印を基準に、真ん中から下へ r、横へ t ずらす。t は、尾がカード③の右の枠線（溝の左の縁）にぴったり付く量。ほかの3本は、位置も矢印と同じ角度だけ回す
#block(width: 100%, {
  grid(columns: 2, gutter: card-gutter)[
    #card(eyebrow: "カード①", title: "カードの見出し", height: 39%)[]
  ][
    #card(eyebrow: "カード②", title: "カードの見出し", height: 39%)[]
  ][
    #card(eyebrow: "カード③", title: "カードの見出し", height: 39%)[]
  ][
    #card(eyebrow: "カード④", title: "カードの見出し", height: 39%)[]
  ]
  shapes({
    let r = 3.8em
    let t = arrow-box.width / 2 - arrow-tail - card-gutter / 2
    for (angle, dx, dy) in ((0deg, t, r), (270deg, r, -t), (180deg, -t, -r), (90deg, -r, t)) {
      place(center + horizon, dx: dx, dy: dy, cycle-arrow(angle))
    }
  })
})

== レイアウト例
#message[3つ組写真と説明文のセット]
#grid(columns: 3, gutter: 4pt)[
  #figure(framed(image("images/sample-gradient.webp", width: 100%, height: 53%, fit: "cover")), caption: [グラデーション])
][
  #figure(framed(image("images/sample-tiles.svg", width: 100%, height: 53%, fit: "cover")), caption: [タイル配置])
][
  #figure(framed(image("images/sample-pine-flow.svg", width: 100%, height: 53%, fit: "cover")), caption: [松葉散らし文様風])
]
3枚に共通することや、見比べてほしい点をここに書きます。キャプションは写真ごとに短く付けます。

== 参考文献
#bibliography("references.bib")
