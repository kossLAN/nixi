{
  stdenv,
  cmake,
  kdePackages,
  pkg-config,
  pipewire,
  qt6,
  wayland,
  wayland-scanner,
  wlr-protocols,
}:
stdenv.mkDerivation {
  name = "utils-plugin";
  src = ./.;

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    kdePackages.kiconthemes
    qt6.qtwayland
    wayland
    pipewire
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    wayland-scanner
  ];

  cmakeFlags = [
    "-DWLR_PROTOCOLS_DIR=${wlr-protocols}/share/wlr-protocols"
  ];

  dontWrapQtApps = true;
}
