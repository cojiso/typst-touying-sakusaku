// 通常のスライドのページの枠：ヘッダとフッタ、それを入れる余白。ヘッダとフッタには、テーマの header、header-right、footer、footer-right に渡したものを表示する
#import "@preview/touying:0.8.0": components, config-page, utils
#import "design.typ"

/// スライドの番号を「n / m」の形で表示する。header-right の既定
///
/// - self (dictionary): touying の self
/// -> content
#let slide-number(self) = {
  set text(number-width: "tabular")
  let text-space = design.text-space
  let height = design.slash-height
  // 字面の中心は文字の大きさに比例するため、小さい m の中心は n の中心より低い。その差だけ m を持ち上げる。ratio は n に対する m の大きさの比（大きさはステップに反比例する）
  let ratio = design.sizes.header / design.sizes.slide-number-total
  let lift = (1 - ratio) * design.face-center
  // 斜めの線は、線の真ん中が n の字面の中心（design.face-center）に来るように、箱を持ち上げる
  let slash = box(width: height / 2, height: height, baseline: height / 2 - design.face-center, line(start: (100%, 0%), end: (0%, 100%), stroke: design.rule-width + self.colors.neutral-7))
  text(fill: self.colors.neutral-9, context utils.slide-counter.display())
  h(text-space(1))
  slash
  h(text-space(1))
  box(baseline: -lift, text(..design.text-step(design.sizes.slide-number-total, from: design.sizes.header), fill: self.colors.neutral-8, utils.last-slide-number))
}

/// スライドのタイトル（`==` の見出し）。header の既定
///
/// - self (dictionary): touying の self
/// -> content
#let current-heading(self) = utils.display-current-heading(depth: self.slide-level)

/// config-info の logo を、フッタの文字と同じ高さ（仮想ボディの1em の箱）に縮めて表示する。footer-right の既定
///
/// - self (dictionary): touying の self
/// -> content
#let logo(self) = if self.info.logo != none { design.fit-em-box(self.info.logo) }

// ヘッダのまわりのアキ。ページの端 → 文字、文字 → 線、線 → 中身
#let _header-space = (edge: design.space(5), rule: design.space(2), body: design.space(5))

// フッタのまわりのアキ。中身 → 文字、文字 → ページの端
#let _footer-space = (body: design.space(1), edge: design.space(1))

/// ヘッダ。左に header、右に header-right を置いて、下に線を引く。左が長くて入りきらないときは、幅に合わせて縮める
#let header(self) = {
  let base = self.store.font-size
  let space = design.space
  set std.align(bottom)
  set text(..design.text-step(design.sizes.header, base: base))
  block(
    width: 100%,
    // touying はヘッダをページの端から端まで広げる。線は端から端まで引いて、文字は inset で端から離す
    inset: (x: space(5), bottom: _header-space.rule),
    stroke: (bottom: design.rule-width + self.colors.neutral-7),
    grid(
      columns: (1fr, auto),
      column-gutter: design.text-space(5),
      text(fill: self.colors.neutral-11, utils.fit-to-width(grow: false, 100%, utils.call-or-display(self, self.store.header))),
      text(fill: self.colors.neutral-9, utils.call-or-display(self, self.store.header-right)),
    ),
  )
}

/// フッタ。左に footer、右に footer-right を置く
#let footer(self) = {
  let base = self.store.font-size
  let space = design.space
  set std.align(bottom)
  set text(..design.text-step(design.sizes.footer, base: base))
  block(
    width: 100%,
    inset: (x: space(5), bottom: _footer-space.edge),
    components.left-and-right(
      text(fill: self.colors.neutral-10, utils.call-or-display(self, self.store.footer)),
      text(fill: self.colors.neutral-12, utils.call-or-display(self, self.store.footer-right)),
    ),
  )
}

/// 下の余白。フッタの文字の行と、そのまわりのアキ
///
/// - base (length): パラグラフの文字の大きさ
/// - footer (bool): フッタの文字の行を取るか。フッタが空のスライドでは false にして、アキだけを残す
/// -> length
#let margin-bottom(base, footer: true) = _footer-space.body + (if footer { design.font-size(base, design.sizes.footer) } else { 0pt }) + _footer-space.edge

/// 通常のスライドのページ。ヘッダとフッタを置いて、その分の上下の余白を取る
///
/// - base (length): パラグラフの文字の大きさ
/// -> dictionary
#let page-config(base) = config-page(
  header: header,
  footer: footer,
  header-ascent: _header-space.body,
  footer-descent: 0pt,
  margin: (
    top: _header-space.edge + design.font-size(base, design.sizes.header) + _header-space.rule + _header-space.body,
    bottom: margin-bottom(base),
    x: design.space(8),
  ),
)
