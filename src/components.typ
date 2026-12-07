// スライドの中身に置く部品：message、card、badge、framed、callout。どれも touying-fn-wrapper-raw で self を受け取る
// 文字の大きさと文字まわりのアキは、まわりの文字に対する比で書く。`text(size: ..)` の中に置くと、部品も一緒に大きさが変わる。枠の内側の余白は配置のアキの単位で書く
#import "@preview/touying:0.8.0": touying-fn-wrapper-raw
#import "design.typ"
#import "radix.typ"

#let _message(self: none, fill: auto, body) = block(
  width: 100%,
  below: design.text-space(8),
  {
    set par(leading: design.line-gap(design.sizes.message))
    text(..design.text-step(design.sizes.message), weight: "bold", fill: if fill == auto { self.colors.text } else { fill }, body)
  },
)

/// スライドのメッセージ。パラグラフライティングのトピックセンテンスにあたる1文で、見出しの問いに答える。下の箇条書きで、根拠や具体例を挙げて支える
///
/// ```typst
/// == 提案手法は速いか
/// #message[提案手法は従来の2倍速い]
/// - 根拠となる実験の結果
/// ```
///
/// - fill (auto, color): 文字の色。auto ならふつうの文字の色（`text`）
/// - body (content): メッセージ
#let message(fill: auto, body) = touying-fn-wrapper-raw(_message.with(fill: fill), body)

#let _card(self: none, eyebrow: none, title: none, height: auto, body) = block(
  width: 100%,
  height: height,
  fill: self.colors.surface-1,
  stroke: design.rule-width + self.colors.primary-10,
  radius: design.radius,
  inset: design.space(3),
  {
    if eyebrow != none {
      block(below: design.text-space(1), text(..design.text-step(design.sizes.card.eyebrow), weight: "bold", fill: self.colors.neutral-11, eyebrow))
    }
    if title != none {
      block(below: design.text-space(3), {
        set par(leading: design.line-gap(design.sizes.card.title))
        text(..design.text-step(design.sizes.card.title), weight: "bold", fill: self.colors.primary-11, title)
      })
    }
    set par(leading: design.line-gap(design.sizes.card.body))
    text(..design.text-step(design.sizes.card.body), body)
  },
)

/// 枠で囲んだまとまり。小さな添え書き、見出し、説明を縦に並べる。grid で横に並べて、3つや4つの項目を見せるために使う
///
/// ```typst
/// #grid(columns: 3, gutter: 0.5em, card(eyebrow: [①], title: [見出し])[説明], ..)
/// ```
///
/// - eyebrow (none, content): 見出しの上に小さく表示する添え書き（番号など）
/// - title (none, content): 見出し
/// - height (auto, length, relative): 高さ。auto なら中身に合わせる
/// - body (content): 説明
#let card(eyebrow: none, title: none, height: auto, body) = touying-fn-wrapper-raw(_card.with(eyebrow: eyebrow, title: title, height: height), body)

#let _badge(self: none, fill: auto, text-fill: auto, body) = text(
  ..design.text-step(design.sizes.badge),
  // 文字の上下の端を仮想ボディにそろえて、上下のアキを inset だけで決める
  ..design.em-box,
  weight: "bold",
  fill: if text-fill != auto { text-fill } else if fill == auto { self.colors.primary-contrast } else { white },
  box(fill: if fill == auto { self.colors.primary-10 } else { fill }, radius: design.radius, inset: (x: design.text-space(3), y: design.text-space(2)), body),
)

/// 色の地に太字の、小さな札。図の部分に名前を付けたり、見出しに印を添えたりするために使う。置く場所は `place` で決める
///
/// ```typst
/// #place(dx: 25em, dy: 11em, badge[何かの見出し])
/// ```
///
/// - fill (auto, color): 地の色。auto なら primary のステップ10
/// - text-fill (auto, color): 文字の色。auto なら、fill も auto のときは primary-contrast、ほかは白
/// - body (content): 札の文字
#let badge(fill: auto, text-fill: auto, body) = touying-fn-wrapper-raw(_badge.with(fill: fill, text-fill: text-fill), body)

#let _framed(self: none, body) = box(
  stroke: design.rule-width * 2 + self.colors.neutral-3,
  radius: design.radius * 2,
  clip: true,
  body,
)

/// 薄い色の枠で囲んで、角を丸める。地の色と見分けにくい写真やスクリーンショットの境目を見せるために使う。中身の角も枠に合わせて切る
///
/// ```typst
/// #figure(framed(image("photo.jpg", width: 100%)), caption: [写真])
/// ```
///
/// - body (content): 囲む中身
#let framed(body) = touying-fn-wrapper-raw(_framed, body)

// 渡された色の色相だけを借りて、明るさと彩度の上限は primary のステップ n に合わせる。Quarto はコールアウトの種類を渡さず、種類ごとの色だけを渡すため、色相で種類を見分けられるようにする
#let _tint(self, c, n) = {
  let (l, chroma, _, ..) = oklch(self.colors.at("primary-" + str(n))).components()
  let (_, c-chroma, hue, ..) = oklch(c).components()
  oklch(l, calc.min(c-chroma, chroma), hue)
}

// コールアウトの色。名前なら、テーマの primary か secondary、または Radix の色のステップ9にする
#let _callout-color(self, c) = {
  if type(c) != str { return c }
  if c in ("primary", "secondary") { return self.colors.at(c + "-9") }
  assert(c in radix.light, message: "sakusaku: icon_color \"" + c + "\" is neither primary, secondary nor a Radix color name.")
  radix.light.at(c).at(8)
}

#let _callout(self: none, title: none, icon: none, icon-color: black, body) = {
  let icon-color = _callout-color(self, icon-color)
  block(
    width: 100%,
    breakable: false,
    radius: design.radius,
    fill: _tint(self, icon-color, 3),
    inset: design.space(3),
    {
      let main = {
        if title not in (none, [], "") { text(weight: "bold", fill: _tint(self, icon-color, 11), title) }
        if body != [] {
          if title not in (none, [], "") { v(design.text-space(3), weak: true) }
          body
        }
      }
      // アイコンの列は1em に決めて中央に置く。アイコンの幅によらず、どのコールアウトでもタイトルの始まる位置がそろう
      if icon == none { main } else {
        // 関数なら、タイトルの字の色を渡して呼ぶ。色を引数で決める画像のアイコンも、タイトルと同じ色にできる
        let fill = _tint(self, icon-color, 11)
        let icon = if type(icon) == function { icon(fill) } else { icon }
        grid(columns: (1em, 1fr), align: (center, left), column-gutter: design.text-space(2), text(weight: "bold", fill: fill, icon), main)
      }
    },
  )
}

/// Quarto のコールアウト（`::: {.callout-note}` など）を表示する。Quarto が Typst に書き出す `callout(..)` の呼び出しと同じ引数を受け取る。そのため、sakusaku を `import ..: *` すると、Quarto の既定のコールアウトがこの見た目に置き換わる。Typst から直接使ってもよい
///
/// 色は icon_color の色相だけを使う。地の明るさは primary のステップ3に、アイコンとタイトルの字はステップ11にそろえる。icon_color には、色のほかに "primary"、"secondary"、Radix の色名も渡せる。background_color と body_background_color は Quarto との互換のために受け取るだけで使わない
///
/// ```typst
/// #callout(title: [メモ], icon_color: "blue", body: [本文])
/// ```
///
/// - body (content): 本文
/// - title (content, str): タイトル
/// - background_color (color): 使わない
/// - icon (none, content, function): タイトルの左に表示するアイコン。関数なら、タイトルの字の色を受け取ってアイコンを返す（`c => bsicon("info-circle-fill", color: c)` など）
/// - icon_color (color, str): 色相を借りる色。"primary" か "secondary" ならテーマのその色、Radix の色名（"red" など）ならその色の、それぞれステップ9
/// - body_background_color (color): 使わない
#let callout(body: [], title: none, background_color: none, icon: none, icon_color: black, body_background_color: none) = touying-fn-wrapper-raw(_callout.with(title: title, icon: icon, icon-color: icon_color), body)
