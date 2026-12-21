# reScoreable

A music score reader and editor for the reMarkable Paper Pro and Paper Pro
Move, as an [AppLoad](https://github.com/asivery/rm-appload) app: write
notes with the pen, edit chord charts, read and turn pages hands-free.
Reads and writes MuseScore (`.mscz`), MusicXML, MEI and iReal Pro charts;
exports PDF and MIDI. Engraving by [Verovio](https://www.verovio.org).

![Ode to Joy, on the tablet](docs/tablet.png)

## Features

### Writing and editing

- **Write with the pen**: pick a duration in the palette, touch the staff
  where the note goes; the eraser end turns notes back into rests. Measures
  stay full: a note takes the time it needs from what follows, or leaves
  rests behind, aligned to the beats. The key signature applies by itself;
  eighths and shorter are beamed by beat.
- **Select** with a finger, or with the pen after turning on the pointer
  (the first palette button). Palette buttons act on the selection:
  duration, dot, rest, accidentals, tie, chord (**+♪**: then each pen tap
  adds a pitch to the selected note), voice 1 or 2, step up or down.
- **⋯** has the rest: staccato, accent, tenuto, marcato, fermata, slurs,
  triplets, chord symbols (root, quality and bass), lyrics, tempo, section
  marks, text, dynamics; inserting, deleting, copying and pasting measures;
  segno, coda, To Coda, Fine, D.C., D.S. and their al Fine and al Coda;
  slashes (a beat each, for chord charts); measure repeats (%); repeat,
  double and final barlines; the clef, the key, and transposing the whole
  score.
- Unlimited undo and redo. Tap the title to change it and the composer.

### Notation

- **Any clef**: treble, bass, piano (grand staff), treble 8vb, bass 8vb,
  alto, tenor.
- **Transposing instruments**: a staff can be written for B♭, E♭, F or A
  instruments (⋯ → Written for), with its key and chord symbols. The score
  stays at concert pitch; what's written on that staff is read as written
  for the instrument.
- **Tablature** for 4-string bass and 6-string guitar, under a staff (**Bass
  + tab** or **Guitar + tab** for a new score, or ⋯ → Tablature): the
  staff's notes on strings and frets. Touch a string with the pen to set its
  fret, by tapping for the fret pad or writing the number on the string.
  Exported to MuseScore and MusicXML.

### Chord grid

**Grid**, at the top, shows the score's chord symbols four, six or eight
measures a row, with repeats and rehearsal marks. **Write chords in the
boxes** with the pen: `C|G` for two in a measure, `C/G` (or C over a line
over G) for a bass, or a diagonal across the box with a chord in each half;
Δ, ø and ° are read too. The eraser empties a box, a tap opens it in the
chord panel, a tap just above it sets its section mark. View sets the
measures a row and the size; the PDF export follows both.

### Reading

- **Pages**: swipe, or tap the page's edges. **Read** shows the page on the
  whole screen; tap its right or left part to turn pages.
- **Parts**: show only some staves, with or without the chord symbols, to
  read or export one player's part. **Rests joined** shows measures of rest
  in a row as one multi-measure rest.
- **Setlists**: scores in the order of a gig. **Play** reads them one after
  the other, turning from a score's last page to the next score.
- **Folders** in the score list.

### Files and sharing

- Scores are [MEI](https://music-encoding.org) files, saved after every edit
  in `~/.local/share/score/scores`.
- **Open…** imports MEI, MusicXML and MuseScore files (`.mscz`, `.mscx`,
  MuseScore 1 to 4) from the tablet, and iReal Pro charts: slashes under
  the chords, with sections, repeats, endings and directions. A playlist of
  many charts, like Jazz 1460, becomes a searchable **library** in the score
  list.
- **iReal Pro…** downloads charts over Wi-Fi: iReal Pro's main playlists in
  a tap, or the links on any web page.
- **Export** writes a PDF into My files (the staves shown, or the chord
  grid), a MuseScore, MusicXML, MEI or MIDI file into a folder of the
  tablet, or the chord grid as an iReal Pro chart.
- **Share over Wi-Fi** serves a page on the local network, at
  `http://<the tablet's address>:8080`, to download scores in any of those
  formats and to add files.

Verovio's SVG is drawn with the tablet's own Qt. The MuseScore converter is
`backend/mscz` (its README says what it keeps). An edit takes about 0.15 s,
even on long scores.

## Installing

The tablet needs [xovi](https://github.com/asivery/xovi) and
[AppLoad](https://github.com/asivery/rm-appload).

To install the latest release from a PC, with the tablet in developer mode
and connected over USB (or replace `10.11.99.1` with its address on Wi-Fi):

```sh
curl -L https://github.com/cyprienruffino/reScoreable/releases/latest/download/rescoreable-aarch64.tar.gz | ssh root@10.11.99.1 'tar -xzf - -C /home/root/xovi/exthome/appload/'
```

then tap **Reload** in AppLoad's menu, then **reScoreable**. To update, run
it again with reScoreable closed: your scores stay as they are. SSH asks for
the tablet's password, shown in its settings on the *Copyrights and
licenses* page.

Or, with [reNix](https://github.com/cyprienruffino/reNix), which builds it
from its `package.nix`, add the repo to your configuration's flake inputs:

```nix
rescoreable = { url = "git+https://github.com/cyprienruffino/reScoreable?submodules=1"; flake = false; };
```

and in its home-manager configuration:

```nix
remarkable.appload.apps.rescoreable.src = inputs.rescoreable;
```

It's tested on the Paper Pro Move; on the Paper Pro, its screens were
checked at that tablet's resolution but not on the device itself. If you
try it there, please say how it went in an
[issue](https://github.com/cyprienruffino/reScoreable/issues).

## Building

The backend is C++ (Verovio, the score model, the converter); the frontend
is QML, run by AppLoad inside xochitl. Everything needed is in the dev
shell, `nix develop`: [reNix-devtools](https://github.com/cyprienruffino/reNix-devtools)'
shell, plus Qt SVG.

```sh
git clone --recursive https://github.com/cyprienruffino/reScoreable
cd reScoreable
nix develop
```

On a PC, with the tests:

```sh
cmake -B build-pc -G Ninja && cmake --build build-pc && ctest --test-dir build-pc
cmake --install build-pc --prefix dist-pc/rescoreable
QML_XHR_ALLOW_FILE_READ=1 appload-run dist-pc/rescoreable
```

For the tablet, as in the releases: the backend runs on the Qt that
xochitl uses. It's compiled and linked against Qt 6.10 for aarch64 from
nixpkgs, like the tablet's, which the dev shell gives. (The reNix package
brings its own Qt instead.)

```sh
cmake -B build-rm/app -G Ninja -DCMAKE_TOOLCHAIN_FILE=$RM_TOOLCHAIN_FILE -DRM_TABLET=ON
cmake --build build-rm/app
cmake --install build-rm/app --prefix dist/rescoreable
rm-deploy dist/rescoreable
```

## Handwriting

`backend/handwriting/` reads the chords written in the grid: strokes are
split into glyphs, each glyph is classified by a small network, and the chord
read is the valid chord spelling that best matches the glyphs, so a misread
glyph is set right by the spelling. The network, `data/glyphs.dat`, is trained
on [EMNIST](https://www.nist.gov/itl/products-and-services/emnist-dataset)'s
handwritten letters and digits, and on generated ♯ + / – Δ ø glyphs. To
retrain it (PyTorch, a few minutes a pass), gunzip EMNIST's four
`emnist-byclass` files into a directory, then:

```sh
build-pc/prepare_glyphs <emnist directory> /tmp/glyphs
tools/train_glyphs.py /tmp/glyphs data/glyphs.dat
```

Tablature frets are read by another network of the same kind, on EMNIST's
digits only, `data/digits.dat`:

```sh
build-pc/prepare_glyphs --digits <emnist directory> /tmp/digits
GLYPHS=digits tools/train_glyphs.py /tmp/digits data/digits.dat
```

`build-pc/read_chords data/glyphs.dat <width> <height> < strokes` reads
strokes from a file, a stroke per line (`x,y x,y …`).

## How it works

- `backend/engraver.cpp`: Verovio lays the score out in pages of the
  screen's size and renders them as SVG, which Qt's SVG renderer draws into
  page images and into PDFs. Qt's renderer only handles SVG Tiny, so the SVG
  is adapted first (nested `<svg>` and `<tspan>`s). After an edit, only the
  page being edited is engraved, with the layout's line breaks, while the
  whole score is laid out again on another core.
- `backend/main.cpp`: the AppLoad backend. Pages and the positions of their
  notes are written to `/tmp/score`.
- `ui/main.qml`: the frontend.
- `backend/score.cpp`: the score model: editing commands on the MEI, undo.
- `backend/share.cpp`: the Wi-Fi page.
- `backend/mscz/`: MEI ↔ MuseScore conversion.
- Tests: `ctest` in `build-pc` (the score model, page layouts, the MuseScore
  converter); `build-pc/render` renders an MEI file like the app does.

### Pitfalls

- The backend's main loop is `poll()`, not Qt's: anything asynchronous from
  Qt (`QNetworkAccessManager`) runs on a thread with its own `QEventLoop`.
- An edit command that returns no selection is taken as "nothing changed":
  no save, no redraw. Edits that select nothing return the current
  selection.
- Qt sets the C locale: SVG numbers aren't written with `std::to_string` or
  read with `sscanf`.
- Verovio: a `pgHead` needs `func="first"` or `"all"`; an excerpt can't hide
  a meter (it's stripped); excerpts after the first system need `labelAbbr`.
- Chord spellings shown differently from how they're written (Δ, ø and °
  without the 7) are in `Score::shownChord`: the grid's JSON has both
  `text`, as shown, and `symbol`, as written.

## License

GPL-3.0 (see `LICENSE`). Verovio, in `third_party/verovio`, is LGPL-3.0.
Some converter tests use files from [MuseScore](https://github.com/musescore/MuseScore)'s
own tests (GPL-3.0); `tests/mscz/musescore/files.txt` lists them.
