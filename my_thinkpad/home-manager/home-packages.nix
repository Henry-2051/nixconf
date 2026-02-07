{ pkgs, ... }: {
  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    # Packages in each category are sorted alphabetically
    chromium
    pciutils
    # kdePackages.okular
    gnutar
    neovim
    bitwarden-desktop
    tldr
    tree-sitter
    # clangStdenv
    # cargo
    libreoffice-fresh
    gimp3-with-plugins
    # krita
    neovim-remote
    pandoc
    flameshot
    remmina
    freerdp
    iperf
    bat
    piper
    # blender
    cmatrix
    foot
    foliate
    nnn

    qbittorrent

    python312
    ghc
    cpu-x
    lm_sensors

    # kdePackages.dolphin
    docker
    # mullvad-vpn
    # clang-tools

    # Desktop apps
    imv
    mpv
    # obs-studio
    pavucontrol
    # teams-for-linux
    # telegram-desktop
    nemo

    # CLI utils
    bc
    bottom
    cliphist
    ffmpeg
    ffmpegthumbnailer
    fzf
    git-graph
    hyprpicker
    ntfs3g
    mediainfo
    microfetch
    playerctl
    ripgrep
    silicon
    udisks
    ueberzugpp
    w3m
    wget
    wl-clipboard
    xclip
    wtype
    dust
    rsync
    htop btop
    # Coding stuff
    lua

    # WM stuff
    # libsForQt5.xwaylandvideobridge
    # libnotify
    # xdg-desktop-portal-gtk
    # xdg-desktop-portal-hyprland

    # Other
    bemoji
    nix-prefetch-scripts

    xournalpp
    pcmanfm-qt
    brave
    zathura
    keepassxc

    # coding / command line tools
    nix-index
    unzip 
    zip
    ranger
    gh 
    lazygit
    # nvtop

    # media downloader
    lux 
    yt-dlp 
    cava    # console based auto visualiser
    # light brightnessctl
    swww # dynamic wallpaper
    openssl
  ];
}
