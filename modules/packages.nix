{ pkgs, ... }:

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

  # KDE (con sus servicios y reglas de firewall)
  programs.kdeconnect.enable = true;
  programs.partition-manager.enable = true;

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
    # --- Sistema y terminal ---
    git
    vim
    wget
    curl
    unzip
    pciutils
    usbutils
    sbctl
    yq
    fastfetch
    python3
    jdk25-custom

    # --- Aplicaciones ---
    brave
    equibop
    spotify
    vlc
    ringracers
    en-croissant
    stockfish
    cava
    audacity_3
    mistral-vibe
    krita

    # --- KDE ---
    kdePackages.ark
    kdePackages.dolphin
    kdePackages.dolphin-plugins
    kdePackages.ffmpegthumbs
    kdePackages.filelight
    kdePackages.gwenview
    kdePackages.kate
    kdePackages.kcalc
    kdePackages.kdegraphics-thumbnailers
    kdePackages.kdenlive
    kdePackages.kdeplasma-addons
    kdePackages.kfind
    kdePackages.kio-admin
    kdePackages.kio-extras
    kdePackages.kio-fuse
    kdePackages.konsole
    kdePackages.okular
    kdePackages.plasma-browser-integration
    kdePackages.plasma-firewall
    kdePackages.plasma-systemmonitor
    kdePackages.plasma-vault
    kdePackages.print-manager
    kdePackages.spectacle
    darkly

    # --- Utilidades ---
    wl-clipboard
    playerctl
    glib
    gsettings-desktop-schemas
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
