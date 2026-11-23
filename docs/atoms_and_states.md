# Atom variants and states

Target: Reddetk/SayMoFlutter, main at 6b8b9c0, audited 2026-10-02.
This change does not modify Figma. Fresh Figma reads hit rate limits twice;
component inventory below is from previous successful Page 2 reads, not a
fresh claim about the current file. New Input/icon geometry is deferred.

Current Flutter atoms before this change: AppButton and AppLogo. AppTheme,
FigmaTokens, AppTypography are foundations, not widgets. LaunchActions is a
molecule and LaunchScreen is a screen. This change adds AppText.

Previously observed Page 2 families:
- Buttons: Primary, Secondary, Inverse, Inverse/Launch, Text, Settings, Help,
  Lightbulb, Attach, Screen Switcher, Active Lesson, Completed Lesson, Locked
  Lesson, Botton Group/Cirkled, Button Group. Do not interpret these as 15
  independent Flutter atoms. Icon+button compositions are molecules; group
  names alone do not prove composition. Children need live verification.
  Lesson status and switcher selection are business state/composition.
- Inputs: Default, Email, Password, Code, Settings. They are not implemented
  in Flutter yet. Their current variant/state matrices need live Figma reads.
- Icons/Settings, icon/paper_plane, Loading, Payment State.
- Popup/Default, Popup/Buttons, Popup/Tutorial, Popup/Arrow and subscription
  cards are compositions, not candidates for one giant atomic button enum.

Policies enforced in code:
- Appearance uses AppButtonVariant: primary/secondary/inverse/text only.
- No hover/disabled/loading values in the appearance enum.
- Flutter WidgetState supplies pointer and keyboard interaction; no fake
  state string is exposed in AppButton's application API.
- Explicit isLoading wins presentation precedence because TextButton reports
  disabled when onPressed is null while busy. Then disabled > pressed > hovered
  > idle. Focus is an orthogonal outline, suppressed while disabled/loading.
- Both disabled and loading block activation. Null onPressed disables.
- Pressed deliberately reuses hover colors; focus ring, disabled/loading
  rendering and 150ms timing are implementation decisions, not Figma claims.
- selected, locked, completed and input validation error are domain/validation
  axes, not aliases for a momentary press. Generic AppButton does not style them.
- AppButton.inverseLaunch is a named inverse/no-shadow preset. Existing
  inverse+showShadow:false remains compatible until call sites are migrated.
- Full width needs a bounded parent. Labels are single-line since frame
  227:1974 (the design puts 258 px of text in a 254 px content box): a wrapped
  label would break the exported 56 px height, so the text overflows instead of
  wrapping. No fixed maximum height.
- Button contains no fixed domain SVG icon; icon/button compositions belong in
  molecules. Current spinner is an intrinsic busy indicator, not a domain icon.
- AppText exposes seven typography roles and four semantic tones. No fontSize,
  radius or arbitrary TextStyle override. It inherits system text scaling and
  does not truncate unless the caller supplies maxLines/overflow.
- Colors come from FigmaTokens; spacing/radii/control dimensions from existing
  token classes. Typography numeric values now reference FigmaTokens; the
  measured Launch 22.4 line height is explicitly separate from Variables.

Next Figma-gated atoms: input field primitive, exported SVG icon primitive and
icon-button control. Specialized email/password/code fields are composed from
those primitives; do not invent their current variants from old screenshots.

Validation: Python checks the 32 policy combinations and export token names.
New Dart tests cover precedence, busy activation, launch shadow and text roles.
Flutter/Dart SDKs are absent here; analyze and tests have NOT been executed.
Font runtime fetching/offline limitations from the previous audit still apply.

## 2026-11-23 — Auth / Sign In (frame 227:1974)

First screen beyond Launch, and the first molecules. Every value below comes
from snapshot node 227:1974, not from screenshots.

- `AppTextField` corrected to the frame: height 54 (`AppControlSize.inputHeight`),
  padding 15/30 (`AppControlSize.inputPaddingH` / `inputPaddingV`), text and hint
  use the button role (Inter 18/24, letter-spacing 0.2), hint colour
  `colorTextSecondary`, value colour `colorTextPrimary`. New `suffix` slot: a
  trailing control drawn at its own 24x24 size at the padding edge.
- `AppButton` labels are single-line (see the policy note above): the exported
  frame puts 258 px of text in the button, and wrapping would break the 56 px
  height.
- `AppText` gained `softWrap` passthrough so the wordmark can be held on one
  line without inventing a style.
- Molecule `AuthIntro`: wordmark `SAY   MO.` (h1, 64/72) + 64 gap + title (h2).
- Molecule `SignInForm`: 290 wide, two 54-high fields with 32 between them; the
  "Забыли пароль?" link is a text line (24 high) aligned to the form's right
  edge and 20 below the password field; 96 to the buttons; 32 between them. The
  password visibility toggle is a semantics button at 24x24.
- Screen `SignInScreen`: frame 390x844, gradient `colorBackgroundPrimary` →
  `colorBackgroundSurface` with stops 0.471/1, content 318 wide at top 94, back
  chevron 42x44 at 34/32, scrollable so 2x text does not overflow.
- `main.dart` wires Launch `Вход` → `SignInScreen` through `Navigator.push`;
  buttons disable themselves when a handler is absent (atom policy), so the app
  passes real callbacks.

Known gaps, recorded instead of drawn:

- The wordmark's vector mark (`Exclude`, 446:5597) has no path data in the
  snapshot and is not exported; the header renders characters only.
- `visibility_off` has no SVG in `assets/icons`; the toggle uses Material's
  `Icons.visibility_off` / `Icons.visibility` at the exported 24x24 frame until
  that export exists.
- Line-height drift against the frame boxes: wordmark 72 vs 67, title 40 vs 31,
  link 24 vs 31 (+14 px total). The Figma boxes are smaller than the text roles
  they contain; mimicking them would break the typography contract.

