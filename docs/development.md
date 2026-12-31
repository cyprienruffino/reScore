# Developing reScore

## Building

The backend is C++ (Verovio, the score model, the converter); the frontend
is QML, run by AppLoad inside xochitl. Everything needed is in the dev
shell, `nix develop`: [reNix-devtools](https://github.com/cyprienruffino/reNix-devtools)'
shell, plus Qt SVG.

```sh
git clone --recursive https://github.com/cyprienruffino/reScore
cd reScore
nix develop
```

On a PC, with the tests:

```sh
cmake -B build-pc -G Ninja && cmake --build build-pc && ctest --test-dir build-pc
cmake --install build-pc --prefix dist-pc/rescore
QML_XHR_ALLOW_FILE_READ=1 appload-run dist-pc/rescore
```

For the tablet, as in the releases: the backend runs on the Qt that
xochitl uses. It's compiled and linked against Qt 6.10 for aarch64 from
nixpkgs, like the tablet's, which the dev shell gives. (The reNix package
brings its own Qt instead.)

```sh
cmake -B build-rm/app -G Ninja -DCMAKE_TOOLCHAIN_FILE=$RM_TOOLCHAIN_FILE -DRM_TABLET=ON
cmake --build build-rm/app
cmake --install build-rm/app --prefix dist/rescore
rm-deploy dist/rescore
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

