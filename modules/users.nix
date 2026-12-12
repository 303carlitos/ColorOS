{ config, pkgs, ...}:

{
  users.users.carlos = {
    isNormalUser = true;
    description = "Carlos";
    extraGroups = [
      "networkmanager" "wheel" "audio" "video" "dialout" "uucp"
      "i2c"
    ];
  };
  users.defaultUserShell = pkgs.fish;
}
