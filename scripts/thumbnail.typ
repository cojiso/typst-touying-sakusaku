// Title slide for thumbnail.webp, the image shown in the Typst Universe template gallery. The images live in template/, so compile with the repository root as --root (see gen-assets.sh).
#import "@preview/touying-sakusaku:0.2.0": *

#show: sakusaku-theme.with(
  config-info(
    title: [
      A crisp, modern slide theme.\
      すっきりとしてモダンなデザイン。\
      和文もきれいに組めます。\
    ],
    author: [Author name],
    institution: [Affiliation],
    event-title: [Conference name],
    date: datetime.today(),
    title-graphic: image("../template/images/sample-gradient.webp", width: 100%, height: 100%),
    logo: image("../template/images/logo.svg"),
  ),
)

#title-slide()
