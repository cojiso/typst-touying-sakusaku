#import "@preview/touying-sakusaku:0.2.0": *

// Uncomment for Japanese: dates and figure labels follow this language
// #set text(lang: "ja", region: "JP")

#show: sakusaku-theme.with(
  colors: sakusaku-colors(
    // Radix color names
    primary: "blue",
    secondary: "amber",
  ),
  config-info(
    title: [
      Crisp, modern slides.\
      A descriptive title that previews\
      what the talk covers, and how.
    ],
    author: [Author name],
    institution: [Affiliation],
    event-title: [Conference name],
    date: datetime.today(),
    title-graphic: framed(image("images/sample-gradient.webp", width: 100%, height: 100%)),
    logo: image("images/logo.svg"),
  ),
)

#title-slide()

= Section heading

== Question this slide answers
#message[Assertion: the answer in one full sentence]
#grid(
  columns: (1fr,) * 2, column-gutter: 1em
)[
  #figure(
    framed(image("images/sample-gradient.webp", height: 55%)),
    caption: [Figure title],
  )
][
  - Supporting evidence
    - Reasoning, data, examples
]
Give each paragraph one idea. Open with a topic sentence that states it, and back it up with supporting sentences that give evidence and examples.

#focus-slide[
  A crisp, modern slide theme.
]
