# Settings group — layout review (13 screens)

Read-only audit of `lib/features/settings/` against `design/figma/raw/*.json`
and `docs/qa/parity.md`. Viewport reference: 390x844, frame-local coordinates
(x, y from the top-left of the 390x844 frame).

**State of the tree:** audit run on a dirty worktree — `git log -1` is
`42e5936`, with uncommitted edits in 11 settings files (the `AppAssets`
extraction landed while the audit ran). Line numbers below are from the
working copy as read at audit time; re-check with `git diff` before acting.

**Snapshot:** `saymo.page-page-2.json` holds every frame in this group; page 1
has none of them. All nodes are flattened with absolute canvas coordinates, so
every number below is `node.x - frame.x`.

Screens: settings, personal_info (+ edit), program, difficulty, security,
security_code, email, password, subscription, subscription_change,
subscription_completed, payment_history, plan_change_notice.
`info_popup_preview.dart` is a component preview, not a screen (frame 604:1619)
— excluded from the tables, noted in §7.

---

## 1. The repeated settings header

### 1.1 What the design file actually contains

| Frame | Node | Header | Wordmark | Notes |
|---|---|---|---|---|
| 268:3146 Settings | `523:1024` "Frame 274" | 64x64 back at 12,30 only | **absent** | Settings has no wordmark in the frame |
| 509:2937 Personal | `523:1050` 366x64 at 12,30 | back + `523:1052` | 174x40 at 192,12 | inside the content column (`602:1011` gap 96) |
| 509:2973 Personal edit | `531:1605` 366x64 at 12,30 | back + `531:1607` | 192,12 | inside `602:1021` gap 64 |
| 509:3052 Program | `550:1821` | back + `550:1823` | 192,12 | inside column |
| 509:3084 Difficulty | `550:1841` | back + `550:1843` | 192,12 | inside column |
| 519:3205 Security | `604:1332` | back + `604:1334` | 192,12 | inside column, header→title 32 |
| 519:3237 Password | `604:1673` | back + `604:1675` | 192,12 | same |
| 519:3275 Email | `604:1358` | back + `604:1360` | 192,12 | same |
| 519:3690 Verification | `604:1382` | back + `604:1384` | 192,12 | same |
| 519:3161 Subscription | `604:1717` | back + `604:1719` | 192,12 | same |
| 604:1849 Payments | `604:1852` | back + `604:1854` | 192,12 | same |
| 604:1740 Change | `604:1746` "Logo and menu" | back + `604:1748` | 192,12 | wrapper fill `color/background/primary` #F5F6FB |
| 300:4150 Completed | `531:1505` | back + `531:1507` | 192,12 | wrapper #F5F6FB, **x=13** (1 px right), cards x=21 |
| 519:3572 Upgrade | `604:1890` | back + `604:1892` | 192,12 | wrapper #F5F6FB |
| 519:3600 Downgrade | `604:1912` | back + `604:1914` | 192,12 | wrapper #F5F6FB |

Also in the snapshot, outside this group's routes: `604:1938`
(Subscription Change / Updated) and `268:3725` (Subscription / Choise) carry
the same header but have no screen in `lib/features/settings/`.

Geometry is identical in 14 of 15 copies: circle 64x64, chevron 42x44 at
+10/+10 inside it, wordmark 174x40 at x=192, y=12 in a 366-wide row.

**Key fact:** 192 + 174 = 366 and 12 + 40 + 12 = 64. The wordmark is not
"at left 192" by design intent — it is flush right in a 366 row, and
vertically centred in 64. The whole header is one
`Row(spaceBetween, crossAxisAlignment.center)`; no `Positioned` is needed.

Differences between the frame copies: (a) Settings has no wordmark;
(b) 300:4150 is shifted 1 px right as a whole; (c) the four modal/sheet-like
screens (change, completed, upgrade, downgrade) wrap the header in a filled
`Logo and menu` frame (#F5F6FB) while the in-column copies have no fill;
(d) the tutorial frames use a different header (`342x44 at 64,32`), so they
cannot reuse this one.

### 1.2 Every copy in code

| # | File:line | Wrapper | Wordmark | Back |
|---|---|---|---|---|
| 1 | `settings_screen.dart:53-68` | `Positioned` in the outer Stack, **no header box** | absent (correct) | 64 circle |
| 2 | `personal_info_screen.dart:58-77` | `SizedBox(height: AppControlSize.headerHeight)` + `Stack` | 192,12 | 64 circle at 0,0 |
| 3 | `program_screen.dart:54-73` | same | 192,12 | same |
| 4 | `difficulty_screen.dart:49-68` | same | 192,12 | same |
| 5 | `security_screen.dart:40-59` | same | 192,12 | same |
| 6 | `security_code_screen.dart:35-55` | `Positioned(12,30)` + `SizedBox(366x64)` + `Stack` | 192,12 | same |
| 7 | `email_screen.dart:49-68` | `SizedBox(headerHeight)` + `Stack` inside `Positioned(12,30)` | 192,12 | same |
| 8 | `password_screen.dart:47-66` | same | 192,12 | same |
| 9 | `subscription_screen.dart:58-77` | `SizedBox(headerHeight)` + `Stack` | 192,12 | same |
| 10 | `payment_history_screen.dart:45-64` | same | 192,12 | same |
| 11 | `plan_change_notice_screen.dart:34-54` | `Positioned(12,30)` + `SizedBox(366x64)` + `Stack` | 192,12 | same |
| 12 | `subscription_change_screen.dart` | **missing** (frame 604:1746 has it) | — | — |
| 13 | `subscription_completed_screen.dart` | **missing** (frame 531:1505 has it) | — | — |

Differences between the code copies:

* Three wrapper shapes for the same 366x64 block: bare `SizedBox` in the
  column (8 copies), `Positioned(12,30)+SizedBox` (2 copies +
  `plan_change_notice`), and a bare `Positioned` with no header box at all
  (`settings_screen.dart:53`). On `settings_screen` the copy is also the only
  one that is not inside a column, so it cannot be lifted as-is.
* The back button is `Positioned(left: 0, top: 0)` in a one-child `Stack` in
  all 11 copies — an absolute offset where `Align`/`Row` start would do.
* Wordmark: 9 identical `SvgPicture.asset(AppAssets.wordmark, 174x40,
  colorFilter textPrimary)` blocks; before the `AppAssets` extraction they were
  9 copies of the same string literal. No copy uses a shared widget.
* Icon size: all copies rely on `AppIcon`'s default 44 (frame 42x44 →
  `app_icon_tokens.dart:14-16`), centred in the 64 circle → x offset 11 instead
  of the frame's 10. 1 px, everywhere, consistently.
* Two back-button families exist in the app: this inline 64 circle
  (11 copies) and `BackChevron` 44x44 (`molecules/back_chevron.dart:33-40`,
  used by auth). Nothing forces a choice between them.

---

## 2. Per-screen table — absolute blocks

"Absolute" = placed by `Positioned`/`Stack` offset rather than by a
`Column`/`Row` gap. Class: **C** = content (must become Column/Row with a gap),
**O** = floating overlay (back button, bottom CTA — may stay positioned).

| Screen | Absolute blocks (file:line) | Class | Frame's own structure |
|---|---|---|---|
| **settings** | `settings_screen.dart:53-68` back 12,30 | O | frame: back is a frame-level sibling; rows are `465:6075` VERTICAL gap 64 |
| | content `31-52` is already a Column — the only screen with 0 absolute content | — | |
| **personal** | `personal_info_screen.dart:95-96` CTA 93,723 | O | CTA `531:1601` is also a frame-level child, not in the column |
| | header internals `58-77` (back 0,0; wordmark 192,12) | O→C | header is a 366x64 child of the column |
| **personal edit** | `personal_info_screen.dart:95-96` CTA 114,723 | O | CTA `531:1603` |
| **program** | `program_screen.dart:93-94` CTA 118,730 | O | CTA `602:1090` frame-level |
| **difficulty** | `difficulty_screen.dart:84-85` CTA 101,730 | O | CTA `602:1092` frame-level |
| **security** | none (only header internals `40-59`) | — | column `604:1356` gap 128 |
| **security_code** | `security_code_screen.dart:35` header 12,30 | O | header is a column child |
| | `56-58` title 38,126 (315x160) | **C** | `604:1438` inside `604:1381` gap 32 |
| | `59-68` input 51,350 (289x54) | **C** | `604:1423` inside `604:1437` |
| | `69-70` CTA 102,436 | **C** | `604:1431` — inside `604:1437` gap 32 |
| | `71-73` link 85,512 | **C** | `604:1433` — inside `604:1436` gap 20 |
| | outside: `34` `SizedBox(height: 844)` | C | no such node |
| **email** | `email_screen.dart:47` column 12,30 (header+title) | O | header+title is `604:1357` in the column |
| | `73-87` fields 51,266 (289, gap 32) | **C** | `604:1422` in the column gap 96 |
| | `88-89` CTA 102,730 | O | CTA `604:1428` frame-level |
| | `46` `SizedBox(height: 844)` | C | no such node |
| **password** | `password_screen.dart:45` column 12,30 | O | `604:1672` |
| | `72-74` hint 46,234 (298x72) | **C** | `519:3272` inside `604:1696` gap 64 |
| | `75-88` fields 51,338 | **C** | `604:1712` gap 32 |
| | `89-90` CTA 102,730 | O | CTA `604:1714` frame-level |
| | `44` `SizedBox(height: 844)` | C | — |
| **subscription** | `subscription_screen.dart:56` column 12,30 | O | `604:1716` |
| | `85-100` card1 12,234 + **inner absolute children** (`88-99`: pill 169,69; texts 34,27 / 34,77 / 193,77 / 267,77) | **C** | `616:1342` VERTICAL pad 32/24 gap 16; `616:1341` HORIZONTAL gap 16; `616:1337` pill pad 8/24 gap 8 |
| | `103-111` card2 12,395 + inner `105-108` (34,26 / 34,109) | **C** | `519:3200` VERTICAL pad 32/24 gap 32 |
| | `111` options 60,585 | **C** | `649:3276` in the column, gap 32 after the cards |
| | `53-55` `SizedBox(height: 844)` | C | — |
| **subscription_change** | none — clean Column at 20,114 | — | `604:1741` VERTICAL gap 24 |
| **subscription_completed** | none — clean Column at 21,114 | — | `531:1501` VERTICAL gap 24 |
| **payment_history** | none — column at 12,30 | — | `621:1283` VERTICAL gap 32 |
| | `39` `SizedBox(width: 390)` + `Stack` with a single child | C | no such node |
| **plan_change_notice** | `plan_change_notice_screen.dart:34` header 12,30 | O | `604:1890` frame-level |
| | `56-58` notice 55,298/299 (281x160) | **C** | `519:3597` inside `519:3596` |
| | `59-60` CTA 102,490/491 | **C** | `604:1886` inside `519:3596` gap 32 |
| | `33` `SizedBox(height: 844)`, **no scroll view** | C | — |

Score: 6 of 13 screens carry absolute **content** blocks
(security_code, email, password, subscription, plan_change_notice, and the
card internals of subscription). The frames place all of them in auto-layout,
so every one of these is a divergence from the design, not a design choice.

---

## 3. Composition integrity

### 3.1 Blocks that exist in the frame but not in the app

1. **payment_history — bottom band and Help button missing.**
   `604:1849` has `631:1288` (390x160 at 0,684, fill `color/background/accent`
   #CEE0C8, text 274x48 at 58,696) and `621:1279` (`Button/Help` 195x57 at
   174,765, paper-plane 40x40). `payment_history_screen.dart:17-18` defines
   `helpNote` and `onHelp` and renders neither; `:75` instead pads
   `SizedBox(height: 160)` at the end of the list — dead space standing in for
   the band. `parity.md:26` records only one node on the route (the back
   button), i.e. the native run agrees the screen is empty at the bottom.
2. **subscription_change — header and CTA missing.** Frame has
   `604:1746` (header) and `604:1745` (`Button/Primary` 144x80 at 236,730).
   `subscription_change_screen.dart:33-48` renders neither; `parity.md:22`
   lists only the three cards.
   The frame's own CTA is unreliable: 144x80 with an 80x48 two-line label
   (`I604:1745;229:2343`), so its size cannot be copied as-is — needs a design
   answer.
3. **subscription_completed — header, CTA, scrim missing.**
   `300:4150` has `531:1505` header (13,30), `300:4178`
   (`Button/Primary` 180x56 at 205,755, fill `#000000`) and `300:4256`
   (`Rectangle 19` 408x844 at **x=-9**, fill `#B6B8CD`) — a full-screen grey
   scrim, i.e. the frame is a modal state, not a page. The code draws only the
   cards at 21,114 (`subscription_completed_screen.dart:38-52`).
4. **third card below the fold** (change 822..1152, completed 822..1152, both
   `clips: true`): both frames clip the third card. The code scrolls instead
   (`SingleChildScrollView`), so the third card is reachable — an intentional,
   documented divergence (`subscription_change_screen.dart:7`).
5. **subscription card 2 — the 104x10 bar** (`519:3203`) is in the tree with
   empty `fills`; the code correctly draws nothing
   (`subscription_screen.dart:109-110`). No action.

### 3.2 Overlaps and clipping

* **program**: two card variants overlap — `509:3079` (300x140, field 52,
  r20) at 45,352 and `604:1207` (300x142, field 54, r20) at 45,354, 2 px
  apart. The frame draws both; the code draws one
  (`program_screen.dart:87-89`, `fieldHeight: 52` → 140). Card is therefore
  2 px shorter than the live copy. Pick one in the design.
* **program subtitle** `509:3083` is 262x64 with 39 characters at 24/32 —
  three lines (96) in a 64 box. `program_screen.dart:16-17` documents that it
  clips, but `:84-85` sets `maxLines: 2`, which *drops* the third line instead
  of clipping it. Same box, different result.
* **security**: `security_screen.dart:69` ends the column with a bare
  `SizedBox(height: 100)`; the frame's column is 484 high and ends at 514.
  Harmless today, but it is an unexplained 100 px of "reserve".
* **payment_history rows vs band**: in the frame the band (684..844) sits on
  top of rows 4-5 (671..827, 835..991); in the app the band is absent, so no
  overlap — but the row heights disagree anyway (below).
* **payment_history row heights**: `payment_row.dart:11` defaults to 148 for
  every row; the frame has 148 / 156 / 141 / 156 / 156 (`621:1221`, `:1222`,
  `:1223`, `:1224`, `:1270`) with two different padding sets in the same list
  (`[12,16,12,16]` for row 1, `[16,12,16,12]` for the rest) — the design is
  inconsistent; the code is consistently 148. Flag to design, don't chase.
* **plan_change_notice**: `33` sizes the page to 844 with **no scroll view**.
  On any viewport shorter than 844 (web at 390x667, split screen) the CTA at
  490 is still on screen but everything below 667 is unreachable and there is
  no scroll affordance. The frames also clip (`clips: true`).
* **security_code / email / password / subscription**: `SizedBox(height: 844)`
  inside a scroll view (`security_code_screen.dart:34`, `email_screen.dart:46`,
  `password_screen.dart:44`, `subscription_screen.dart:53-54`). The page never
  grows past 844, and the CTA lives inside the scrolled box, so on a short
  viewport it scrolls away instead of staying anchored.
* Nothing intersects the frame bounds wrongly otherwise; the only true
  out-of-bounds node is `300:4256` (408x844 at -9), reproduced above.

### 3.3 Three different scroll/CTA patterns in one group

| Pattern | Screens | Consequence |
|---|---|---|
| A. scroll + `ConstrainedBox(minHeight: viewport)` + CTA in the outer Stack | settings, personal, program, difficulty | CTA always visible; content can grow. Best of the three. |
| B. scroll + `SizedBox(height: 844)` + CTA inside the scrolled box | security_code, email, password, subscription | CTA scrolls with content; hidden under the keyboard. |
| C. no scroll, fixed 844 | plan_change_notice | content unreachable on short viewports. |
| D. plain scroll, no CTA | security, payment_history, change, completed | fine per se, but change/completed lost their CTA entirely (§3.1). |

### 3.4 Hard-coded values that should be tokens

* `SizedBox(height: 844)` × 5 (§3.2 pattern B/C); `SizedBox(width: 390)` at
  `payment_history_screen.dart:39`; `SizedBox(height: 160)` at `:75`;
  `SizedBox(height: 100)` at `security_screen.dart:69`.
* Content grid duplicated as literals: `12` left in 8 files, `30` top in 11,
  `366` width in 8, `53`/`162`/`285` in `settings_screen.dart:18-20`. Only
  `AppControlSize.headerHeight = 64` is shared (`app_dimensions.dart:34-35`).
* CTA tops `723` (`personal_info_screen.dart:36`) and `730`
  (`program:35`, `difficulty:30`, `email:88`, `password:33`) are two families
  written as plain doubles; the bottom insets they encode (65 and 58) are not
  tokens and are not named anywhere.
* Gaps that *are* tokens are mostly used correctly (24 = `lg`, 32 = `xl`,
  64 = `xxxl`, 96 = `s96`, 128 = `s128`) — except
  `settings_screen.dart:21` (`_rowGap = 64.0` instead of `AppSpacing.xxxl`)
  and the notice screen's `298/299`.

### 3.5 Duplicated title/spacing logic

* Header→title gap disagrees between frames: **24** on personal / edit /
  program / difficulty, **32** on security / verification / email / password /
  subscription / payments. The code reproduces both (`AppSpacing.lg` in 4
  files, `AppSpacing.xl` in 5) — that is correct per frame, but it means the
  shared header cannot hard-code one gap.
* Title box heights are ad hoc per screen: 44 (nine screens), 72
  (`difficulty:73`), 77 (`personal_info:82`, edit), 160
  (`security_code:58`, `plan_change_notice:58`). `AppText.boxHeight` exists
  precisely for this (`app_text.dart:22-26`), so the mechanism is fine; the
  numbers are scattered.
* `personal_info_screen.dart:33-37` holds four ternary getters for two frames
  (96/64 gap, 93/114 left, 304/300 card, 44/77 title, 1/2 lines). It is the
  clearest candidate for a `PersonalInfoSpec` value object or two thin
  screens over one body.
* `plan_change_notice_screen.dart:55-60` duplicates the whole screen for a
  1 px difference (`upgrade ? 298 : 299`, `490 : 491`) — three ternaries for a
  frame artefact.

---

## 4. Animation opportunities (no static pixel changes)

Only `app_spinner.dart:24` owns an `AnimationController` today; every settings
screen is fully static.

1. **CTA and the keyboard.** In pattern B the CTA at a fixed 730 sits inside a
   scroll view, so the keyboard covers it and the focused field. Wrapping the
   CTA in `AnimatedPadding`/`AnimatedPositioned` driven by
   `MediaQuery.viewInsetsOf(context).bottom` (≈200 ms, `Curves.easeOut`)
   changes nothing at rest and fixes email, password, security_code,
   subscription.
2. **`AppButton.isLoading`** swaps label → spinner instantly
   (`app_button.dart:58-64`). `AnimatedSwitcher` (150 ms) keeps the 56 px box
   and the label's `Opacity(0)` placeholder identical.
3. **Missing press feedback on GestureDetector atoms.** `SettingsRow`
   (`settings_row.dart:26`), `PlanCard` (`plan_card.dart:27`) and `InfoBanner`
   (`info_banner.dart:28`) use bare `GestureDetector` — no ripple. Replacing
   them with `Material` + `InkWell` clipped to `radiusMd` adds feedback with
   zero layout change. `_Option` (`subscription_screen.dart:150`) and
   `LevelSelector` (`level_selector.dart:40`) already do this — making them
   consistent is the point.
4. **Scrollbar reveal** on the payments list (web): the list is 789 high in a
   844 frame and cannot be scrolled to the end today because the band is
   missing; once added, a fading `Scrollbar` is free.
5. **Route transition for change → upgrade/downgrade**: the notice block is
   vertically centred (§6), so a fade-through keeps every frame pixel
   identical at rest. No Hero: no shared geometry between those frames.

Do **not** animate gaps, title boxes or card heights — `docs/qa/parity.md` and
the native runs pin those numbers, and there is no selected-variant in the
file to justify a state animation (`parity.md:55-58`).

---

## 5. Frame numbers per screen

Header 366x64 at (12,30) everywhere except completed (13,30); it ends at y=94.
"gap" = the frame's own auto-layout gap.

| Screen | header→title | title box | title→content | content | CTA |
|---|---|---|---|---|---|
| settings 268:3146 | — (no title) | — | — | rows 285x82 at 53, 162 / 308 / 454 / 600, gap 64 | — |
| personal 509:2937 | 24 | 44 | 96 | cards 304x139 at 258 and 429, gap 32 | 93,723 205x56 |
| personal edit 509:2973 | 24 | 77 | 64 | cards 300x139 at 259 / 430, gap 32 | 114,723 163x56 |
| program 509:3052 | 24 | 44 | 64 | subtitle 262x64 at 226; gap 64; card 300x140 at 354 | 118,730 154x56 |
| difficulty 509:3084 | 24 | 72 (315 wide) | 64 | subtitle 321x48 at 254; gap 32; selector 300x298 at 334 | 101,730 187x56 |
| security 519:3205 | 32 | 44 | 128 | banners 249x76 at 298 and 438, gap 64 | — |
| verification 519:3690 | 32 | 160 (315 wide) | 64 | input 289x54 at 350; gap 32; button 187x56 at 436; gap 20; link 220x31 at 512 | in flow |
| email 519:3275 | 32 | 44 | 96 | fields 289x54 at 266 / 352 / 438, gap 32 | 102,730 187x56 |
| password 519:3237 | 32 | 44 | 64 | hint 298x72 at 234; gap 32; fields at 338 / 424 / 510 | 102,730 187x56 |
| payments 604:1849 | 32 | 44 | 32 | rows 366 wide at 202, gap 8, heights 148/156/141/156/156; band 390x160 at 0,684 | help 174,765 195x57 |
| subscription 519:3161 | 32 | 44 | 64 | cards 366x141 at 234, gap 20, 366x158 at 395; gap 32; options 270x54 at 585, gap 24 | — |
| change 604:1740 | — (no title) | — | 84 (30+64→114) | cards 350x330 at 114 / 468 / 822, gap 24 | 236,730 144x80 |
| completed 300:4150 | — | — | 84 | cards 350x330 at 21, 114 / 468 / 822 | 205,755 180x56 + scrim -9,0 408x844 |
| upgrade 519:3572 | — | — | 203.5 | notice 281x160 at 55,297.5; gap 32; button at 102,489.5 | in flow |
| downgrade 519:3600 | — | — | 204.5 | notice at 55,298.5; button at 102,490.5 | in flow |

Notes: `844 - 723 - 56 = 65` and `844 - 730 - 56 = 58` — two different bottom
insets. The notice blocks (257.5 and 258.5 tall including the 32 gap and the
56 button) sit at 297.5 / 298.5, i.e. centred in 844 within 0.5 px:
`(844 - 248) / 2 = 298`. The 1 px difference between upgrade and downgrade is
a frame artefact, not a rule.

---

## 6. Proposed auto-layout

`AGENTS.md` has no organism tier (Token → Atom → Molecule → Screen), so this
lands in `lib/design_system/molecules/`. One header molecule + one page
scaffold molecule replace 11 header copies and 3 scroll/CTA patterns.

### 6.1 `SettingsHeader` (molecule)

```
SizedBox(366 x 64)                      // AppControlSize.headerHeight
  Row(crossAxisAlignment: center)       // NOTA Stack, NOT Positioned
    BackCircle(64)                      // white circle rFull, AppIcon.chevronLeft 42x44 centered
    Spacer()                            // 366 - 64 - 174 = 128
    Wordmark(174 x 40)                  // AppAssets.wordmark, textPrimary
```

192 and 12 are not written anywhere: they fall out of `spaceBetween` and of
`(64 - 40) / 2`. The back circle is the second use of the same atom as
`HomeHeader` (`home_header.dart:23-52`, logo left / menu right) — the two
headers differ only in which slot the logo occupies.

### 6.2 `SettingsPage` (molecule)

```
Scaffold
  DecoratedBox                      // gradient or solid accent (settings only)
    Stack
      SingleChildScrollView
        ConstrainedBox(minHeight: viewport - bottomInset - 56)   // pattern A
          Padding(left: 12, top: 30)
            SizedBox(width: 366)
              Column(mainAxisSize: min)
                SettingsHeader(onBack)
                SizedBox(height: titleGap)      // 24 | 32, AppSpacing.lg / xl
                if (title != null) AppText(h2, boxHeight: titleBox)
                SizedBox(height: contentGap)    // AppSpacing token per screen
                ...content
      if (bottomCta != null)
        Positioned(left: ctaLeft, bottom: ctaBottomInset)  // 65 | 58
          bottomCta
```

Rules the frames justify:

* `titleGap` is a parameter, not a constant (24 vs 32, §3.5).
* `contentGap` is an `AppSpacing` name per screen: `s96` (personal, email),
  `xxxl` (program, difficulty, verification, password, subscription),
  `s128` (security), `xl` (payments).
* `bottomCta` is **opt-in**: the notice and verification frames put the button
  in the flow (gap 32 / 20 after a 160 box) — pinning those would move the
  design. `bottomInset` 65 for the 723 family, 58 for the 730 family.
* Gaps inside content always use `AppSpacing`, never `SizedBox(double)`.

### 6.3 Per-screen instantiation

| Screen | titleGap | titleBox | contentGap | content | bottomCta |
|---|---|---|---|---|---|
| settings | — | — | — | `Column(gap: xxxl)` of `SettingsRow` 285 wide, block at (53,162) | — |
| personal | lg | 44 | s96 | 2 x `SettingsInputCard(304)`, gap xl, centred | left 93, inset 65 |
| personal edit | lg | 77 | xxxl | 2 x `SettingsInputCard(300)`, gap xl, centred | left 114, inset 65 |
| program | lg | 44 | xxxl | subtitle `SizedBox(262x64)`, gap xxxl, `SettingsInputCard(300, field 52)` | left 118, inset 58 |
| difficulty | lg | 72 | xxxl | subtitle 321, gap xl, `LevelSelector(300)` | left 101, inset 58 |
| security | xl | 44 | s128 | 2 x `InfoBanner(249x76)`, gap xxxl | — |
| verification | xl | 160 | xxxl | `AppTextField(289)`, gap xl, `AppButton` 187, gap **ml (20)**, `TextLink(220)` | in flow |
| email | xl | 44 | s96 | 3 fields 289, gap xl | left 102, inset 58 |
| password | xl | 44 | xxxl | hint 298x72, gap xl, 3 fields | left 102, inset 58 |
| payments | xl | 44 | xl | 5 `PaymentRow`, gap xs; band pinned at the viewport bottom | band + help at 174,765 |
| subscription | xl | 44 | xxxl | card1 141, gap ml (20), card2 158, gap xl, 3 options 270x54 gap lg | — |
| change | — | — | xxxl | 3 `PlanCard(350x330)`, gap lg | frame CTA needs a design answer |
| completed | — | — | xxxl | same + scrim | 205,755 180x56 |
| upgrade / downgrade | — | — | — | `Center` → `Column` [notice 281x160, gap xl, button] (248 high → 298) | in flow |

Card internals (the two frames that only *look* absolute):

* `616:1342` = `Container(366, pad 32/24, r0) > Column(gap 16)`:
  label row (h3 24/32) and `Row(318, gap 16)` [plan name, pill 167x40 r**14**].
  The pill's inner `Row(gap 8, pad 8/24)` holds the two prices.
* `519:3200` = `Container(366, pad 32/24) > Column(gap 32)`: label (2 lines)
  and the date. The label box in the file is 213x64, taller than its 52-high
  parent — that is why the code uses absolute offsets today; a 2-line
  `AppText(h3, maxLines: 2)` in a Column reproduces it without them.
* `621:1221` = `Container(366, pad 12/16 or 16/12) > Column(gap 8)` with a
  76-high content frame and the `Payment State` instance.

---

## 7. Priority list

### P0 — visible defect or missing design block

1. **payment_history**: add the bottom band (`631:1288` 390x160, accent,
  text at 58,696) and the Help button (`621:1279` 195x57 at 174,765); drop the
  `SizedBox(height: 160)` stand-in (`payment_history_screen.dart:75`).
  Route currently renders one interactive node (`parity.md:26`).
2. **subscription_change / subscription_completed**: no back button at all —
  the only exit is the system back. Add the header (604:1746 / 531:1505) and
  decide on the two CTAs (604:1745 144x80 and 300:4178 180x56; both are
  suspect in the file) and on the `#B6B8CD` scrim (`300:4256`) that makes
  300:4150 a modal, not a page.
3. **LevelSelector radius**: `FigmaTokens.radiusSm` (4) at
  `level_selector.dart:30` vs r=20 in `604:1221` — 16 px corner error on
  /settings/difficulty, while the comment on line 9 repeats the wrong number.
4. **SettingsInputCard radius on the personal frames**: the molecule hard-codes
  r20 (`settings_input_card.dart:86`) but both personal frames use r=4
  (`602:1002`, `602:1012`, `602:1016`), so /settings/personal and /edit draw
  the wrong corner. Either parameterise the radius or fix the comment on
  lines 82-83 that cites 509:3079 (a *program* node).
5. **Price pill radius**: `subscription_screen.dart:91` uses `radiusSm` (4);
  `616:1337` is r=14. `parity.md:71` already records r14 — the code did not
  follow.
6. **plan_change_notice has no scroll view**: fixed 844 at `:33`; content is
  unreachable on any viewport shorter than the design. Centre the block at
  248 high (§6.3) inside a scroll + `minHeight`.

### P1 — structure, absolute content, duplication

7. **Extract `SettingsHeader`** (§6.1) and delete 11 inline copies
  (§1.2). Highest-leverage single change in the group: −11 wordmark blocks,
  −11 back buttons, −3 wrapper shapes.
8. **Extract `SettingsPage`** (§6.2) and retire the three scroll/CTA patterns
  (§3.3); make `bottomCta` opt-in so the notice/verification buttons stay in
  the flow.
9. **security_code**: convert 5 `Positioned` blocks to one Column chain
  (title 160, gap xxxl, field, gap xl, button, gap ml, link) — the frame is
  already `604:1437` VERTICAL gap 32 + `604:1436` gap 20.
10. **email / password**: move the fields (and the password hint) into the
  column; keep only the CTA floating. Removes 2 absolute content blocks each.
11. **subscription**: rebuild the two cards as `Column(gap 16/32)` with a
  `Row(gap 16)` for name + pill (§6.3); drop `_Card`'s fixed height and
  `clipBehavior: Clip.none` (`subscription_screen.dart:130-133`).
12. **payments**: remove the single-child `Stack` and `SizedBox(width: 390)`
  (`:39`); give `PaymentRow` the per-row heights 148/156/141/156/156 or
  confirm with design that 148 is canonical.
13. **program**: settle `509:3079` vs `604:1207` (140 vs 142, field 52 vs 54)
  and `509:3083`'s clipped 64 box versus `maxLines: 2`
  (`program_screen.dart:84`).

### P2 — hygiene, consistency, animation

14. Compose CTA position from `bottomInset` (65 / 58) instead of the raw tops
  723 / 730; name both.
15. Replace the remaining magic numbers with tokens: content grid
  (12/30/366, and settings' 53/162/285), `settings_screen.dart:21` row gap,
  `security_screen.dart:69` (100), `payment_history_screen.dart:75` (160).
16. Collapse `personal_info_screen.dart:33-37` (five getters, two frames) into
  one spec object or two thin screens.
17. Replace hard `\n` in strings with the box that forces the wrap:
  `security_code_screen.dart:20`, `subscription_screen.dart:26`,
  `plan_change_notice_screen.dart:18-19`.
18. Animation, in this order: keyboard-driven CTA offset (§4.1), ripple on
  the three `GestureDetector` atoms (§4.3), `AnimatedSwitcher` for
  `AppButton.isLoading` (§4.2).
19. Extend `test/autolayout_contract_test.dart` to the settings frames — today
  it covers only the four auth frames (`docs/qa/autolayout-verification.md:26`),
  which is why all of §3 drifted unnoticed. `design/figma/tools/layout.mjs`
  already prints the gap/pad/counter contract from the snapshot.
20. `info_popup_preview.dart:23` (not a screen): `Padding(30,100)` places the
  component preview; fine as a preview, but it is the only settings-group file
  with no frame-derived comment — mark it as a component preview explicitly so
  nobody measures it as a page.
