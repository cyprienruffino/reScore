# reScoreable: sheet music and chord grids, written with the pen. Its
# backend renders scores with Qt (offscreen): here it brings its own Qt,
# rather than linking against the tablet's (the RM_TABLET build).
#
# For reNix (https://github.com/cyprienruffino/reNix), which calls it with
# callPackage: mkAppLoadApp is reNix's builder of AppLoad apps, and src this
# repo, as the config's flake input. The result is the app's folder.
{ mkAppLoadApp, src, qt6, ... }:

mkAppLoadApp {
  inherit src;
  buildInputs = [ qt6.qtbase qt6.qtsvg ];
  dontWrapQtApps = true; # AppLoad starts backend/entry itself; Qt's own plugins suffice
}
