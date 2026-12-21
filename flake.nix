{
  description = "reScoreable: a music score editor for the reMarkable Paper Pro Move";

  inputs.remarkable-sdk.url = "github:cyprienruffino/reNix-devtools";

  outputs = { remarkable-sdk, ... }:
    let
      nixpkgs = remarkable-sdk.inputs.nixpkgs;
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system} system);
    in
    {
      devShells = forAllSystems (pkgs: system:
        let
          # The tablet build links against nixpkgs' aarch64 Qt (6.10, like the
          # tablet's, from the binary cache) and runs on the tablet's own.
          tabletQt = nixpkgs.legacyPackages.aarch64-linux.qt6;
          tabletQtLibs = pkgs.runCommand "rescoreable-tablet-qt" { } ''
            mkdir $out
            ln -s ${tabletQt.qtbase}/lib/libQt6{Core,Gui,Network}.so.6 ${tabletQt.qtsvg}/lib/libQt6Svg.so.6 $out/
          '';
        in
        {
        # The SDK's shell, plus Qt SVG. The tablet build compiles against
        # these Qt headers (6.10, like the tablet's Qt).
        default = pkgs.mkShell {
          inputsFrom = [ remarkable-sdk.devShells.${system}.default ];
          packages = [ pkgs.qt6.qtsvg ];
          QT_HEADERS = "${pkgs.qt6.qtbase}/include";
          QT_SVG_HEADERS = "${pkgs.qt6.qtsvg}/include";
          RM_TABLET_QT = tabletQtLibs;
          inherit (remarkable-sdk.devShells.${system}.default)
            RM_TOOLCHAIN_FILE NIX_DONT_SET_RPATH_aarch64_unknown_linux_gnu NIX_NO_SELF_RPATH
            RCC_EXECUTABLE QT_PLUGIN_PATH QML2_IMPORT_PATH;
          shellHook = remarkable-sdk.devShells.${system}.default.shellHook or "";
        };
      });
    };
}
