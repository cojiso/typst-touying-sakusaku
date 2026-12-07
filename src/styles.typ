// テーマ全体の書式。touying の init から呼ぶため、touying の記事モードでは使われない
//
// pt で決めるのは、init の最初にあるパラグラフの大きさだけで、ほかの文字の大きさ、行間、アキはすべて em で書く。そのため、スライドの中で `set text(size: ..)` や `text(size: ..)` を書くと、それが適用される範囲の書式は釣り合いを保ったまま大きさだけ変わる
#import "design.typ"

// 箇条書き（list と enum）の入れ子の深さ。show の中で1つ増やして、抜けるときに戻す
#let _depth = counter("sakusaku-list-depth")

// 深さ d の箇条書きの文字。大きさは1つ外側の階層に対する比で、掛け合わせると design.sizes.list のステップになる。1階層目は太くする。深いところは少し薄い色で細くする
#let _list-text(self, d) = {
  let steps = design.sizes.list
  let step(i) = steps.at(calc.min(i, steps.len()) - 1)
  let outer = if d == 1 { design.sizes.paragraph } else { step(d - 1) }
  let style = design.text-step(step(d), from: outer)
  if d == 1 { (..style, weight: "bold") } else { (..style, weight: "regular", fill: self.colors.neutral-11) }
}

// 深さ d の箇条書きの行間
#let _list-gap(d) = {
  let steps = design.sizes.list
  design.line-gap(steps.at(calc.min(d, steps.len()) - 1))
}

// 箇条書きの印。1階層目は primary で少し大きくする。深いところは neutral
#let _marker(self) = context {
  let d = _depth.get().first()
  let radius = if d == 1 { design.marker-radius.first } else { design.marker-radius.rest }
  let fill = if d == 1 { self.colors.primary-10 } else { self.colors.neutral-9 }
  // 字面の中心の2倍の高さの箱の真ん中に置くと、丸の中心が字面の中心に来る
  box(height: 2 * design.face-center, align(horizon, circle(radius: radius, fill: fill)))
}

// 番号付きの箇条書きの番号。1階層目は primary、深いところは neutral
#let _numbering(self) = (..n) => context {
  let d = _depth.get().first()
  let fill = if d == 1 { self.colors.primary-11 } else { self.colors.neutral-11 }
  text(fill: fill, str(n.pos().last()) + ".")
}

// list と enum の show。深さを1つ増やして、その深さの文字の設定で中身を組む
#let _nest(self, it) = {
  _depth.step()
  context {
    let d = _depth.get().first()
    set text(.._list-text(self, d))
    set par(leading: _list-gap(d))
    it
  }
  _depth.update(d => d - 1)
}

/// touying の init に渡す関数。テーマ全体の書式を決める
#let init(self: none, body) = {
  let text-space = design.text-space

  // --- 文字、パラグラフ、箇条書き ---
  set text(font: self.store.font, fill: self.colors.text, ..design.text-step(design.sizes.paragraph, base: self.store.font-size))
  // touying の show-strong-with-alert の代わり。コードの中の太字は、コードのところで戻す
  show strong: self.methods.alert.with(self: self)

  set par(leading: design.line-gap(design.sizes.paragraph), spacing: text-space(5))

  set list(marker: _marker(self), indent: 0pt, body-indent: text-space(3), spacing: text-space(5))
  set enum(numbering: _numbering(self), indent: 0pt, body-indent: text-space(3), spacing: text-space(5))
  show list: _nest.with(self)
  show enum: _nest.with(self)

  // --- 見出し ---
  // 見出しのアキは、見出しの字ではなくパラグラフの字で測って、まわりのアキとそろえる
  let paragraph-space(k) = self.store.font-size * (text-space(k) / 1em)

  // `===` の見出し
  show heading.where(level: 3): set text(..design.text-step(design.sizes.heading-3), weight: "bold", fill: self.colors.text)
  show heading.where(level: 3): set par(leading: design.line-gap(design.sizes.heading-3))
  show heading.where(level: 3): set block(above: paragraph-space(8), below: paragraph-space(5))

  // `====` の見出し
  show heading.where(level: 4): set text(..design.text-step(design.sizes.heading-4), weight: "bold", fill: self.colors.text)
  show heading.where(level: 4): set par(leading: design.line-gap(design.sizes.heading-4))
  show heading.where(level: 4): it => block(above: paragraph-space(8), below: paragraph-space(3), {
    box(width: text-space(1), height: 1em, baseline: -design.em-box.bottom-edge, fill: self.colors.primary-10, radius: design.rule-width)
    h(text-space(2))
    it.body
  })

  // --- コード ---
  // コードの文字
  let families(it) = if type(it) == array { it } else { (it,) }
  set raw(theme: self.colors.code-theme)
  show raw: set text(
    font: families(self.store.code-font) + families(self.store.font),
    // Typst がコードに掛ける0.8倍を打ち消して、まわりの文字とそろえる
    size: 1em / 0.8,
    weight: "regular",
    // Typst は tmTheme の既定の字の色を使わないため、字の色は別に付ける
    fill: self.colors.code-text,
  )

  // コードの中の太字（キーワードなど）も strong として組まれるため、コードの中ではただの太字に戻して、強調の色が付かないようにする
  show raw: it => {
    show strong: s => text(weight: "bold", s.body)
    it
  }

  // インラインのコードは、薄い地で囲む。box だと長いコードが折り返されず塊になるため、行をまたいで折れる highlight で囲む
  show raw.where(block: false): it => {
    // 地の上下は、上下に長い欧文の記号（| やかっこ）がはみ出ないよう、仮想ボディより伸ばす
    let top = design.em-box.top-edge + text-space(1)
    let bottom = design.em-box.bottom-edge - text-space(1)
    // 地の左右の端は、幅0の箱の outset で、まわりの h の上まで広げる。highlight の extent で広げると、和文を混ぜたとき前の字に重なって欠ける（typst/typst#2939）
    let cap(side) = box(width: 0pt, height: 0pt, outset: (top: top, bottom: -bottom, (side): text-space(2)), fill: self.colors.code-background, radius: ((side): design.radius))
    // まわりの文字とは2単位空ける。和文と並ぶと、この h が Typst の和欧間の自動のアキの代わりになる
    h(text-space(2), weak: true) + cap("left") + sym.wj + highlight(fill: self.colors.code-background, extent: 0pt, top-edge: top, bottom-edge: bottom, it) + sym.wj + cap("right") + h(text-space(2), weak: true)
  }

  // コードのブロック
  show raw.where(block: true): set block(width: 100%, fill: self.colors.code-background, inset: design.space(3), radius: design.radius)
  show raw.where(block: true): set par(leading: text-space(2))

  // --- 図表 ---
  show figure.caption: set text(..design.text-step(design.sizes.caption), fill: self.colors.neutral-11)
  show figure.caption: set par(leading: design.line-gap(design.sizes.caption))
  set figure(gap: text-space(2))

  // 表を入れた figure
  // Quarto はキャプションの付いた表を kind: "quarto-float-tbl" の figure として書き出すため、それも表として扱う
  let table-figure = figure.where(kind: table).or(figure.where(kind: "quarto-float-tbl"))
  let table-caption = figure.caption.where(kind: table).or(figure.caption.where(kind: "quarto-float-tbl"))
  show table-figure: set figure.caption(position: top)
  show table-caption: set text(fill: self.colors.text)
  // 表のキャプションを表の左端にそろえる。figure は box に入れて表の幅に縮め中央に置く
  show table-caption: set align(left)
  show table-figure: it => align(center, box(it))

  // 表の線。上と下に太めの線、見出しの行の下に細い線を引いて、縦の線と行の間の線は引かない（booktabs の形）
  let table-rule(k) = design.rule-width * k + self.colors.neutral-10
  let table-stroke = (x, y) => if y == 0 { (top: table-rule(1.5), bottom: table-rule(0.75)) }
  set table(stroke: table-stroke, inset: (x: text-space(3), y: text-space(2)))
  // 太さだけを書いて引いた線にも、表の線の色を付ける。tinytable は 0.18 から、線の色を書かずに Typst へ書き出す
  set table.hline(stroke: self.colors.neutral-10)
  set table.vline(stroke: self.colors.neutral-10)
  show table.cell.where(y: 0): set text(weight: "bold")
  show table: it => {
    // 表の中の太字は、強調の色を付けずにただの太字にする。tinytable は見出しを太字にするとき strong を使う
    show strong: s => text(weight: "bold", s.body)
    // 表の下の線。stroke の関数には行の数が渡らないため、表の外に引く。stroke を自分で決めた表（tinytable など）には引かない
    if it.stroke == table-stroke { block(box(stroke: (bottom: table-rule(1.5)), it)) } else { it }
  }

  // コードを入れた figure
  // Quarto はキャプションの付いたコードを kind: "quarto-float-lst" の figure として書き出すため、それもコードとして扱う
  let code-figure = figure.where(kind: raw).or(figure.where(kind: "quarto-float-lst"))
  let code-caption = figure.caption.where(kind: raw).or(figure.caption.where(kind: "quarto-float-lst"))
  show code-figure: set figure.caption(position: top)
  // 表と違って箱に入れない。箱に入れると、コードの枠がコードの幅に縮む
  show code-caption: set align(left)

  // 図表の上下は、パラグラフの間より広くあけて、キャプションと図表をひとかたまりに見せる。キャプションの字は小さいため、パラグラフの間と同じアキでは前の文に続いて見える。後ろに書いた show ほど先に効くため、表を箱に入れる show より後ろに置いて、いちばん外側を包む
  show figure: it => block(above: paragraph-space(8), below: paragraph-space(8), it)

  set figure.caption(separator: h(1em))

  // --- 参考文献 ---
  // 見出しはスライドのタイトルに任せる。字はキャプションと同じ大きさにして、1枚に多く載せる
  set bibliography(title: none)
  show bibliography: set text(..design.text-step(design.sizes.bibliography))
  show bibliography: set par(leading: design.line-gap(design.sizes.bibliography), spacing: text-space(3))
  show bibliography: it => {
    // 番号や略号の列は primary、URL はグレーにする
    show grid.cell.where(x: 0): set text(fill: self.colors.primary-11)
    show link: set text(fill: self.colors.neutral-11)
    it
  }
  body
}
