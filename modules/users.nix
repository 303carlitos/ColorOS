{ config, pkgs, ...}:

{
  users.groups.ntsync = { };

  users.users.carlos = {
    isNormalUser = true;
    description = "Carlos";
    extraGroups = [
      "networkmanager" "wheel" "audio" "video" "dialout" "uucp"
      "i2c" "ntsync"
    ];
  };
  users.defaultUserShell = pkgs.fish;
}
