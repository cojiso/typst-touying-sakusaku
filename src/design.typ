// 見た目を決める値（デザイントークン）。色、フォント、文字の大きさ、行送り、余白、部品の形の数値はこのファイルにまとめて、src/ のほかのファイルから使う
// src/ のほかのファイルに直接書いてよい数値は、スケールのどの値を使うかを示す数（primary-10 の10、space(5) の5など）だけ。スケールにない数値はこのファイルで名前を付ける
#import "radix.typ"

// --- 色 ---

#let _touying-names = (
  // (touying の色の名前, Radix のステップ)
  ("-lightest", 2),
  ("-lighter", 4),
  ("-light", 7),
  ("", 9),
  ("-dark", 10),
  ("-darker", 11),
  ("-darkest", 12),
)

// Radix が、ステップ9と10の地の上には暗い文字を使うと決めている色
#let _bright = ("amber", "lime", "mint", "sky", "yellow")

// Radix の色名か12色の配列を受け取って、12色の配列にする
#let _scale(value, palette) = {
  if type(value) == str {
    assert(value in palette, message: "sakusaku: unknown Radix color \"" + value + "\". Choose one of: " + palette.keys().join(", ") + ".")
    return palette.at(value)
  }
  assert(
    type(value) == array and value.len() == 12 and value.all(c => type(c) == color),
    message: "sakusaku: a color scale must be a Radix color name such as \"blue\", or an array of 12 colors.",
  )
  value
}

// tmTheme（plist の XML）の要素を、Typst の辞書や配列や文字に直す
#let _plist(e) = {
  let items = e.children.filter(c => type(c) == dictionary)
  if e.tag == "dict" {
    let out = (:)
    for i in range(0, items.len() - 1, step: 2) {
      out.insert(items.at(i).children.join(default: ""), _plist(items.at(i + 1)))
    }
    out
  } else if e.tag == "array" {
    items.map(_plist)
  } else {
    e.children.filter(c => type(c) == str).join(default: "")
  }
}

// tmTheme の、scope のない全体の設定から、既定の字の色（foreground）と背景の色（background）を取り出す。tmTheme にある色だけを入れて返す
#let _tm-base(theme) = {
  let plist = xml(theme).find(e => type(e) == dictionary and e.tag == "plist")
  let top = _plist(plist.children.find(c => type(c) == dictionary))
  let base = top.at("settings", default: ()).filter(s => "scope" not in s).at(0, default: (:))
  let settings = base.at("settings", default: (:))
  let out = (:)
  for key in ("foreground", "background") {
    if key in settings { out.insert(key, rgb(settings.at(key))) }
  }
  out
}

/// 配色を作る。テーマの colors に渡す。primary、secondary、neutral、surface のそれぞれで、Radix のステップ1〜12の色を `primary-1` 〜 `primary-12` のような名前で使える。primary、secondary、neutral では、touying の色の名前（`primary`、`primary-light` など）も使える。primary と secondary では、ステップ9と10の地の上に置く文字の色も `primary-contrast` のような名前で使える。ふつうの文字の色は `text`
///
/// Radix のステップの役割：1〜2は背景、3〜5は部品の地、6〜8は線、9〜10は塗りつぶし、11〜12は文字。sakusaku は、塗りつぶし（箇条書きの印、札、カードの枠、矢印、focus-slide の地）にステップ10、強調の文字にステップ11を使う
///
/// コードの色も、`code-theme`（語ごとの色の tmTheme）、`code-text`（既定の字の色）、`code-background`（背景の色）の名前で使える。`code-text` と `code-background` は tmTheme から取り出す。tmTheme にないときは `text` と surface のステップ3にする
///
/// - primary (str, array): 主に使う色。Radix の色名（"blue" など）か12色の配列
/// - secondary (str, array): 2番目の色
/// - neutral (str, array): 文字や線に使うグレー
/// - surface (str, array): ページやカードなどの地に使うグレー
/// - dark (bool): 暗い背景用の色を使うか
/// - code-theme (auto, bytes): コードの色付けの tmTheme。`read("my.tmTheme", encoding: none)` のように読んで渡す。auto なら Quarto の色付け（arrow-light、dark なら arrow-dark）
/// -> dictionary
#let colors(primary: "blue", secondary: "amber", neutral: "slate", surface: "gray", dark: false, code-theme: auto) = {
  let palette = if dark { radix.dark } else { radix.light }
  let out = (:)
  for (family, value) in (primary: primary, secondary: secondary, neutral: neutral, surface: surface) {
    let scale = _scale(value, palette)
    for (i, c) in scale.enumerate() {
      out.insert(family + "-" + str(i + 1), c)
    }
    if family != "surface" {
      for (suffix, step) in _touying-names {
        out.insert(family + suffix, scale.at(step - 1))
      }
    }
    if family in ("primary", "secondary") {
      // 明るい色ではその色のステップ12にする。暗い背景用のステップ12は明るいため、明るい背景用のものを使う
      out.insert(family + "-contrast", if value in _bright { radix.light.at(value).at(11) } else { white })
    }
  }
  // 文字の色
  out.insert("text", color.mix(out.neutral-11, out.neutral-12, space: oklab))
  // コードの色。既定は Quarto の既定の色付け（arrow-light と arrow-dark）を tmTheme にしたもの
  if code-theme == auto {
    code-theme = read(if dark { "code-theme/arrow-dark.tmTheme" } else { "code-theme/arrow-light.tmTheme" }, encoding: none)
  }
  assert(type(code-theme) == bytes, message: "sakusaku: code-theme must be the bytes of a tmTheme file, such as read(\"my.tmTheme\", encoding: none).")
  // Typst は tmTheme の既定の字の色と背景の色を使わないため、取り出して別に入れる
  let base = _tm-base(code-theme)
  out.insert("code-theme", code-theme)
  out.insert("code-text", base.at("foreground", default: out.text))
  out.insert("code-background", base.at("background", default: out.surface-3))
  out
}

// --- フォント ---

/// 既定のフォント。https://fonts.google.com/noto/specimen/Noto+Sans+JP
#let font = "Noto Sans JP"

/// コードの既定のフォント。Typst に同梱されている。和文の字は、styles.init が `font` のフォントで補う
#let code-font = "DejaVu Sans Mono"

// --- 文字の大きさ ---

/// 既定のパラグラフの文字の大きさ。和文の字面（0.92em）を見込む角度が、パラグラフで16分角、箇条書きの1階層目で20分角を下回らないようにする。いちばん遠い席が画面の高さの8倍ある会場で、パラグラフは16.7分角、箇条書きの1階層目は20.9分角になる
#let font-base = 20pt

/// 文字の役目（パラグラフ、箇条書き、見出し、ヘッダなど）ごとの、文字の大きさのステップ。箇条書きは要点として大きく太くする。パラグラフは補足の説明として一回り小さくする
#let sizes = (
  // ページの枠
  header: 9,
  slide-number-total: 12,
  footer: 16,
  // スライドの中身
  paragraph: 10,
  list: (8, 9, 10), // 1階層目、2階層目、3階層目より深いところ
  heading-3: 7,
  heading-4: 8,
  caption: 11,
  bibliography: 11,
  // 特別なスライド
  title-slide: (
    title: 5,
    subtitle: 10,
    author: 6,
    institution: 9,
    date: 11,
    extra: 13,
  ),
  section: 8,
  focus: 5,
  // 部品
  message: 6,
  card: (
    eyebrow: 13,
    title: 8,
    body: 10,
  ),
  badge: 12,
)

// 文字サイズのステップの番号を確かめる。1以上の整数
#let _check-font-size-step(n) = assert(
  type(n) == int and n >= 1,
  message: "sakusaku: font size step must be a positive integer, got " + repr(n) + ".",
)

// ステップ8（箇条書きの1階層目）の大きさ。パラグラフはステップ sizes.paragraph のため、パラグラフの大きさ × sizes.paragraph / 8
#let _step8(base) = base * sizes.paragraph / 8

/// 文字の大きさのステップ n。ステップ8の大きさの8/n 倍（調和数列）。n が小さいほど大きくなる。n = sizes.paragraph でパラグラフの大きさそのものになる
///
/// - base (length): パラグラフの文字の大きさ
/// - n (int): ステップ。1以上の整数
/// -> length
#let font-size(base, n) = {
  _check-font-size-step(n)
  _step8(base) * 8 / n
}

// --- 文字の仮想ボディ ---

/// 和文の仮想ボディの中心の高さ。仮想ボディは、ベースラインを0とした高さで -0.12em から0.88em までの1em の箱で、その真ん中。字面の中心もほぼここに来る
#let face-center = 0.38em

/// `text` の上端と下端（top-edge と bottom-edge）を、和文の仮想ボディにそろえる設定。Typst は行の高さやアキを上端と下端から測るため、決めたアキがそのまま見える字と字の間になる。欧文のフォントが混ざっても上端と下端がそろうよう、フォントの値ではなく定数（-0.12em と0.88em）で決める
#let em-box = (top-edge: face-center + 0.5em, bottom-edge: face-center - 0.5em)

/// 中身（ロゴなど）を、まわりの文字の仮想ボディに収める。中の画像も仮想ボディの高さにそろえて、下端を仮想ボディの下端に合わせる。画像だけでも、アイコンと文字を並べても、文字だけでも同じ高さに収まる
///
/// - body (content): 収める中身
/// -> content
#let fit-em-box(body) = {
  show image: set image(height: 1em)
  show image: it => box(baseline: 0.5em - face-center, it)
  box(height: 1em, baseline: 0.5em - face-center, body)
}

/// ステップ n の `text` の設定。文字の上下の端を、和文の仮想ボディ（-0.12em から0.88em）にそろえる。行と行の間は `line-gap` で決める。上端と下端は em で決めるため、あとから `text(size: ..)` で大きさを変えても、一緒に動く
///
/// - n (int): ステップ。1以上の整数
/// - base (none, length): パラグラフの文字の大きさ。渡すと大きさを pt で決める。渡さないと、まわりの文字をステップ from の大きさとみなして、それに対する比で決める
/// - from (int): base を渡さないときの、まわりの文字のステップ。既定はパラグラフのステップ
/// -> dictionary
#let text-step(n, base: none, from: sizes.paragraph) = {
  _check-font-size-step(n)
  // ステップ from の文字に対するステップ n の文字の比は、8/n ÷ 8/from = from/n
  let size = if base == none { from / n * 1em } else { font-size(base, n) }
  (size: size, ..em-box)
}

// --- アキ ---

// アキに使ってよい、単位の倍数（フィボナッチ数）。近いものほど小さくして、離れたまとまりほど大きくする
#let _space-units = (1, 2, 3, 5, 8, 13, 21, 34)

/// 文字のアキの単位。まわりの文字の1/5（0.2em）で、文字の大きさと一緒に伸び縮みする
#let text-unit = 1em / 5

/// 文字まわりのアキ。文字のアキの単位（まわりの文字の0.2em）のフィボナッチ数倍だけを使う。行間、パラグラフや箇条書きの項目の間、字下げに使う
///
/// - k (int): 文字のアキの単位の何倍か。フィボナッチ数
/// -> length
#let text-space(k) = {
  assert(k in _space-units, message: "sakusaku: text-space must be a Fibonacci multiple of the unit (" + _space-units.map(str).join(", ") + "), got " + repr(k) + ".")
  text-unit * k
}

/// ステップ n の行間。ある行の仮想ボディの下端から、次の行の仮想ボディの上端までのアキで、`par(leading: ..)` に渡す。大きい字（ステップ1〜7）は文字のアキの単位の2倍、ほかは3倍
///
/// - n (int): ステップ。1以上の整数
/// -> length
#let line-gap(n) = {
  _check-font-size-step(n)
  text-space(if n <= 7 { 2 } else { 3 })
}

/// 配置のアキの単位。5pt。パラグラフの大きさを変えても変わらない（既定の大きさの箇条書きの1階層目の1/5）
#let layout-unit = font-size(font-base, 8) / 5

/// 配置のアキ。配置のアキの単位のフィボナッチ数倍だけを使う。5、10、15、25、40、65、105、170pt
///
/// ページの余白、ヘッダやフッタや部品の内側の余白に使う。パラグラフの大きさを変えても変わらないため、文字を大きくしても中身を置ける面積が減らない
///
/// - k (int): 配置のアキの単位の何倍か。フィボナッチ数
/// -> length
#let space(k) = {
  assert(k in _space-units, message: "sakusaku: space must be a Fibonacci multiple of the unit (" + _space-units.map(str).join(", ") + "), got " + repr(k) + ".")
  layout-unit * k
}

// --- 線と角丸 ---

/// 線の太さ。配置のアキの単位の1/5（1pt）
#let rule-width = layout-unit / 5

/// セクションの始まりのスライドの進捗バーの太さ。線の太さの3倍
#let bar-width = rule-width * 3

/// 角丸の半径。線の太さの2倍
#let radius = rule-width * 2

// --- 部品の形 ---

/// 箇条書きの印（丸）の半径。em で決めるため、文字が小さい階層では印も小さくなる。1階層目は少し大きくして目立たせる
#let marker-radius = (first: 0.18em, rest: 0.15em)

/// スライドの番号「n / m」の区切りの斜めの線の高さ。n の文字に対する割合
#let slash-height = 0.6em

/// セクションの始まりのスライドで、見出しと進捗バーを左右から寄せる幅（中身の幅に対する割合）
#let section-indent = 20%

/// 先が太くなる矢印（taper-arrow）の既定。太さは矢じりの付け根の太さで、矢じりの長さと幅はその太さに対する割合
#let arrow = (width: 0.7em, tip-length: 140%, tip-width: 260%)

