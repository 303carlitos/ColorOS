{ ... }:

{
  programs.ryoku = {
    enable = true;
    defaultCompositor = "hyprland";
    browser = null;
    shell = "fish";
    oniHelper.enable = true;

    apps = {
      ryomanager.enable = true;
      ryoni.enable = true;
      ryotunes.enable = true;
      ryoport.enable = true;
    };

    optionalApps = [
      "prompt"
      "bash-edit"
      "fastfetch"
      "yazi"
      "cli-tools"
      "git-tools"
      "pavucontrol"
      "songrec"
      "openrgb"
      "upscale"
      "localsend"
      "gamescope"
      "gamemode"
      "mangohud"
      "vm"
      "docker"
      "flatpak"
      "go"
      "pytools"
      "mise"
    ];
  };
}
