# Tutorial group — layout review (6 screens, 1 preview, 3 molecules)

Read-only audit of `lib/features/tutorial/` and the molecules it composes
(`tutorial_popup`, `lesson_controls`, `lesson_map`) against
`design/figma/raw/*.json` and `docs/qa/parity.md`.

* Tree: `4d005df refactor(ds): settings header organism, asset registry, typed
  icons, motion pass`, worktree clean at audit time. Line numbers are from that
  commit.
* Viewport reference: 390x844, frame-local coordinates.
* Snapshot: every frame in this group lives in `saymo.page-page-2.json`
  (`531:1205`, `531:1295`, `509:756`, `509:860`, `509:911`, `485:6999`,
  `485:6878`, `485:7026`, `485:6974`); page 1 holds none of them. Nodes are
  flattened with absolute canvas coordinates, so every number below is
  `node.x - frame.x` unless it is a child offset, which is `node.x - parent.x`.
* `parity.md` rows 31-39 predate the hint/attach substitution
  (`docs/qa/icon-export-gap.md:27-32`): they list one node on `/trial/lesson-01`
  (`parity.md:33`) while the code renders back + bulb + paperclip. They are
  still the only native oracle for the two popup chevrons per screen, and those
  numbers match the frames to the pixel (26/653, 321/653 on submit; 56/412,
  293/400 on completion; 27/212, 322/212 on restart). Use them as render proof,
  not as a block inventory.

---

## 0. What the frames actually are

All eight frames are **auto-layout trees**; the screens are Stack-only.

| Frame | Header block | Content block | Overlays (frame-level siblings) |
|---|---|---|---|
| `531:1205` Lesson 01 | `531:1211` 470x143 @ -40,0; pad 32/64, VERTICAL gap 4 | `531:1208` 387x623 @ 1,147; pad 64/20/20/24, VERTICAL gap 10, primary CENTER | fade `531:1207` 391x46 @ -1,803; `531:1210` attach 67 @ 305,762 |
| `531:1295` Lesson 02 | same, @ -40,0 (`531:1301`) | `649:1407` 387x623 @ -1,146, same pad/gap | fade `531:1297`; attach `531:1300` |
| `509:756` Difficulty | — (bare back 42x44 @ 34,32) | `509:778` 320x413 @ 35,184; VERTICAL gap **128** → `509:777` 264x216 @ 28,197, VERTICAL gap **24** | none |
| `509:860` Creative + coach mark | `531:1355` 470x173 @ -40,0; pad 32/64, gap 4 → `531:1359` 342x61, gap 12 | `531:1345` 350x574 @ 20,193; VERTICAL gap **24** → `531:1346` (gap 16: intro 348x96, `531:1348` gap **12**: 3 images) + `531:1352` (gap 16: task 350x64, image 350x101) | dim `509:938` 406x844 @ -8,0; popup 319x208 @ 36,318; fade `509:868` |
| `509:911` Creative + CTA | same as 509:860 | `509:919` same body | CTA 246x56 @ 72,767; fade `531:1343` @ 0,802 |
| `485:6999` Submit | `531:1255` 470x143 @ -40,0 | `531:1253` 387x**1880** @ 1,147; pad 64/20/20/24 → text 343x**1888** @ 24,18 | dim `485:7009`; popup 377x160 @ 6,595; attach `485:7008`; fade `485:7007` |
| `485:6878` Completion | `531:1226` 470x143 @ -40,0 | `531:1224` same 387x1880 | dim `485:6896`; popup 319x136 @ 35.5,354; attach `485:6887`; fade `531:1237` @ -1,798 |
| `485:7026` Restart | `531:1268` 470x143 @ **-39**,0 | `531:1266` same 387x1880 @ 2,147 | dim `485:7036`; popup 377x160 @ 7,154; attach `485:7035`; fade `485:7034` |
| `485:6974` Popup/Tutorial (component) | — | 377x160, r20, pad 32/20, HORIZONTAL gap 16: chevron 42x44 @ 20,58 · text 221x96 @ 78,32 · chevron @ 315,58 | — |

Two structural facts follow from the table and drive most of this report:

1. **The header is a Column, not three absolute points.** `531:1211`
   (pad top 32, gap 4) is `Row(342, gap 256)` + 4 + title. Every screen
   re-derives 24/32, 322/32, 24/80 by hand.
2. **The lesson body is a fixed-height box that already overflows in Figma.**
   The lesson text is byte-identical in `531:1209`, `649:1408` and `531:1254`
   (762 characters, 53 explicit lines). Exported heights: **647** in lessons
   01/02 (a fixed box holding ~27 of ~79 rendered lines at 16/24) and **1888**
   in submit/completion/restart (an auto-height box ≈79 lines). `531:1208` is
   623 high with 64 top padding and `primary: CENTER`, which is why the text
   lands at +10 instead of +64: the 647-tall text is centred in the 539 px the
   padding leaves, `64 + (539 - 647) / 2 = 10`. The code copies the resulting
   157 and drops both the centring and the clipping rule
   (`trial_lesson_screen.dart:101`).

---

## 1. Per-screen table — absolute blocks

Class: **C** = content that the frame builds with gaps and that must become
`Column`/`Row` with `AppSpacing`; **O** = overlay that legitimately floats
(lives at frame level in Figma too, keep `Positioned`); **A** = decorative art
(must stay positioned, no layout meaning).

### 1.1 `/trial/lesson-01`, `/trial/lesson-02` — `trial_lesson_screen.dart`

| Block | file:line | @x,y | Class | Why |
|---|---|---|---|---|
| back | `:98` (`LessonBackButton`) | 24,32 | **C** | first cell of the header Row (`531:1302` gap 256) |
| number/title | `:99-100` | 24,80 | **C** | third row of the header Column (`531:1211` gap 4) |
| task body | `:101-102` | 25,157 (02: 23,156 — `main.dart:103`) | **C** | body frame `531:1208` pad 64/20/20/24, single child |
| hint bulb | `:104` | 322,32 | **C** | second cell of the header Row — not an overlay |
| attach | `:105` | 305,762 | O | frame-level button over the text |
| `SizedBox(390x844)` + scroll | `:96` | — | C | page is fixed to the artboard; see §3.2 |

### 1.2 `/trial/difficulty` — `trial_difficulty_screen.dart`

| Block | file:line | @x,y | Class | Why |
|---|---|---|---|---|
| back | `:22` | 34,32 | O | frame sibling `509:779`; note **34**, not 24 |
| title | `:23-25` | 35,184, 320x69 | **C** | `509:778` gap 128 |
| 3 answers | `:26-29` | 63, 381 + i·80 | **C** | `509:777` VERTICAL gap **24**; 56 + 24 = 80 is the frame's own pitch |
| `SizedBox(390x844)` | `:20` | — | C | — |

This is the only screen in the group whose numbers survive as a `Column`
without moving a pixel: 184 + 69 + 128 = 381 and 56 + 24 = 80.

### 1.3 `/tutorial/creative`, `/trial/lesson-03` — `tutorial_creative_screen.dart`

| Block | file:line | @x,y | Class | Why |
|---|---|---|---|---|
| back | `:31` | 24,32 | **C** | header Row |
| hint bulb | `:34` | 322,32 | **C** | header Row |
| title | `:35-36` | 24,80 | **C** | `531:1355` gap 4 + `531:1359` |
| subtitle `Творческое` | `:37-38` | 98,123, 195 wide | **C** | 73.5 inside the 342 title block = **centred**, not left 98 |
| intro | `:39-40` | 21,193, 348x96 | **C** | `531:1346` gap 16 |
| images 1-3 | `:41-43` | 20, 305 / 431 / 552, 350x114/109/108 | **C** | `531:1348` gap **12** |
| task text | `:44-45` | 20,685, 350x64 | **C** | `531:1345` gap 24 → `531:1352` |
| image 4 | `:46` | 20,765, 350x101 | **C** | `531:1352` gap 16 after the task |
| CTA `Занятие выполнено` | `:48-50` | 72,767, 246x56 | O | frame-level `509:954`; also overlaps image 4 (§3.3) |
| `SizedBox(390x844)` | `:28` | — | C | — |

`531:1345` is 574 high (FIXED) while its two children total 672.9 — the frame
itself overflows its content box by 99 px, which is exactly the amount by which
image 4 runs past the viewport (765..866).

### 1.4 `/trial/submit-answer` — `submit_answer_screen.dart`

| Block | file:line | @x,y | Class | Why |
|---|---|---|---|---|
| back | `:28` | 24,32 | **C** | header Row |
| hint | `:29` | 322,32 | **C** | header Row |
| title | `:30-31` | 24,80 | **C** | header Column |
| task body | `:33-34` | 25,165, 343x1888 | **C** | body frame `531:1253` pad 64/20/20/24 |
| popup | `:35-36` | 6,595 | O | coach mark |
| **dim scrim** | **absent** | — | O | frame `485:7009` 406x844 @ -8,0, #B6B8CD 50 % |
| **attach** | **absent** | — | O | frame `485:7008` 67 @ 305,762 |
| `SizedBox(390x844)` | `:26` | — | C | — |

### 1.5 `/tutorial/lesson-completion` — `lesson_completion_screen.dart`

| Block | file:line | @x,y | Class | Why |
|---|---|---|---|---|
| back | `:27` | 24,32 | **C** | header Row |
| **hint** | **absent** | — | **C** | frame `531:1229` bulb 44 @ 322,32 |
| title | `:28-29` | 24,80 | **C** | header Column |
| task body | `:30-31` | 25,165 | **C** | same body frame |
| popup | `:32-36` | 36,354, 319x136 | O | 7 constructor overrides for a second geometry |
| **dim scrim** | **absent** | — | O | frame `485:6896` |
| **attach** | **absent** | — | O | frame `485:6887` @ 305,762 |
| `SizedBox(390x844)` | `:25` | — | C | — |

### 1.6 `/tutorial/restart` — `restart_tutorial_screen.dart`

| Block | file:line | @x,y | Class | Why |
|---|---|---|---|---|
| back | `:27` | 25,32 | **C** | header Row @ -39 in the frame |
| **hint** | **absent** | — | **C** | frame `531:1271` bulb @ 322,32 |
| title | `:28-29` | 25,80 | **C** | header Column |
| task body | `:30-31` | 26,165 | **C** | body frame text @ 24,18 of `531:1266` @ 2,147 |
| dim scrim | `:33-34` | fill | O | `485:7036` — colour/alpha exact (`#B6B8CD` 0.5) |
| popup | `:35-36` | 7,154 | O | coach mark |
| **attach** | **absent** | — | O | frame `485:7035` @ 305,762 |
| `SizedBox(390x844)` | `:25` | — | C | — |

### 1.7 `/tutorial/popup` — `tutorial_popup_preview.dart`

Component preview (frame `485:6974`), not a product page. `:23-28` uses
`Align(topLeft)` + `Padding(6,100)`; fine as a scratch surface, but the padding
is not a frame number and nobody should measure it as a screen.

### 1.8 Molecules

| Molecule | Absolute blocks | Class | Verdict |
|---|---|---|---|
| `tutorial_popup.dart:40-47` | text `:41`, prev `:43`, next `:45` — 3 `Positioned` in a fixed `Container` | O | the component's own export overflows (44+16+221+16+44 = 341 in 337) and differs per variant; keep the stack, fix the API (§6.2) |
| `lesson_controls.dart:15-32` | hint 44x44 | C | belongs in the header Row |
| `lesson_controls.dart:34-56` | attach 67 circle | O | genuinely floating |
| `lesson_controls.dart:59-69` | `LessonBackButton` **returns `Positioned`** (`:67`) | — | a molecule that only compiles inside a `Stack`; used once (`trial_lesson_screen.dart:98`) while 4 other screens re-type `Positioned(left:…, top: 32, child: BackChevron(...))` |
| `lesson_map.dart:37-70` | path, heading, 5 nodes, help — all `Positioned` | **A** | correct: node coordinates are part of the art (`660:1632` path -129..462). Keep |
| `lesson_map.dart:21-34` | size 390x371, `top = 475`, 7 offsets | A | circles verified against `660:1637..1640` (§3.4) |

Score: **6 of 6 screens** lay out content absolutely where the frame uses gaps
(difficulty and the creative body are pure Columns in Figma). Only `LessonMap`
has a design reason to stay absolute.

---

## 2. Duplicated composition

| # | Block | Copies | Frame evidence | Should be |
|---|---|---|---|---|
| 1 | header: back + bulb, 342 wide, 44 high | `trial_lesson_screen.dart:98,104` · `tutorial_creative_screen.dart:31,34` · `submit_answer_screen.dart:28,29` · `lesson_completion_screen.dart:27` (bulb missing) · `restart_tutorial_screen.dart:27` (bulb missing) | `531:1211`/`531:1255`/`531:1226`/`531:1268` — all pad 32/64, gap 4, `Row(342, gap 256)` | `LessonHeader` molecule |
| 2 | title `AppText(h2)` in `SizedBox(width: 342)` at 24/80 | `:99-100` ✕1, `tutorial_creative_screen.dart:35-36`, `submit_answer_screen.dart:30-31`, `lesson_completion_screen.dart:28-29`, `restart_tutorial_screen.dart:28-29` | same four header frames | inside `LessonHeader` (`titleHeight 143` / `173` with subtitle) |
| 3 | body text `SizedBox(width: 343)` at 25/157-165 | `trial_lesson_screen.dart:101-102`, `submit_answer_screen.dart:33-34`, `lesson_completion_screen.dart:30-31`, `restart_tutorial_screen.dart:30-31` | `531:1208`, `531:1253`, `531:1224`, `531:1266` — identical pad 64/20/20/24 | `LessonBody` (scroll viewport + 343 column) |
| 4 | dim scrim 406x844 #B6B8CD 50 % | 1 of 4 (`restart_tutorial_screen.dart:33-34`); missing on `485:7009`, `485:6896`, `509:938` | 4 frames | `TutorialScrim` (or `CoachMark` = scrim + popup) |
| 5 | `TutorialPopup` called with 12 positional numbers, 7 overridden by the caller | `submit_answer_screen.dart:35` (defaults) · `lesson_completion_screen.dart:33-35` (7 overrides) · `restart_tutorial_screen.dart:35` · `tutorial_popup_preview.dart:27` | 3 sizes: 377x160, 319x136, 319x208 | variant enum (§6.2) |
| 6 | bottom fade `Rectangle 162` 391x46 (white 0→100 %) | **0 of 6** | `531:1207`, `531:1297`, `509:868`, `485:7007`, `531:1237`, `485:7034` | `LessonFade` decoration |
| 7 | attach 67 circle @ 305,762 | 1 of 4 (`trial_lesson_screen.dart:105`); missing on submit/completion/restart | `531:1210`, `485:7008`, `485:6887`, `485:7035` | reuse `LessonAttachButton` |
| 8 | bulb 44 @ 322,32 | 3 of 5 (`trial:104`, `creative:34`, `submit:29`) | present in all 5 lesson frames | inside `LessonHeader`, on by default |

The three body strings are not a duplication problem but the opposite: one
string, `TrialLessonScreen.taskOne`, is imported by two other feature files
(`submit_answer_screen.dart:8` and `:34`, `lesson_completion_screen.dart:7` and
`:31`, `restart_tutorial_screen.dart:7` and `:31`) — a data import across
screens of the same feature. It belongs with the lesson content, not with a
screen widget.

---

## 3. Composition integrity

### 3.1 Blocks the frame draws that the app does not

| Missing | Frame | Evidence that it is missing now |
|---|---|---|
| **attach on submit-answer** | `485:7008` 67 @ 305,762 | `submit_answer_screen.dart:27-36` has 5 children, none of them attach; `parity.md:36` lists back + 2 chevrons only. This is the screen whose own coach mark says *«нажмите на значок скрепки и отправьте фото ответа»* (`:17-18`): the instruction points at a control that does not exist on the page. |
| attach on completion / restart | `485:6887`, `485:7035` | same; `parity.md:37-38` agree |
| **bulb on completion / restart** | `531:1229`, `531:1271` @ 322/32 | `lesson_completion_screen.dart:26-36`, `restart_tutorial_screen.dart:26-36` |
| **scrim on submit / completion / creative** | `485:7009`, `485:6896`, `509:938` | only restart has it (`restart_tutorial_screen.dart:33`); the other three draw the coach mark on an undimmed page, while Figma dims every pixel including the header |
| **creative coach-mark state** | `509:860`: dim + popup 319x208 @ 36/318 with its own text (*«В творческом занятии фото ответов добавлять не нужно, п…»*, text node 221x144) | both routes (`main.dart:114-121`) render the `509:911` variant only; `tutorial_creative_screen.dart` has no popup, no dim, no `popupText` |
| **bottom fade** ×6 | see §2 #6 | no `Rectangle 162` in the group; text ends on a hard 844 edge instead of a 46 px white ramp |
| **lesson-02 body text** | `649:1408` is byte-identical to `531:1209` (762 chars, 53 lines) and is 343x**647** | `trial_lesson_screen.dart:40-91` defines `taskTwo` with 52 explicit line breaks (~1500 px at 16/24) that no frame supports. Either the snapshot lost the export or `taskTwo` was invented; today lesson 02 shows ~28 of ~63 lines instead of the same 27-of-79 cut as lesson 01. |

### 3.2 Content that cannot be reached

`SingleChildScrollView` wraps `SizedBox(width: 390, height: 844)` on all six
screens (`trial_lesson_screen.dart:96`, `trial_difficulty_screen.dart:20`,
`tutorial_creative_screen.dart:28`, `submit_answer_screen.dart:26`,
`lesson_completion_screen.dart:25`, `restart_tutorial_screen.dart:25`). The
scrollable child is exactly the viewport, so `maxScrollExtent == 0` and the
`Stack`'s `Clip.hardEdge` cuts the body:

* submit / completion / restart: text 25,165 with height **1888** → 165 + 1888
  = 2053. **1209 px** of the task sheet is unreachable (the frame's own body
  frame is 1880 high, i.e. the design expects a 2-page scroll; the frame just
  clips it).
* lessons 01/02: 157 + 647 = 804 fits — but only because the exported box is a
  fixed 647 for ~79 rendered lines. §1 shows the arithmetic.
* creative: image 4 spans 765..866 — **22 px outside 844**, clipped on every
  device, CTA or not.

This is the same pattern `docs/qa/layout-review/settings.md:215-219` records as
"pattern B/C". Fixing it is not a redesign: the frame already says the page is
2053 tall.

### 3.3 Overlaps

1. **Creative: CTA over image 4.** CTA `509:954` at 72,767 (bottom 823) sits on
   image 4 at 20,765 (bottom 866). 56 px of the exercise drawing hides behind
   the button, and 99 px of the body overflows its own 574-high frame
   (`531:1345`). The code reproduces both (`tutorial_creative_screen.dart:46` and
   `:48-50`). Needs a design answer: scroll, shrink the image, or a sticky
   bottom bar.
2. **Lesson 01/02: attach over text.** `531:1210` 762..829 vs body 157..804 →
   the last ~2 lines render under the paperclip. Same in code
   (`trial_lesson_screen.dart:101` vs `:105`). By design, but it is why the body
   must never be allowed to grow *downwards* without a scroll region.
3. **Restart: popup over text.** `485:7037` 154..314 over text from 165 — the
   coach mark covers the first ~6 lines. Correct (it is a modal hint), and the
   scrim is what makes it read as one.
4. **`LessonMap`: heading vs active circle.** Heading `660:1633` at 22 wide 145
   (→ 167) and the active circle at 171. **4 px of clearance.** At 32 px Onest
   this is the measured width; a fallback font on web can clear 149 px and paint
   under the circle (the circle is the later `Stack` child, so it wins). Give the
   heading a fixed box or `maxLines: 1`.

### 3.4 Elements outside 390x844

| Element | Frame | Reproduced? |
|---|---|---|
| lesson-01 circle at x = -8 (→ -8.5 in `660:1637`, circle offset 34.5 in a 137 frame) | clipped left | yes (`lesson_map.dart:30`), clipped by `ClipRect` |
| locked circle at 330..398 | clipped right | yes (`lesson_map.dart:33`) |
| map art ends at y = 917 (path 474.5 + 442.5) | clipped at 844 | yes — `LessonMap` 371 high at top 475 → 846 |
| dim rect -8..398, 0..844 | overfills both sides | only restart (`restart_tutorial_screen.dart:33` uses `Positioned.fill`, i.e. 0..390 — visually identical, since the cover is opaque-ish) |
| creative image 4 to 866 | clipped | yes, and it loses 22 px of a drawing |
| submit/completion/restart text to 2053 | clipped | yes, **and it is not scrollable** (§3.2) |

### 3.5 Hard-coded boxes vs the real font

1. **Popup heights are passed, not derived — but they are derivable.**
   160 − 64 = 96 (`485:6957` text box), 136 − 64 = 72, 208 − 64 = 144. All three
   exported heights are `text height + 32 + 32`. `tutorial_popup.dart:22-25`
   takes `height` as input, and `:42` clamps the text to `maxLines: 4` with
   `AppText`'s default `TextOverflow.clip` (`app_text.dart:13`). A hint longer
   than 4 lines becomes silently unreadable — the paperclip hint is 4 lines at
   221 px in the frame, i.e. zero slack.
2. **Difficulty title: 69 px box for two 40 px lines** `= 80`
   (`trial_difficulty_screen.dart:24-25` sets `boxHeight: 69, maxLines: 2`).
   `AppText` centres the line in the box and lets it paint outside
   (`app_text.dart:57-64`), so 5.5 px above and below is fine and 381 stays put —
   but if a fallback font needs a third line, `maxLines: 2` **drops** it. A box
   of 80 would keep the text honest and move the answers to 392; 69 must stay
   unless the 128 gap is re-cut.
3. **Creative subtitle `SizedBox(width: 195)` at left 98**
   (`tutorial_creative_screen.dart:37-38`). 98 = (342 − 195) / 2: the frame
   centres it in the 342 title column (`531:1361` @ 73.5). A literal 98 turns a
   centre into a left edge that wraps as soon as the text is 4 px wider.
4. **`AppButton` label is `maxLines: 1, overflow: visible`**
   (`app_button.dart:30-31`): `Подходящий уровень` is 200 wide in a 264 button,
   so it fits; any longer string would paint outside the pill rather than wrap.

### 3.6 Tap targets

All controls in the group are ≥ 44: back 44 (`back_chevron.dart:23`), bulb 44
(`lesson_controls.dart:19`), attach 67 (`:38`), popup chevrons 44
(`tutorial_popup.dart:62`), buttons 56, help 195x57 (`help_button.dart:17-18`),
lesson circles 68/193. `test/ux_targets_test.dart:94-133` covers every route
here. Only nit: `_Chevron` hit boxes are 44 wide on a 42 px glyph inside a
377/319 card — at the compact width `nextLeft 257 + 44 = 301` of 319, i.e. 18 px
of the target is inside the rounded corner.

---

## 4. Animation opportunities (static frame unchanged)

Existing in the group: **none**. The only motion in the app is
`PageTransitionsTheme` (`app_theme.dart:41-47`), the 150 ms `AppButton` state
transition (`app_button_policy.dart:11`) and `AppSpinner`
(`app_spinner.dart:27`). `docs/design/motion.md:17-35` forbids inventing
entrances, so everything below must be a state transition between two frames
that already exist.

1. **`Hero` on the coach mark.** The same `Popup/Tutorial` instance appears at
   6/595 (submit), 36/354 (completion) and 7/154 (restart) — three positions of
   one component, reached by the popup chevrons (`main.dart:126-127,132-133,137-138`).
   A `Hero` around `TutorialPopup` interpolates position and size, and both
   endpoints stay pixel-identical. Needs `flightShuttleBuilder` because the two
   sizes differ (377x160 → 319x136).
2. **Scrim fade.** Once §3.1 adds the scrim to submit/completion/creative, wrap
   it in `AnimatedOpacity(150 ms)` toggled by the coach-mark state. Rest state
   is 0.5 either way.
3. **Hint text swap.** Inside the popup the text is the only thing that changes
   between hints; `AnimatedSwitcher(150 ms)` over the 221-wide text keeps the
   160 box and both chevrons fixed.
4. **Press feedback on `GestureDetector` atoms.** `_Chevron`
   (`tutorial_popup.dart:59`), `LessonHintButton` (`lesson_controls.dart:24`),
   `LessonAttachButton` (`:43`), `LessonNode` (`lesson_node.dart:33,44,52`) and
   `HelpButton` (`help_button.dart:24`) have no ripple. `Material` + `InkWell`
   clipped to the existing shape adds feedback with zero layout change — the
   same item `settings.md:285-291` lists for the rest of the app.
5. **Fade-out of the body under the missing bottom ramp** (§3.1): once
   `LessonFade` exists, a scroll-driven `Opacity` on it is free and invisible at
   rest.

Do not animate: the 381/461/541 answer pitch, the 143 px header, the popup
geometry, or the map. Those are pinned by frames and by the native rows in
`parity.md:32-39`.

---

## 5. Proposed auto-layout per screen

`AGENTS.md` has no organism tier, so all of this lands in
`lib/design_system/molecules/`.

### 5.1 `LessonHeader` (molecule)

```
SizedBox(width: 342)                        // 390 - 2*24; frame 531:1211 pad L/R 64 in a 470 frame
  Column(crossAxisAlignment: start, mainAxisSize: min)
    SizedBox(height: 44)
      Row: BackChevron(44) · Spacer() · if (onHint != null) LessonHintButton(44)
                                            // frame gap 256 = 342 - 42 - 44
    SizedBox(height: AppSpacing.xxs)        // 4 — frame 531:1211 gap 4
    AppText(h2, boxHeight: 31)              // 531:1215
    if (subtitle != null) ...[
      SizedBox(height: AppSpacing.sm),      // 12 — 531:1359 gap 12
      SizedBox(width: 342, child: AppText(body, textAlign: center)),  // 531:1361
    ]
```

Height falls out: 143 with title only, 173 with subtitle — exactly
`531:1211`/`531:1255`/`531:1226`/`531:1268` (143) and `531:1355` (173). It
replaces `LessonBackButton` (`lesson_controls.dart:59-69`) and the 5 inline
copies of §2 #1. The header sits at left 24 / top 32 on four screens and at
left 25 on restart (`531:1268` is 1 px left) — pass `left`.

### 5.2 `LessonBody` (molecule) — replaces the 6 fixed 844 boxes

```
Scaffold
  Stack
    Positioned.fill(top: 143)                // scroll viewport under the header
      SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(25, 14, 22, 20),   // 157 - 143; 22 = 165 - 143
        child: SizedBox(width: 343, child: AppText(body)),
      )                                      // ← makes 1888 reachable
    Positioned(left: 24, top: 32, LessonHeader(...))    // drawn above the text
    if (scrim) Positioned.fill(TutorialScrim)
    if (attach) Positioned(right: 18, bottom: 15, child: LessonAttachButton(67))
    Positioned(left: 0, right: 0, bottom: 0, child: LessonFade(46))
    if (popup) Positioned(left: x, top: y, child: TutorialPopup(...))
```

`right: 18` and `bottom: 15` replace 305/762: 390 − 305 − 67 = 18 and
844 − 762 − 67 = 15. The frame's own body frame starts higher, at 108
(`531:1206`, `531:1253`), so its text is 49 px into that box; starting the
viewport at 143 instead only changes where text disappears, and that region is
covered by the header anyway. Top padding 14 = 157 − 143 for lessons 01/02 and
165 − 143 = 22 for the three 1880-tall bodies; pass it.

### 5.3 Per-screen instantiation

| Screen | header | body top | popup | scrim | attach | fade |
|---|---|---|---|---|---|---|
| lesson 01/02 | 143, left 24 (02: 24) | 14 (02: 13, left 23) | — | — | 18/15 | yes |
| difficulty | — (bare back 34/32 — keep, see §6 #17) | — | — | — | — | — |
| creative (`509:911`) | 173, left 24 | — | — | — | — | yes |
| creative (`509:860`) | 173 | — | 36/318, 319x208 | yes | — | yes |
| submit | 143 | 22 | 6/595, 377x160 | yes | 18/15 | yes |
| completion | 143 | 22 | 36/354, 319x136 | yes | 18/15 | yes |
| restart | 143, left 25 | 22 | 7/154, 377x160 | yes (already) | 18/15 | yes |

Difficulty, done without moving a pixel:

```
Column(width: 320, left: 35, top: 184)
  SizedBox(height: 69, child: AppText(h2, textAlign: center, maxLines: 2))
  SizedBox(height: AppSpacing.s128)                       // 128 — 509:778
  SizedBox(width: 264, child: Column(gap: AppSpacing.lg)  // 24 — 509:777
    [3 × AppButton(fullWidth)])
```

Creative body, straight from `531:1345`:

```
Padding(left: 20, top: 193)
  SizedBox(width: 350)
    Column(gap: AppSpacing.lg)                            // 24
      Column(gap: AppSpacing.md)                          // 16 — 531:1346
        SizedBox(width: 348, child: AppText(intro, boxHeight: 96))
        Column(gap: AppSpacing.sm)                        // 12 — 531:1348
          [3 × Image.asset(350 x 113.95 / 109.28 / 108.44)]
      Column(gap: AppSpacing.md)                          // 16 — 531:1352
        AppText(task, boxHeight: 64)
        Image.asset(350 x 101.19)                         // needs the 22 px decision (§6 #12)
```

### 5.4 `TutorialPopup` API

Replace the 12 doubles (`tutorial_popup.dart:14-25`) with a variant whose
geometry is derived, since all three exports obey `height = textBox + 64`:

```
enum TutorialPopupSize { full /*377*/, compact /*319*/ }
// card: Container(width: 377|319), r 20, height = textBox + 64  (not a parameter)
//   Stack:
//     Positioned(left: 20|78, top: 32, child: SizedBox(width: 221, child: AppText(text)))
//     Positioned(left: 20,  top: 58, child: _Chevron(prev))
//     Positioned(left: 315|257, top: 58 | 46 | 82, child: _Chevron(next))
```

Concretely: `textLeft` is the only horizontal switch (78 full / 20 compact),
`nextLeft` 315 / 257, and `nextTop — buttonTop` is −12 on `485:6878`, 0 on
`485:6999`/`485:7026` and +24 on `509:860`: keep that as one exported datum, not
a formula. The height should come from the text, not from the caller (§3.5 #1)
— that also removes the `maxLines: 4` guess.

### 5.5 `LessonMap`

Keep the `Stack`: the path, the five circles and the help pill are coordinates
on an exported drawing (`660:1632` -129..462), not a flow. Two fixes only:
give `Занятия` (`lesson_map.dart:48-50`) a `maxLines: 1` + explicit width so it
cannot run into the 193 circle, and delete the duplicated circle sizes
(`app_dimensions.dart:46-47` vs `lesson_node.dart:26-27`).

---

## 6. Priority list

### P0 — visible defect, missing block, or dead instruction

1. **submit-answer: add the paperclip** at 305/762 (`485:7008`). The popup on
   the same screen tells the user to press it (`submit_answer_screen.dart:17-18`)
   and the screen renders no such control (`:27-36`). `parity.md:36` confirms.
2. **Make the lesson body scroll.** `SizedBox(height: 844)` +
   `SingleChildScrollView` on six screens cannot scroll (§3.2); submit /
   completion / restart lose 1209 px of a 2053 px page whose own body frame is
   1880 high (`485:6999`, `485:6878`, `485:7026`).
3. **Add the dim scrim to submit, completion and creative** — frames
   `485:7009`, `485:6896`, `509:938`; only restart has it today
   (`restart_tutorial_screen.dart:33-34`).
4. **Implement the creative coach-mark state** (`509:860`): dim + 319x208 popup
   at 36/318 with the creative-specific text. Both routes only render the
   `509:911` state (`main.dart:114-121`).
5. **Add the bulb to completion and restart** (`531:1229`, `531:1271` @ 322/32)
   and the paperclip to completion (`485:6887`). Both are drawn by the frame and
   appear in neither file.
6. **Bottom fade `Rectangle 162`** (391x46, white 0→100 %) on all six lesson
   screens — the content currently ends on a hard edge at 844.

### P1 — structure and duplication

7. **Extract `LessonHeader`** (§5.1) and delete 5 inline copies (§2 #1-2): −10
   position literals, −5 `Positioned` back buttons, and it is the only way the
   two missing bulbs stop being a per-screen decision.
8. **Convert the three 1880-tall bodies + lessons to `LessonBody`** (§5.2):
   removes 4 × (`Positioned` body + `SizedBox(390x844)` + dead scroll view).
9. **Creative: replace 8 absolute blocks with the frame's own Column
   chain** (§5.3, gaps 24/16/12 from `531:1345/1346/1348/1352`). It is the only
   screen where the whole body is already a pure auto-layout tree in Figma.
10. **Difficulty: replace `381 + i * 80`** (`trial_difficulty_screen.dart:26-29`)
    with the frame's `Column(gap 24)` under a `Column(gap 128)` — pixel-identical
    by construction.
11. **`TutorialPopup`: variant + derived height** (§5.4). Removes 7 override
    arguments at `lesson_completion_screen.dart:33-35` and the silently
    truncating `maxLines: 4` (`tutorial_popup.dart:42`).
12. **Decide what the creative CTA covers** (§3.3 #1): image 4 runs to 866 and
    the button starts at 767. Scroll, shrink, or sticky bar — a design answer,
    not a code fix.
13. **`LessonBackButton` returns `Positioned`** (`lesson_controls.dart:67`) and
    is used once; fold it into `LessonHeader` and delete it.

### P2 — hygiene

14. `restart_tutorial_screen.dart:24` paints the page with
    `colorButtonInverseBgDefault` (#FFFFFF) where the other five use
    `colorBackgroundPrimary` (#F5F6FB); the 50 % scrim hides it today.
15. Replace the two constant families duplicated between the token layer and
    the atoms: circle 68/193 (`app_dimensions.dart:46-47` vs
    `lesson_node.dart:26-27`), and the 12 popup numbers (`tutorial_popup.dart:15-17`).
16. Move `TrialLessonScreen.taskOne/taskTwo` (`trial_lesson_screen.dart:21-91`)
    out of the screen: three other screens import it, and `taskTwo` has no
    frame (`649:1408` is byte-identical to `531:1209`, 343x647). Either re-export
    lesson 02 or drop the fabricated breaks.
17. Difficulty's back sits at 34/32 (`509:779`) while every other lesson header
    uses 24/32 — a 10 px inconsistency in the design file. Keep the code at 34
    until design says otherwise, but do not "fix" it silently by adopting
    `LessonHeader`.
18. Name the two bottom insets instead of the raw tops: attach `bottom 15`
    (762 + 67 = 829), CTA `bottom 21` (767 + 56 = 823), fade `height 46`.
19. Animation, in this order: `Hero` on the coach mark (§4.1), scrim fade
    (§4.2), popup text switch (§4.3), ripple on the five `GestureDetector`
    atoms (§4.4).
20. **Extend `test/autolayout_contract_test.dart` to this group.** It covers
    the four auth frames only (`docs/qa/autolayout-verification.md:26`), which is
    why a missing scrim, a missing paperclip, a dead scroll view and a 22 px
    overflow all pass `flutter test` today. The frames' numbers are already in
    the snapshot in the exact shape the test reads (`layout.gap`, `layout.padding`).
