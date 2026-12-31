{ config, pkgs, inputs, ... }:

{
  fonts.packages = with pkgs; [
    noto-fonts-color-emoji
    liberation_ttf
    inter
    fira-code
    material-symbols
    nerd-fonts.jetbrains-mono
  ];

  # Shell
  programs.fish.enable = true;

  environment.pathsToLink = [ "/share/gsettings-schemas" ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      SDL2
      sdl3
      glew
      libGL
      libx11
      libxext
      libxrandr
      libxcursor
      libxfixes
      libxi
      icu
      libvlc
      openal
      libxinerama
      libxrender
      libxtst
      libxkbcommon
      alsa-lib
      libpulseaudio
      libdrm
      libgbm
      libxcb
      libudev0-shim
      zlib
    ];
  };

  # ---------------------------------------------------------------------------
  # PAQUETES
  # ---------------------------------------------------------------------------
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
    unzip
    pciutils
    usbutils
    sbctl
    brave
    chromium # dependencia de ryoni
    spotify
    blender
    ringracers
    yq
    (python3.withPackages (ps: with ps; [
      pyserial
      argcomplete
    ]))
    arduino-ide
    jdk25-custom
    xrandr
    mpv
    vlc
    qview
    equibop
    en-croissant
    stockfish
    gnuchess
    mistral-vibe
    mpvpaper
    fastfetch
    kdePackages.ark
    kdePackages.calligra
    kdePackages.discover
    kdePackages.dolphin
    kdePackages.dolphin-plugins
    kdePackages.elisa
    kdePackages.falkon
    kdePackages.ffmpegthumbs
    kdePackages.filelight
    kdePackages.gwenview
    kdePackages.kate
    kdePackages.k3b
    kdePackages.kcalc
    kdePackages.kcharselect
    kdePackages.kclock
    kdePackages.kcolorchooser
    kdePackages.kdegraphics-thumbnailers
    kdePackages.kdenetwork-filesharing
    kdePackages.kdenlive
    kdePackages.kdeconnect-kde
    kdePackages.kfind
    kdePackages.kget
    kdePackages.kleopatra
    kdePackages.kio-admin
    kdePackages.kio-extras
    kdePackages.kio-fuse
    kdePackages.kmail
    kdePackages.kmix
    kdePackages.korganizer
    kdePackages.konsole
    kdePackages.konversation
    kdePackages.krdc
    kdePackages.krfb
    kdePackages.kwalletmanager
    kdePackages.kinfocenter
    kdePackages.kdeplasma-addons
    kdePackages.okular
    kdePackages.partitionmanager
    kdePackages.plasma-browser-integration
    kdePackages.plasma-firewall
    kdePackages.plasma-systemmonitor
    kdePackages.plasma-vault
    kdePackages.print-manager
    kdePackages.spectacle
    kdePackages.systemsettings
    kdePackages.yakuake
    krita

    # --- Aplicaciones de escritorio ---
    cliphist 
    wl-clipboard
    brightnessctl
    playerctl
    glib
    gsettings-desktop-schemas
    darkly
    ffmpeg
    imagemagick
    img2pdf
    tesseract5
    
    # --- Wine y compatibilidad Windows ---
    wineWow64Packages.stagingFull
    winetricks
    dxvk.out
    cabextract
    _7zz
    samba
    vulkan-tools
  ];
}
