{ config, pkgs, ...}:

{
  users.users.carlos = {
    isNormalUser = true;
    description = "Carlos";
    extraGroups = [
      "networkmanager" "wheel" "audio" "video" "input" "dialout" "uucp"
      "i2c"
      "libvirtd"
      "uinput"
    ];
  };
  users.defaultUserShell = pkgs.fish;
}

