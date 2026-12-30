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
    mint-themes
    mint-y-icons
    mint-x-icons
    mint-l-theme
    mint-l-icons
    mint-cursor-themes

    # --- Aplicaciones de escritorio ---
    kitty
    kdePackages.dolphin
    kdePackages.ark
    cliphist wl-clipboard
    brightnessctl
    playerctl
    glib
    gsettings-desktop-schemas
    adw-gtk3
    orchis-theme
    kdePackages.qt6ct
    kdePackages.plasma-integration
    darkly
    wf-recorder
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
