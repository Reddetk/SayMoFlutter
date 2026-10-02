# SayMo design audit — 2026-10-02

Coverage: all 77 variables in the supplied Mode 1 exports: 15 dimensions,
19 typography values, 43 colors (10 primitives and 33 aliases). All IDs are
unique; all aliases resolve. FigmaTokens exposes each as a named constant.
Other modes/collections are not claimed. Existing AppTypography values match
this export; runtime Inter/Onest resolution is applied by AppTheme.

Corrections: green300 #AAC2AC; spacing 20/96/128/256; radii 4/16/20/9999.
Measured geometry and existing derived convenience values are kept separate.

Launch source: Figma 227:1922, version 2405765569926770769. Logo SVG reconstructed
from the five visible vector fill paths and relative transforms in 649:1370;
hidden shadows excluded. No generic bird icon or network image URL is used.
Description uses Inter Medium character overrides, 16/22.4. Buttons are 287x56
with a 24 gap; the Launch inverse button has no shadow. Layout uses a 390-wide
content column with scrolling for smaller screens and enlarged text. Subpixel
centering/text metrics can differ; no pixel-perfect/golden claim is made.

Pressed uses hover colors; focus border, disabled/loading behavior and text-button
geometry are implementation choices, not additional Figma-defined states.
Auth/trial destinations are not implemented: callbacks are injectable; default
app taps show an explicit pending-screen notice, not a fake navigation flow.
Splash animation is outside this static-screen commit.

Fonts use google_fonts runtime fetching, not bundled assets. Cold-start offline
fonts are not guaranteed. Android release runtime fetching needs INTERNET
permission; this commit does not modify platform manifests.

Python verified JSON parsing, all 77 source variables, aliases and SVG structure.
Flutter/Dart SDKs are absent: analyze/tests/build have NOT been run here.
After pull: flutter pub get; dart format lib test; flutter analyze; flutter test;
flutter run -d chrome. Tests bypass network font loading and do not verify glyphs.
