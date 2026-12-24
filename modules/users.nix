{ config, pkgs, ...}:

{
  users.groups.ntsync = { };

  users.users.juandi = {
    isNormalUser = true;
    description = "Juandi";
    extraGroups = [
      "networkmanager" "wheel" "audio" "video" "dialout" "uucp" "input"
      "i2c" "ntsync"
    ];
  };
  users.defaultUserShell = pkgs.fish;
}
