{
  inputs,
  outputs,
  config,
  ...
}: {
  imports = [
    inputs.nixvim.homeModules.nixvim
    inputs.betterfox.homeModules.betterfox
    ./you-definitely-want-this.nix
  ];

  nixpkgs = {
    overlays = [
      outputs.overlays.additions
      outputs.overlays.modifications
      outputs.overlays.unstable-packages
    ];
    config = {
      allowUnfree = true;
      # Workaround for https://github.com/nix-community/home-manager/issues/2942
      allowUnfreePredicate = _: true;
    };
  };

  setup-this-thing = {
    enable = true;
    wallpapers-map = {
      "DVI-D-1" = ./imgs/left.jpg;
      "DP-2" = ./imgs/middle.jpg;
      "DP-3" = ./imgs/right.jpg;
    };
    nixosConfigName = "pc";
    hmConfigName = "benjamin@pc";
  };

  home.username = "benjamin";
  home.homeDirectory = "/home/benjamin";
  home.pointerCursor.enable = true;

  programs.home-manager.enable = true;

  programs.command-not-found.enable = false;
  programs.nix-index.enable = true;

  systemd.user.startServices = "sd-switch";

  # legacy stateVersion stuff
  programs.git.signing.format = null;
  programs.librewolf.configPath = "${config.xdg.configHome}/librewolf/librewolf";
  programs.nushell.loadSessionVariables = true;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "23.11";
}
