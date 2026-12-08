# touying-sakusaku

English | [日本語](https://github.com/cojiso/typst-touying-sakusaku/blob/v0.2.0/README.ja.md)

A crisp, modern slide theme for [Touying](https://touying-typ.github.io/) ([Typst](https://typst.app)). See [showcase.pdf](assets/showcase.pdf) for slide examples.

- One message per slide
- Harmonious type and spacing scale
- Clean Japanese typesetting
- Color palettes selectable by [Radix](https://www.radix-ui.com/colors) color names
- Works with [Quarto](https://quarto.org) `.qmd` export ([quarto-touying-typst](https://github.com/kazuyanagimoto/quarto-touying-typst))

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo/sakusaku-logo-color-dark.svg">
  <img src="assets/logo/sakusaku-logo-color.svg" alt="Sakusaku logo" height="40">
</picture>

[![Preview of title, content, code, and image grid slides](assets/preview.webp)](assets/showcase.pdf)

## Getting started

### Start from the template

Run the following command to create a new project from the template (including two slide files and assets). You can also create a project from the template gallery in the [Typst web app](https://typst.app).

```sh
typst init @preview/touying-sakusaku:0.2.0
```

- [`main.typ`](template/main.typ) ([PDF](assets/main.pdf)): Starter slides ready to edit.
- [`showcase.typ`](template/showcase.typ) ([PDF](assets/showcase.pdf)): Examples of components and diagrams to copy into `main.typ`.

### Add to an existing document

```typst
#import "@preview/touying-sakusaku:0.2.0": *

// Uncomment for Japanese
// #set text(lang: "ja", region: "JP")
#show: sakusaku-theme.with(
  config-info(
    title: [Presentation Title],
    author: [Author Name],
  ),
)

#title-slide()

== Slide Title
#message[Slide message]
- Supporting evidence and examples
```

## Configuration

### Theme options

Pass these options to `#show: sakusaku-theme.with(..)`.

| Parameter | Default | Description |
| --- | --- | --- |
| `aspect-ratio` | `"16-9"` | Slide aspect ratio: `"16-9"` or `"4-3"` |
| `font` | `"Noto Sans JP"` | Body font |
| `code-font` | `"DejaVu Sans Mono"` | Monospace font for code |
| `font-size` | `20pt` | Base body font size; heading sizes and line spacing scale from this |
| `colors` | `sakusaku-colors()` | Color palette; see [Colors](#colors) |
| `date-format` | `("y.MM.dd", "EEE")` | Date format on the title slide, using [datify](https://typst.app/universe/package/datify) format strings |
| `header` | Slide title | Left header |
| `header-right` | Slide number (`n / m`) | Right header |
| `footer` | `none` | Left footer |
| `footer-right` | `logo` from `config-info` | Right footer |

### Title slide options

Pass these fields to `config-info(..)`. In addition to [Touying's standard](https://touying-typ.github.io/docs/reference/configs/config-info) `title`, `subtitle`, `author`, `institution`, and `logo`, the following fields are supported:

| Field | Description |
| --- | --- |
| `event-title` | Event name (e.g. conference or workshop) shown alongside the date in the top right |
| `time` | Time shown after the date in the top right |
| `title-graphic` | Image displayed above the presentation title |
| `extra` | Small supplementary note shown in the top left |
| `date` | Date; `datetime` values are formatted according to `date-format` |

## Elements

### Slides

| Function | Description |
| --- | --- |
| `title-slide` | Title slide populated from `config-info` |
| `slide` | Standard content slide (equivalent to `== Title`) |
| `new-section-slide` | Section divider slide (equivalent to `= Heading`) |
| `focus-slide` | Emphasis slide highlighting a single statement |

### Slide components

| Component | Description |
| --- | --- |
| `message` | Key takeaway of the slide — a single sentence answering the heading's question |
| `card` | Framed content block stacking an `eyebrow` label, heading, and description vertically |
| `badge` | Small bold badge on a solid colored background |
| `framed` | Rounded frame with a light border |
| `callout` | Callout box for notes and warnings |
| `taper-arrow` | Tapered arrow with arrowheads powered by [tiptoe](https://typst.app/universe/package/tiptoe) |

## Colors

### Color palettes

Color palettes based on [Radix Colors](https://www.radix-ui.com/colors) (12 steps each) are built in. Select colors by name with `sakusaku-colors(..)` and pass them to the theme's `colors` option. You can also reuse the same palette in your own diagrams.

```typst
#let colors = sakusaku-colors(primary: "jade")
#show: sakusaku-theme.with(colors: colors)

#rect(fill: colors.primary-10)
```

### Color roles

Configure four color roles by passing either a Radix color name (such as `"blue"` or `"jade"`) or a custom 12-color array.

| Role | Purpose | Default |
| --- | --- | --- |
| `primary` | Main accent color | `"blue"` |
| `secondary` | Secondary accent color | `"amber"` |
| `neutral` | Gray scale for text and lines | `"slate"` |
| `surface` | Background color for slides and cards | `"gray"` |

Code syntax highlighting uses Quarto's `arrow-light` theme (`arrow-dark` in dark mode). Pass a theme to `code-theme` in `sakusaku-colors(..)` to use another tmTheme.

## License

This package is licensed under the MIT License ([`LICENSE`](LICENSE)).

The template files in `template/` are licensed under MIT No Attribution (MIT-0, [`LICENSE-MIT-0`](LICENSE-MIT-0)).

- Color palette data (`src/radix.typ`) is derived from [Radix Colors](https://github.com/radix-ui/colors) (MIT License, Copyright (c) 2021 Radix). See [`src/LICENSE-radix.md`](src/LICENSE-radix.md) for the license text.
- Code highlighting themes (`src/code-theme/`) are TextMate conversions of `arrow-light` and `arrow-dark` from [Quarto](https://github.com/quarto-dev/quarto-cli) (MIT License, Copyright (c) 2020-2024 Posit Software, PBC). See [`src/code-theme/LICENSE-quarto.md`](src/code-theme/LICENSE-quarto.md) for the license text.
- Dependencies: [touying](https://typst.app/universe/package/touying), [datify](https://typst.app/universe/package/datify), [tiptoe](https://typst.app/universe/package/tiptoe)
- [Noto Sans JP](https://fonts.google.com/noto/specimen/Noto+Sans+JP) (SIL Open Font License 1.1) is the default font. It is not bundled and can be installed from Google Fonts.
