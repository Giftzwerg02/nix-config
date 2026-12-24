{
  clangStdenv,
  copyDesktopItems,
  fetchFromGitHub,
  freetype,
  lib,
  libGL,
  libllvm,
  libx11,
  libxext,
  libxfixes,
  libxrandr,
  makeDesktopItem,
  makeWrapper,
  zenity,
}:

clangStdenv.mkDerivation (finalAttrs: {
  pname = "raddebugger";
  version = "0.9.30-alpha";

  src = fetchFromGitHub {
    owner = "EpicGames";
    repo = "raddebugger";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uC3PjxgEe/XrVn73+q2SOQElQ+C6i62ybBXhyegfjlc=";
  };

  outputs = [
    "out"
    "dev"
    "doc"
  ];

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    copyDesktopItems
    makeWrapper
  ];

  buildInputs = [
    freetype
    libGL
    libx11
    libxext
    libxfixes
    libxrandr
  ];

  env.RADDBG_GIT_HASH = finalAttrs.src.tag;

  postPatch = ''
    patchShebangs build.sh
  '';

  buildPhase = ''
    runHook preBuild
    ./build.sh clang release raddbg raddbg_non_graphical raddbg_server radlink radbin
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp build/raddbg $out/bin/
    cp build/raddbg_non_graphical $out/bin/
    cp build/raddbg_server $out/bin/
    cp build/radlink $out/bin/
    cp build/radbin $out/bin/
    mkdir -p $out/share/icons/hicolor/256x256/apps
    cp data/logo.png $out/share/icons/hicolor/256x256/apps/raddbg.png
    mkdir -p $out/include
    cp src/lib_raddbg_markup/raddbg_markup.h $out/include/
    mkdir -p $out/share/doc/raddebugger
    cp build/raddbg_readme.md $out/share/doc/raddebugger/
    cp CHANGELOG.md $out/share/doc/raddebugger/
    runHook postInstall
  '';

  postFixup = ''
    for prog in $out/bin/*; do
      wrapProgram $prog --suffix PATH : ${
        lib.makeBinPath [
          libllvm
          zenity
        ]
      }
    done
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "raddbg";
      desktopName = "RAD Debugger";
      genericName = "Debugger";
      comment = "A native, user-mode, multi-process, graphical debugger";
      exec = "raddbg %U";
      icon = "raddbg";
      categories = [
        "Development"
        "Debugger"
      ];
      terminal = false;
      startupNotify = true;
      startupWMClass = "RADDBG";
    })
  ];

  meta = {
    description = "Native, user-mode, multi-process, graphical debugger";
    homepage = "https://github.com/EpicGames/raddebugger";
    changelog = "https://github.com/EpicGames/raddebugger/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "raddbg";
    maintainers = with lib.maintainers; [
      atomicptr
      mithicspirit
    ];
  };
})
