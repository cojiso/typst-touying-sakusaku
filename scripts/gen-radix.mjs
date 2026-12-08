// @radix-ui/colors の不透明な色から、src/radix.typ と、その許諾文の src/LICENSE-radix.md を生成する
// @radix-ui/colors を更新したら bun run gen:radix で生成し直す
import { readFileSync, writeFileSync } from 'node:fs'
import radix from '@radix-ui/colors'

const pkg = new URL('../node_modules/@radix-ui/colors/', import.meta.url)
const { version } = JSON.parse(readFileSync(new URL('package.json', pkg), 'utf8'))
const license = readFileSync(new URL('LICENSE', pkg), 'utf8')
const copyright = license.match(/^Copyright .*$/m)[0]

// 透明度つき（A）と P3 は使わない。明るい背景用（teal）と暗い背景用（tealDark）の不透明な色だけを残す
const light = Object.keys(radix).filter((name) => /^[a-z]+$/.test(name)).sort()
const dark = Object.keys(radix).filter((name) => /^[a-z]+Dark$/.test(name)).sort()

// ステップ1から12までの色を、Typst の rgb の配列にする
const steps = (name) => {
  const values = Object.values(radix[name])
  for (const value of values) {
    if (!/^#[0-9a-f]{6}$/.test(value)) throw new Error(`${name}: unexpected value ${value}`)
  }
  if (values.length !== 12) throw new Error(`${name}: expected 12 steps, got ${values.length}`)
  return `(${values.map((value) => `rgb("${value}")`).join(', ')})`
}

const dict = (names, toKey) => names.map((name) => `  ${toKey(name)}: ${steps(name)},`)

const lines = [
  `// このファイルは scripts/gen-radix.mjs が @radix-ui/colors v${version}から生成する。手で編集しない`,
  `// Radix Colors（https://github.com/radix-ui/colors）MIT License, ${copyright}`,
  '// 透明度つきと P3 は含めない。色ごとにステップ1から12までを並べて、配列の0番目がステップ1',
  '',
  '/// 明るい背景用の色',
  '#let light = (',
  ...dict(light, (name) => name),
  ')',
  '',
  '/// 暗い背景用の色',
  '#let dark = (',
  ...dict(dark, (name) => name.replace(/Dark$/, '')),
  ')',
  '',
]

writeFileSync(new URL('../src/radix.typ', import.meta.url), lines.join('\n'))

// MIT License は許諾文の全文を一緒に配ることを求めるため、src/radix.typ の隣に置く
const notice = `The color data in \`radix.typ\` is generated from the opaque scales of @radix-ui/colors v${version} (https://github.com/radix-ui/colors) by \`scripts/gen-radix.mjs\`. Radix Colors is released under the following license.\n\n`
writeFileSync(new URL('../src/LICENSE-radix.md', import.meta.url), notice + license.trimEnd() + '\n')
console.log(`wrote ${light.length} light and ${dark.length} dark scales from @radix-ui/colors v${version}`)
