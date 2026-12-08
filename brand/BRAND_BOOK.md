# ديوانك · Diwenek — Brand Book v1.0

> «ديوانُك في جيبك» — *Your diwan, in your pocket.*

---

## 1. Positioning

**For** young Arabic speakers (18–35) who meet poetry in short videos and screenshots, and for classical-poetry lovers who want to keep it,
**Diwenek is** the personal diwan that turns any verse you see or hear into a beautifully typeset card you keep, organize and share.
**Unlike** notes apps, screenshots and generic quote makers, Diwenek understands Arabic prosody: it separates صدر and عجز, respects diacritics, and lays verses out the way a real diwan does.

**Brand promise:** every verse you love, preserved with the dignity it deserves.

### Personality (4 traits)

| Trait | Means | Doesn't mean |
|---|---|---|
| **Eloquent (بليغ)** | precise, beautiful Arabic; classical references used lightly | pompous, archaic, hard to read |
| **Warm (دافئ)** | personal ("ديوانك" = *your* diwan), encouraging | cutesy, emoji-heavy |
| **Modern-classical** | manuscript heritage expressed with clean, contemporary UI | nostalgic kitsch, fake parchment textures |
| **Calm (هادئ)** | generous whitespace, few colors, slow, gentle motion | flashy, gamified, loud |

### Voice in one line
Speak like a cultured friend who loves poetry: short Modern Standard Arabic sentences, no slang in UI, a poetic touch only in empty states and celebrations.

---

## 2. Logo system

### Concept: «الدال والبيت» (the Dal and the Verse)
- **د (Dal)**: the first letter of ديوان and ديوانك, drawn from **Amiri Bold**, a Naskh face rooted in the Bulaq press tradition of printed diwans.
- **Two gold bars** under the letter: the two hemistichs of a verse (صدر | عجز) separated by the caesura. This is the core of what the app does.
- A gold *dot* was explicitly rejected, because a dot above Dal reads as **ذ**.

### Components (`brand/logo/`)
| File | Use |
|---|---|
| `diwenek-icon.svg` | App icon / store icon (full-bleed ink square, 1024 px) |
| `diwenek-adaptive-foreground.svg` | Android adaptive icon foreground (content inside the 66/108 safe zone) |
| `diwenek-monochrome.svg` | Android 13+ themed icon, single colour |
| `diwenek-glyph-ink.svg` | Symbol on light backgrounds |
| `diwenek-splash.svg` | Splash screen symbol (paper on ink) |
| `diwenek-wordmark-ink.svg` / `-paper.svg` | Wordmark «ديوانك» in Amiri Bold (horizontal contexts) |
| `generate_logo.py`, `extract_glyph.py` | Source: regenerate everything from the bundled font |

**Lockup:** symbol on the right, wordmark on the left (RTL reading order). Gap = width of one gold bar.

### Rules
- **Clear space:** at least the height of the gold bars × 3 on every side.
- **Minimum size:** symbol 24 px; wordmark 64 px wide.
- **Legibility:** tested at 48 px launcher size and 16 px favicon size.
- **Single colour:** the monochrome version must always work (embossing, themed icons, watermark).
- **Don't:** add a dot above the Dal, outline it, add gradients or shadows, rotate it, recolor the bars anything but gold/mono, or set the wordmark in another font.

---

## 3. Colour system

Five core colours plus semantics. Ink and Paper make up about 85% of every surface.

| Token | Name | Hex | RGB | Role |
|---|---|---|---|---|
| `ink` | حبر · Midnight Ink | `#13235B` | 19,35,91 | Primary. Brand, headers, primary buttons (light mode) |
| `paper` | ورق · Parchment | `#F7F2E7` | 247,242,231 | Light background (warm, manuscript-like) |
| `gold` | ذهب · Illumination Gold | `#D4A64A` | 212,166,74 | Accent: ornaments, Pro badge, verse divider. **Never body text on light** |
| `goldText` | ذهب داكن | `#7F5F17` | 127,95,23 | Gold for text/icons on light backgrounds |
| `lapis` | لازورد · Lapis | `#8FA6FF` | 143,166,255 | Primary in dark mode |
| `night` | ليل · Night Diwan | `#0B1026` | 11,16,38 | Dark background |
| `nightSurface` | | `#151B38` | 21,27,56 | Dark cards/surfaces |
| `text` | | `#1C1B22` | 28,27,34 | Body text on paper |
| `muted` | | `#6B6577` | 107,101,119 | Secondary text on paper |
| `surface` | | `#FFFFFF` | | Cards on paper |

Semantic: success `#276B4E` · warning `#9A5B00` · error `#B3261E` · info = ink.

### Contrast (WCAG 2.x)
| Pair | Ratio | Result |
|---|---|---|
| ink on paper | 13.25:1 | AAA |
| ink on white | 14.8:1 | AAA |
| text on paper | 15.3:1 | AAA |
| muted on paper | 5.01:1 | AA |
| gold on ink | 6.59:1 | AA (icon/large) |
| gold on night | 8.38:1 | AAA |
| lapis on night | 8.12:1 | AAA |
| error on paper | 5.85:1 | AA |

**Allowed pairings:** paper on ink · ink on paper · gold on ink/night · lapis on night.
**Disallowed:** gold on paper/white for text (1.9:1) · lapis on paper · ink on night.

Colour is never the only signal: Pro features also carry a ✦ badge and a label.

### Card palette (user content)
Card backgrounds offered in the editor: Paper, White, Ink, Night, Sand `#E9DFC7`, Olive `#3E4A2F`, Rose `#F3E1DD`, Turquoise `#0F4C5C`. Text colour auto-switches to ink or paper for contrast.

---

## 4. Typography

All fonts are **SIL Open Font License**, bundled in `assets/fonts/` (no runtime downloads, so exports render identically offline).

| Role | Font | Weights | Use |
|---|---|---|---|
| UI / body | **Cairo** | 400, 600, 700 | All interface text, buttons, labels |
| Display / poetry | **Amiri** | 400, 700 | Page titles, verse text, wordmark |
| Pro poetry fonts | Scheherazade New, Noto Naskh Arabic, Aref Ruqaa, Reem Kufi, Lateef | 400, 700 | Card designer only |

**Type scale (UI, Cairo):** 12 caption · 14 body-sm · 16 body · 18 title-sm · 22 title (Amiri) · 28 headline (Amiri) · 34 display (Amiri).
**Line height:** UI 1.4 · verse 1.8–2.2 (Arabic ascenders and diacritics need room).
**Fallback:** system Noto Naskh Arabic / Geeza Pro.

---

## 5. Iconography

- Material Symbols **Rounded**, outline by default and filled for the selected state. 24 px grid, 2 px stroke.
- Brand-specific glyphs (verse, diwan, quill) follow the same rounded 2 px style.
- Pro marker: ✦ (four-point star) in gold.

## 6. Imagery & illustration

- **No stock photography.** The product's imagery *is* the poetry card.
- Illustrations (empty states, onboarding): flat, ink-line on paper, with one gold accent. Motifs: open book, inkwell, crescent, geometric girih borders used sparingly.
- Reject: fake parchment textures, desert/camel clichés, generic "AI sparkle" imagery.

## 7. Motion

| Token | Duration | Curve | Use |
|---|---|---|---|
| fast | 120 ms | easeOut | taps, toggles |
| medium | 240 ms | easeOutCubic | page transitions, sheets |
| slow | 480 ms | easeInOutCubic | brand moments |

- **Signature moment:** after extraction, verses appear line by line (sadr, then ajuz) with a 60 ms stagger, like ink settling.
- **Splash:** the Dal fades in and the gold bars draw outward from the caesura (≤ 900 ms).
- Respect *reduce motion*: disable the stagger and use cross-fades.

## 8. Applications checklist
- [x] Android adaptive and themed icon, iOS icon
- [x] Splash (ink background, paper Dal, gold bars)
- [x] In-app theme (light = paper/ink, dark = night/lapis)
- [x] Card watermark (free tier): small monochrome lockup at 40% opacity
- [x] Play Store feature graphic 1024×500 (`store/graphics/feature-graphic.svg`): ink background, wordmark in paper, a sample card at an angle
- [ ] Social avatar: `diwenek-icon.svg`
