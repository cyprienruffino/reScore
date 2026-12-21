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

You need a reMarkable Paper Pro or Paper Pro Move in developer mode, with
[xovi](https://github.com/asivery/xovi) and
[AppLoad](https://github.com/asivery/rm-appload) installed. reScoreable is
built for the Paper Pro family, against the tablet's Qt 6.10. It's tested on
the Paper Pro Move; on the Paper Pro, its screens were checked at that
tablet's resolution but not on the device itself. If you try it there,
please say how it went in an
[issue](https://github.com/cyprienruffino/reScoreable/issues).

1. Download `rescoreable-<version>-aarch64.tar.gz` from the
   [releases](https://github.com/cyprienruffino/reScoreable/releases).
2. Copy it to the tablet and unpack it into AppLoad's folder (over USB, the
   tablet is `10.11.99.1`):
   ```sh
   scp rescoreable-*-aarch64.tar.gz root@10.11.99.1:
   ssh root@10.11.99.1 'tar -xzf rescoreable-*-aarch64.tar.gz -C /home/root/xovi/exthome/appload/'
   ```
3. On the tablet, open AppLoad and tap **Reload**, then **reScoreable**.

To update, do the same with the new release, with reScoreable closed.

## With reNix

[reNix](https://github.com/cyprienruffino/reNix) builds and installs it, from
its `package.nix`. In your config's flake inputs:

```nix
rescoreable = { url = "git+https://github.com/cyprienruffino/reScoreable?submodules=1"; flake = false; };
```

and in its home-manager configuration:

```nix
remarkable.appload.apps.rescoreable.src = inputs.rescoreable;
```

## Building

The backend is C++ (Verovio, the score model, the converter); the frontend
is QML, run by AppLoad inside xochitl. The tablet build compiles against Qt
6 headers from the PC and links against the tablet's own Qt libraries,
which `scripts/fetch-sysroot.sh` copies from it over ssh; the backend then
runs on the Qt that xochitl uses.

```sh
git clone --recursive https://github.com/cyprienruffino/reScoreable
cd reScoreable
```

### With Nix

In `nix develop` ([remarkable-appload-devtools](https://github.com/cyprienruffino/remarkable-appload-devtools)'
dev shell, plus Qt SVG):

```sh
# On a PC
cmake -B build-pc -G Ninja && cmake --build build-pc
cmake --install build-pc --prefix dist-pc/rescoreable
QML_XHR_ALLOW_FILE_READ=1 appload-run dist-pc/rescoreable

# For the tablet
scripts/fetch-sysroot.sh
cmake -B build-rm/app -G Ninja -DCMAKE_TOOLCHAIN_FILE=$RM_TOOLCHAIN_FILE -DRM_TABLET=ON
cmake --build build-rm/app
cmake --install build-rm/app --prefix dist/rescoreable
rm-deploy dist/rescoreable
```

### Without Nix

You need an aarch64 cross compiler (GCC 13 or newer), CMake, Ninja, and Qt 6
(up to 6.10) with Qt SVG for the headers and `rcc`. On Debian 13 or Ubuntu
24.04:

```sh
sudo apt install g++-aarch64-linux-gnu cmake ninja-build qt6-base-dev qt6-base-dev-tools qt6-svg-dev
```

Then, with the tablet reachable over ssh as `root@10.11.99.1`:

```sh
scripts/fetch-sysroot.sh root@10.11.99.1
cmake -B build-rm/app -G Ninja -DCMAKE_TOOLCHAIN_FILE=cmake/aarch64-linux-gnu.cmake -DRM_TABLET=ON \
    -DQT_HEADERS=/usr/include/x86_64-linux-gnu/qt6 -DRCC_EXECUTABLE=/usr/lib/qt6/libexec/rcc
cmake --build build-rm/app
cmake --install build-rm/app --prefix dist/rescoreable
scp -r dist/rescoreable root@10.11.99.1:/home/root/xovi/exthome/appload/
```

and tap **Reload** in AppLoad. Elsewhere:

- `QT_HEADERS` is the folder holding `QtCore`, `QtGui`… (`qmake6 -query
  QT_INSTALL_HEADERS` tells it). If Qt SVG's headers are in another folder,
  add `-DQT_SVG_HEADERS=…`.
- `rcc` is in Qt's `libexec` folder (`qmake6 -query QT_INSTALL_LIBEXECS`).
- Another cross compiler: `-DRM_CROSS_PREFIX=aarch64-none-linux-gnu-` for
  `aarch64-none-linux-gnu-g++`, for instance.

The tests run on a PC: `cmake -B build-pc -G Ninja && cmake --build build-pc
&& ctest --test-dir build-pc` (needs Qt 6 with Qt SVG for the PC).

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
