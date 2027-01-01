{pkgs, ...}: {
  raddbg = pkgs.callPackage ./raddbg { };
  odin = pkgs.callPackage ./odin { };
}
