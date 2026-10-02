# Input/Default: handwritten atom from a supplied style reference

Source: user-provided auto-converter snippet, 2026-10-02. No Figma MCP call.
Target: SayMoFlutter; existing atoms checked at main 7e056cf.

Decomposition: one new AppTextField atom with idle and focused rendering.
The outer 660x95 purple #9747FF frame, radius 5 and Positioned coordinates
are the presentation of two examples, not application UI. They are excluded.
Width 290 is a reference measurement, not a fixed size in the reusable atom.
The row has one child; its gap 12 has no effect until another child is present.
No empty text, example Stack or faux input Container is copied into the app.

Matched values: white -> colorBackgroundSurfaceRaised; focus green ->
colorBorderFocus; padding H32/V16 -> spacing7/spacing4; radius16 -> radiusMd;
focus stroke2 -> existing AppStroke.input. Focus stroke is centered as supplied.
Decoration and Padding are separate so focus does not consume content space.
Actual typing, selection, caret, input methods and keyboard focus use TextField.

The empty TextSpan does not specify family, size, weight or line height.
Existing Body (16/24) is explicitly an implementation default, not a claim
about the supplied component's typography. Minimum height 56 is derived from
that role plus padding; actual height can grow with system text scaling.
TextAlign.start follows the row's start placement; the empty TextSpan's center
alignment cannot determine the alignment of future editable content.

States are native idle/focus, not a new enum with a fake 'Active' parameter.
No hover/error/selected/loading visual style is invented. enabled/readOnly
are TextField behavior flags; disabled retains the supplied idle palette.
Obscuring and keyboard type configure a primitive, not new domain variants.
Controller and external FocusNode belong to the caller. An internally created
FocusNode is disposed by the atom. Full forms, labels, validation messages,
password visibility toggles and icon composition belong outside this atom.

For each future export: check existing atoms; reuse matching primitives;
add only genuinely distinct styling/behavior axes; do not duplicate already
implemented states. Record absent design information rather than invent it.

Added tests: token geometry, focus/no layout shift, real typing, behavior flags,
external FocusNode replacement and large text in a narrow parent.
Flutter/Dart SDKs are unavailable here: analyze/tests/build have NOT been run.
After pull: dart format lib test; flutter analyze; flutter test.
