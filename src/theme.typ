#import "@preview/touying:0.8.0": *
#import "design.typ"
#import "styles.typ"
#import "frame.typ"
#import "slides.typ"

/// sakusaku のテーマ
///
/// 文書の言語は Typst の `set text(lang: ..)` で決める
///
/// 色を変えるときは、配色を変数に入れてテーマに渡して、自分で描く図にも同じ配色を使う
///
/// ```typst
/// #let colors = sakusaku-colors(primary: "jade")
/// #show: sakusaku-theme.with(colors: colors)
/// #rect(fill: colors.primary-9)
/// ```
///
/// - aspect-ratio (str): ページの縦横比。"16-9" か "4-3"
/// - font (str, array): フォント
/// - code-font (str, array): コードのフォント。和文は本文のフォントになる
/// - font-size (length): 本文の文字の大きさ。見出しの文字サイズや行送りの基準
/// - colors (dictionary): 配色。`sakusaku-colors(..)` で作る
/// - header (content, function): ヘッダの左
/// - header-right (content, function): ヘッダの右。総数を付けずに番号だけなら `context utils.slide-counter.display()`、何も表示しないなら none
/// - footer (content, function): フッタの左
/// - footer-right (content, function): フッタの右。既定は config-info の logo
/// - date-format (str, array): config-info の date に datetime を渡したときの書式。datify の書式で書く。配列でも渡せる
/// - args (dictionary): touying の設定。`config-info(..)` や `config-page(..)` のように書く
#let sakusaku-theme(
  aspect-ratio: "16-9",
  font: design.font,
  code-font: design.code-font,
  font-size: design.font-base,
  colors: design.colors(),
  header: frame.current-heading,
  header-right: frame.slide-number,
  footer: none,
  footer-right: frame.logo,
  date-format: ("y.MM.dd", "EEE"),
  ..args,
  body,
) = {
  assert(
    type(colors) == dictionary and "text" in colors,
    message: "sakusaku: colors must be a color scheme made with sakusaku-colors(..).",
  )
  // Quarto の拡張（quarto-touying-typst）が渡す引数のうち使わないものをエラーにせず無視する
  let ignored-quarto-args = ("font-family-body", "font-family-heading", "font-family-mono", "heading-font")
  let unknown = args.named().keys().filter(key => key not in ignored-quarto-args)
  assert(
    unknown.len() == 0,
    message: "sakusaku: unknown option(s): " + unknown.join(", ") + ". Touying settings go in config-* arguments, such as config-info(title: ..).",
  )
  show: touying-slides.with(
    config-page(..utils.page-args-from-aspect-ratio(aspect-ratio)),
    frame.page-config(font-size),
    config-common(
      slide-fn: slides.slide,
      new-section-slide-fn: slides.new-section-slide,
      notes-fn: slides.notes,
      // 太字を強調の色にする規則は styles.init で持つ。touying のこの設定のままだと、コードの中の太字の語まで強調の色になる
      show-strong-with-alert: false,
    ),
    config-methods(
      init: styles.init,
      // Radix のステップの役割に合わせて、文字の色はステップ11を使う
      alert: (self: none, it) => text(fill: self.colors.primary-11, it),
    ),
    config-colors(..colors),
    config-store(
      font: font,
      code-font: code-font,
      font-size: font-size,
      header: header,
      header-right: header-right,
      footer: footer,
      footer-right: footer-right,
      date-format: date-format,
    ),
    ..args.pos(),
  )
  body
}
