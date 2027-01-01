# reScore

A music score reader and editor for the reMarkable Paper Pro and Paper Pro
Move: write notes with the pen, edit chord charts, and turn pages
hands-free. Opens and saves MuseScore, MusicXML, MEI and iReal Pro charts;
exports PDF and MIDI.

![Ode to Joy, on the tablet](docs/tablet.png)

## Features

- **Write with the pen**: pick a duration, touch the staff where the note
  goes. The eraser turns notes back into rests.
- **Edit**: accidentals, ties, chords, two voices, articulations, slurs,
  triplets, chord symbols, lyrics, dynamics, repeats and codas, clefs, keys,
  transposing. Unlimited undo.
- **Any clef**, transposing instruments (B♭, E♭, F, A), and tablature for
  bass and guitar.
- **Chord grid**: write chords in the boxes with the pen, export the grid as
  a PDF or an iReal Pro chart.
- **Read**: full-screen pages, turned with a tap; parts for one player;
  multi-measure rests; setlists played one score after the other.
- **Files**: open MuseScore (`.mscz`, `.mscx`), MusicXML, MEI and iReal Pro
  charts, and whole iReal Pro playlists as a searchable library. Export
  PDF, MIDI, MuseScore, MusicXML or MEI.
- **Share over Wi-Fi**: a page to download scores and add files from a
  browser, at the address the app shows (it carries a key, new each time).

Tested on the Paper Pro Move. On the Paper Pro, the screens were checked at
its resolution but not on the device: if you try it there, please say how
it went in an [issue](https://github.com/cyprienruffino/reScore/issues).

## Install

You need a tablet in developer mode, with
[xovi](https://github.com/asivery/xovi) and
[AppLoad](https://github.com/asivery/rm-appload). The easiest way to get
them is [Vellum](https://github.com/vellum-dev/vellum-cli):
`vellum add appload`.

Then, from a PC, with the tablet connected over USB (or use its Wi-Fi
address instead of `10.11.99.1`):

```sh
curl -L https://github.com/cyprienruffino/reScore/releases/latest/download/rescore-aarch64.tar.gz | ssh root@10.11.99.1 'tar -xzf - -C /home/root/xovi/exthome/appload/'
```

and tap **Reload** in AppLoad's menu. SSH asks for the tablet's password,
shown in Settings, on the *Copyrights and licenses* page.

- **Update**: run the same command, with reScore closed.
- **Uninstall**: `ssh root@10.11.99.1 rm -r /home/root/xovi/exthome/appload/rescore`.

### With reNix

If you use [reNix](https://github.com/cyprienruffino/reNix), add the repo
to your configuration's flake inputs:

```nix
rescore = { url = "git+https://github.com/cyprienruffino/reScore?submodules=1"; flake = false; };
```

and the app to its home-manager configuration:

```nix
remarkable.appload.apps.rescore.src = inputs.rescore;
```

## Your scores

Scores are saved after every edit in `~/.local/share/score/scores` on the
tablet. Updating or uninstalling the app leaves them there.

## Building

See [docs/development.md](docs/development.md).

## License

GPL-3.0 (see `LICENSE`). Engraving by [Verovio](https://www.verovio.org),
in `third_party/verovio`, LGPL-3.0. Some converter tests use files from
[MuseScore](https://github.com/musescore/MuseScore)'s own tests (GPL-3.0);
`tests/mscz/musescore/files.txt` lists them.
