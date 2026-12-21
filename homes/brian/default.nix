{
  pkgs,
  inputs,
  config,
  ...
}:
{
  imports = [
    ./mime-apps.nix
    ../../modules/home-manager
  ];

  programs.firefox.enable = true;
  programs.nixcord = {
    enable = true;
    discord.electron = {
      enable = true;
      clientMod = "vencord";
    };
  };

  assertions = [
    {
      assertion =
        config.programs.nixcord.finalPackage ? discord
        && builtins.pathExists "${config.programs.nixcord.finalPackage.discord}/bin/discord";
      message = "nixcord finalPackage.discord no longer provides bin/discord - Discord would vanish from PATH again";
    }
  ];

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  home.packages = with pkgs; [
    # util
    pkg-config
    nixfmt
    nano
    nerd-fonts.monaspace
    ffmpeg
    krabby
    bubblemail
    playerctl
    # desktop apps
    inputs.subtui.packages.${pkgs.system}.subtui
    mpv
    pkgs.unstable.obsidian
    evolution
    godot-mono
    bitwarden-desktop
    # coding
    uv
    ruff
    prek
    nodejs_22
    pkgs.mistral-vibe
  ];

  programs.git = {
    enable = true;
    settings = {
      core.editor = "nano";
      user = {
        name = "Brian Xu";
        email = "brian@brian-xu.com";
      };
      url."git@github.com:".insteadOf = "https://github.com/";
      push.autoSetupRemote = true;
    };
  };

  home.stateVersion = "26.11"; # Please read the comment before changing.
}
