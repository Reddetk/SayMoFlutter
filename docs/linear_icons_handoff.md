# Linear icon atom — 2026-10-02

Source: user-supplied Button-Group.svg (692 bytes) and previous auto-converter
layout. User attributes the artwork to iOS Design Kit Linear; the exact kit,
author and licensing cannot be verified from this SVG. Original path geometry
is used instead of substituting Material icons or claiming SF Symbols.

One AppIcon atom, three drawing variants: menu, close, chevronLeft.
These are icon identities, NOT default/hover/pressed states. The SVG contains
four paths: one menu, two cross diagonals, one chevron. Purple set border and
84x208 presentation frame are removed. Path data, stroke width3 and cap/join
attributes are retained verbatim under translated cropping groups.

Measured local frames: menu44x44, close44x44, chevron42x44. Chevron frame width
comes from the previous padding H15 plus a 12-wide contour; its 44 height is
V10 plus 24. These measured values are not Figma Variables. The 35 radius from
the empty close wrapper has no visible fill/stroke in the SVG and is not used
as an interactive hit target. No padding15/10 is added twice to the cropped SVG.

AppIconTokens centralizes frame measurements. Rendering size is frame height;
width, contours and baked stroke scale uniformly. Semantic color tones use
FigmaTokens via ColorFilter, with black as the source SVG mask. Other tones are
reuse options, not newly discovered design states. No arbitrary color override.
A missing semanticsLabel means decorative; labelled icons announce the label.
AppIcon has no onPressed, hover, focus, validation or business state. A clickable
button+icon composition will be separate and receive AppIcon from outside.
ChevronLeft remains physically left; RTL/back-navigation behavior is not guessed.

Existing assets/icons/ registration and flutter_svg dependency are reused.
No page or navigation is wired up by this commit. Future exports reuse AppIcon
unless they add truly different artwork; existing states are not duplicated.

Python verified SVG parsing and preservation of all four original paths and
stroke attributes. Flutter tests added for assets, ratios, tint and semantics.
Flutter/Dart SDKs are absent; analyze/tests/build have NOT been run here.
