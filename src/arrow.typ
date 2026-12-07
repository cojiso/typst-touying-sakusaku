// 先が太くなる矢印。Typst の線（stroke）は太さを変えられないため、中心線の左右の2本の曲線で囲んだ形を塗りつぶす。touying-fn-wrapper-raw で self を受け取る
#import "@preview/touying:0.8.0": touying-fn-wrapper-raw
#import "@preview/tiptoe:0.4.0"
#import "design.typ"

// 3点の曲線 (c1, cm, c3) の左右に、縁になる3点の曲線を1本ずつ作る（matplotlib の make_wedged_bezier2 と同じ作り方）
// 太さは width に倍率を掛けて決める：始点で w1、真ん中で wm、終点で w2。点は pt の数で受け取って、左右それぞれ (始点, 曲がり具合の点, 終点) を返す
#let _wedged-bezier2(c1, cm, c3, width, w1: 1, wm: 0.5, w2: 0) = {
  let unit(a, b) = { let v = (b.at(0) - a.at(0), b.at(1) - a.at(1)); let l = calc.norm(..v); v.map(x => x / l) }
  // 点 p を、向き t に直角な方向へ w だけずらす
  let normal(p, t, w) = (p.at(0) - t.at(1) * w, p.at(1) + t.at(0) * w)
  // 曲線の真ん中（t = 0.5）の点。そこでの向きは始点から終点への向きと同じ
  let c123 = range(2).map(i => (c1.at(i) + 2 * cm.at(i) + c3.at(i)) / 4)
  let (t1, t123, t2) = (unit(c1, cm), unit(c1, c3), unit(cm, c3))
  (1, -1).map(s => {
    let (p1, p123, p3) = (normal(c1, t1, s * width * w1 / 2), normal(c123, t123, s * width * wm / 2), normal(c3, t2, s * width * w2 / 2))
    // ずらした真ん中の点を t = 0.5で通るように、曲がり具合の点を逆算する
    (p1, range(2).map(i => 2 * p123.at(i) - (p1.at(i) + p3.at(i)) / 2), p3)
  })
}

#let _taper-arrow(self: none, width: design.arrow.width, w1: 0, wm: auto, w2: 1, tip: tiptoe.triangle.with(length: design.arrow.tip-length, width: design.arrow.tip-width), toe: none, fill: auto, move, segment) = context {
  let fill = if fill == auto { self.colors.primary-10 } else { fill }
  set place(top + left)
  let pt(l) = (0% + l).length.to-absolute() / 1pt
  let (c1, c3) = (move.start, segment.end).map(p => p.map(pt))
  // 直線のときは、曲がり具合の点を始点と終点の中点に置く
  let cm = if segment.func() == curve.quad { segment.control.map(pt) } else { range(2).map(i => (c1.at(i) + c3.at(i)) / 2) }
  let w = pt(width)
  let wm = if wm == auto { (w1 + w2) / 2 } else { wm }
  // 端 c に矢じり kind を付けて、(胴の端, 矢じり) を返す。胴は矢じりの長さだけ手前で止めて、継ぎ目が透けないよう、付け根の太さの1割だけ矢じりの下にもぐらせる
  let cap(c, from, kind, thick) = {
    if kind == none { return (c, none) }
    let v = (c.at(0) - from.at(0), c.at(1) - from.at(1))
    let t = v.map(x => x / calc.norm(..v))
    let m = kind(line: stroke(paint: fill, thickness: thick * 1pt))
    let back = pt(m.end) - thick * 0.1
    (range(2).map(i => c.at(i) - t.at(i) * back), place(dx: c.at(0) * 1pt, dy: c.at(1) * 1pt, rotate(calc.atan2(..t), m.mark, reflow: false)))
  }
  let (base, head) = cap(c3, cm, tip, w * w2)
  let (start, tail) = cap(c1, cm, toe, w * w1)
  let (l, r) = _wedged-bezier2(start, cm, base, w, w1: w1, wm: wm, w2: w2).map(side => side.map(p => p.map(x => x * 1pt)))
  place(curve(fill: fill, curve.move(l.at(0)), curve.quad(l.at(1), l.at(2)), curve.line(r.at(2)), curve.quad(r.at(1), r.at(0)), curve.close(mode: "straight")))
  head
  tail
}

/// 先が太くなる矢印。中心線は tiptoe.curve と同じく、curve.move（始点）に続けて、弧なら curve.quad、直線なら curve.line で書く。終点が矢じりの先になる
///
/// ```typst
/// #taper-arrow(curve.move((0em, 2em)), curve.quad((2em, 0em), (4em, 2em)))
/// ```
///
/// - width (length): 太さの基準
/// - w1 (int, float): 始点の太さ。width に対する倍率
/// - wm (auto, int, float): 真ん中の太さ。width に対する倍率。auto なら w1 と w2 の平均で、根元から先へ一定の割合で太くなる
/// - w2 (int, float): 矢じりの付け根の太さ。width に対する倍率
/// - tip (none, function): 先の矢じり。tiptoe の矢じり（triangle、stealth、straight など）をそのまま使う。割合で書いた大きさは、矢じりの付け根の太さ（width × w2）に対する倍率になる
/// - toe (none, function): 根元の矢じり。割合で書いた大きさは、根元の太さ（width × w1）に対する倍率になる
/// - fill (auto, color): 塗りの色。auto なら primary のステップ10
/// - move (content): 中心線の始点。curve.move で書く
/// - segment (content): 中心線の残り。curve.quad か curve.line で書く
#let taper-arrow(width: design.arrow.width, w1: 0, wm: auto, w2: 1, tip: tiptoe.triangle.with(length: design.arrow.tip-length, width: design.arrow.tip-width), toe: none, fill: auto, move, segment) = touying-fn-wrapper-raw(
  _taper-arrow.with(width: width, w1: w1, wm: wm, w2: w2, tip: tip, toe: toe, fill: fill),
  move,
  segment,
)
