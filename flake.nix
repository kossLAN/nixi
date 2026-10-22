{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    quickshell = {
      url = "github:outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    qtengine = {
      url = "github:kossLAN/qtengine";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;

      forEachSystem =
        fn:
        lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
          system: fn system nixpkgs.legacyPackages.${system}
        );
    in
    {
      formatter = forEachSystem (_: pkgs: pkgs.nixfmt-tree);

      packages = forEachSystem (
        system: pkgs:
        let
          inherit (self.packages.${system}) quickshell nixiutils;

          qtModules = with pkgs; [
            nixiutils
            inputs.qtengine.packages.${system}.default

            qt6.qtwayland
            qt6.qt5compat
            qt6.qtdeclarative

            kdePackages.qqc2-desktop-style
            kdePackages.qqc2-breeze-style
            kdePackages.breeze
            kdePackages.kirigami.unwrapped
            kdePackages.kguiaddons
            kdePackages.sonnet
          ];
        in
        {
          default = self.packages.${system}.nixi;

          quickshell = inputs.quickshell.packages.${system}.default.override {
            withJemalloc = true;
            withQtSvg = true;
            withWayland = true;
            withX11 = false;
            withPipewire = true;
            withPam = true;
            withHyprland = true;
          };

          nixiutils = pkgs.callPackage ./utils { };

          # For the purposes of testing my shell, you will need qtengine, this wrapper will run it qtengine
          # for the sake of styling but obviously this isn't permanently installed.
          nixi =
            pkgs.runCommand "nixi"
              {
                nativeBuildInputs = [ pkgs.makeWrapper ];
                meta.mainProgram = "nixi";
              }
              ''
                makeWrapper ${lib.getExe quickshell} $out/bin/nixi \
                  --add-flags "--path ${./shell}" \
                  --prefix QML2_IMPORT_PATH : ${lib.makeSearchPath pkgs.qt6.qtbase.qtQmlPrefix qtModules} \
                  --prefix QT_PLUGIN_PATH : ${lib.makeSearchPath pkgs.qt6.qtbase.qtPluginPrefix qtModules} \
                  --set-default QT_QPA_PLATFORMTHEME qtengine \
                  --suffix PATH : ${lib.makeBinPath [ pkgs.brightnessctl ]}
              '';
        }
      );
    };
}
