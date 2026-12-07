#import "@preview/touying:0.8.0": *
#import "@preview/datify:1.3.0": display-date
#import "design.typ"
#import "frame.typ"

// どのスライドにも共通する設定。使う人の config を最後に重ね、テーマの設定より優先させる
#let _prepare(self, config, ..kind-config) = utils.merge-dicts(self, config-page(fill: self.colors.surface-2), ..kind-config.pos(), config)

// ヘッダとフッタを描かないスライド（セクションの始まり、focus-slide）のページ。上下の余白をそろえて、縦の真ん中に置いた中身がページの真ん中に来るようにする
#let _bare-page = config-page(header: none, footer: none, margin: design.space(8))

/// 通常のスライド。`== 見出し` ごとに touying が作る
///
/// - config (dictionary): このスライドだけの設定。`config-xxx` で書く
/// - repeat (auto, int): サブスライド（アニメーションで順に見せる1枚1枚）の数。auto なら touying が数える
/// - setting (function): スライドの中身に適用する set や show
/// - composer (auto, function, array): スライドの中身を並べる方法。`(1fr, 2fr)` のような配列なら、その幅の列に並べる
/// - bodies (content): スライドの中身
#let slide(config: (:), repeat: auto, setting: body => body, composer: auto, ..bodies) = touying-slide-wrapper(self => {
  self = _prepare(self, config)
  // フッタの左右がどちらも空なら、下の余白からフッタの文字の行を抜く。ロゴを渡さないときも、このスライドだけ消したときも同じ。使う人の config は、もう一度重ねて優先させる
  let empty(it) = (if type(it) == function { it(self) } else { it }) in (none, [], "")
  if empty(self.store.footer) and empty(self.store.footer-right) {
    self = utils.merge-dicts(self, config-page(margin: (bottom: frame.margin-bottom(self.store.font-size, footer: false))), config)
  }
  touying-slide(self: self, repeat: repeat, setting: setting, composer: composer, ..bodies)
})

/// タイトルスライド。タイトルや著者などは config-info の値を使って、引数で上書きできる
///
/// config-info の title、subtitle、author、institution、contact、date、logo、extra に加えて、次の項目も扱う
/// - event-title：右上に日付と並べて表示する、発表するイベントの名前
/// - time：右上の日付のあとに表示する時刻。`[13:30–15:00]` のように書く
/// - title-graphic：発表のタイトルの上に表示する画像。高さを `100%` にすると、タイトルより上の空いている高さいっぱいに広がる（タイトルの行数で変わる）。`115pt` のように決めると、その高さでタイトルのすぐ上に置かれる
///
/// contact は所属の右に並べて表示する。extra は、左上に小さく表示する補足として扱う
///
/// - config (dictionary): このスライドだけの設定
#let title-slide(config: (:), ..args) = touying-slide-wrapper(self => {
  // 余白は、上の1行に合わせて space(5) にする。ほかの中身は pad で内側へ寄せる
  self = _prepare(self, config, config-common(freeze-slide-counter: true), config-page(header: none, footer: none, margin: design.space(5)))
  let base = self.store.font-size
  let space = design.space
  let text-space = design.text-space
  let step(role) = design.text-step(design.sizes.title-slide.at(role), base: base)
  // config-info にない項目は、書かなければ none にする
  let info = (event-title: none, time: none, title-graphic: none) + self.info + args.named()
  // touying は、extra を書かないと空の辞書を入れる。辞書のときは指定なしとみなす
  if type(info.extra) == dictionary { info.extra = none }

  // 上の1行
  let date = if info.date == none { () } else if type(info.date) == datetime {
    let format = self.store.date-format
    (if type(format) == array { format } else { (format,) }).map(pattern => display-date(info.date, pattern: pattern))
  } else { (info.date,) }
  let corner = ((info.event-title,) + date + (info.time,)).filter(it => it != none)
  let extra-cell = if info.extra != none {
    let label = box(fill: self.colors.primary-3, inset: (x: text-space(2), y: text-space(1)), radius: design.radius, info.extra)
    utils.fit-to-width(grow: false, 100%, text(..step("extra"), ..design.em-box, fill: self.colors.primary-11, label))
  }
  let corner-cell = if corner.len() > 0 {
    text(..step("date"), ..design.em-box, fill: self.colors.neutral-11, corner.join(h(text-space(3))))
  }
  let top-row = grid(columns: (1fr, auto), column-gutter: text-space(5), align: (left + bottom, right + bottom), extra-cell, corner-cell)

  // タイトルから下
  let rest = {
    // ロゴを所属の行の下端にそろえる
    set std.align(bottom)
    block({
      set par(leading: design.line-gap(design.sizes.title-slide.title))
      text(..step("title"), weight: "bold", info.title)
    })
    if info.subtitle != none { block(above: text-space(2), text(..step("subtitle"), info.subtitle)) }
    block(above: text-space(5), below: text-space(5), line(length: 100%, stroke: design.rule-width + self.colors.neutral-7))
    components.left-and-right(
      {
        if info.author != none { block(text(..step("author"), weight: "medium", info.author)) }
        let affiliation = (info.institution, info.contact).filter(it => it != none)
        if affiliation.len() > 0 { block(above: text-space(3), text(..step("institution"), affiliation.join(h(text-space(3))))) }
      },
      box(height: design.font-size(base, design.sizes.title-slide.author), utils.call-or-display(self, info.logo)),
    )
  }

  // 上の1行は、空でも日付1行の高さを取っておく
  let date-size = design.font-size(base, design.sizes.title-slide.date)
  touying-slide(self: self, block(height: 100%, grid(
    rows: (date-size, 1fr, auto),
    row-gutter: (space(1), space(5)),
    top-row,
    pad(x: space(8), std.align(bottom, info.title-graphic)),
    pad(x: space(8), rest),
  )))
})

/// セクションの始まりのスライド。`= 見出し` ごとに touying が作る。`config-common(new-section-slide-fn: none)` で作らないようにできる
///
/// - config (dictionary): このスライドだけの設定
/// - level (int): 見出しのレベル
/// - numbered (bool): 見出しに番号を付けるか
/// - body (none, content): 見出しの下に表示するもの。`config-common(receive-body-for-new-section-slide-fn: true)` にすると、`= 見出し` の下に書いた中身が入る
#let new-section-slide(config: (:), level: 1, numbered: true, body) = touying-slide-wrapper(self => {
  self = _prepare(self, config, _bare-page)
  let base = self.store.font-size
  let text-space = design.text-space
  let slide-body = {
    set std.align(horizon)
    show: pad.with(x: design.section-indent)
    stack(
      spacing: text-space(5),
      text(..design.text-step(design.sizes.section, base: base), utils.display-current-heading(level: level, numbered: numbered)),
      components.progress-bar(height: design.bar-width, self.colors.primary-10, self.colors.primary-4),
    )
    if body != none { block(above: text-space(5), text(fill: self.colors.neutral-11, body)) }
  }
  touying-slide(self: self, slide-body)
})

/// 1つのことを大きく見せるスライド
///
/// - config (dictionary): このスライドだけの設定
/// - align (alignment): 中身の揃え
/// - body (content): 大きく見せる中身
#let focus-slide(config: (:), align: horizon + center, body) = touying-slide-wrapper(self => {
  self = _prepare(self, config, config-common(freeze-slide-counter: true), _bare-page, config-page(fill: self.colors.primary-10))
  let base = self.store.font-size
  let setting(body) = {
    set text(..design.text-step(design.sizes.focus, base: base), weight: "bold", fill: self.colors.primary-contrast)
    set par(leading: design.line-gap(design.sizes.focus))
    show: std.align.with(align)
    body
  }
  touying-slide(self: self, setting: setting, body)
})

/// 発表者メモの画面。並べ方は touying-notes に任せて、ヘッダと色を決める
#let notes(self: none, ..args) = touying-notes(
  self: self,
  header: self => pad(x: design.space(8), y: design.space(3), text(fill: self.colors.neutral-12, utils.display-current-heading(depth: self.slide-level))),
  header-fill: self.colors.surface-4,
  fill: self.colors.surface-2,
  ..args,
)
