{ pkgs, ... }: {
  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    # Packages in each category are sorted alphabetically
    discord
    alacritty
    chromium
    kdePackages.okular
    gnutar
    tldr
    # clangStdenv
    cargo
    libreoffice-fresh
    gimp3-with-plugins
    krita
    steam
    neovim-remote
    pandoc
    flameshot
    remmina
    freerdp
    iperf
    bat
    piper
    blender
    cmatrix
    foot

    qbittorrent

    python312
    ghc
    cpu-x
    lm_sensors

    kdePackages.dolphin
    docker
######################## Dev packages for lsp
    # boost
    # catch2
    # cmake
    # glfw
    # glfw3
    # glew
    # mesa
    #
    # glm
    # stb
    #
    # imgui
    # libGL
    # clang
    # clang-tools
########################
    # mullvad-vpn
    # clang-tools

    # Desktop apps
    imv
    mpv
    obs-studio
    pavucontrol
    teams-for-linux
    telegram-desktop
    # vesktop
    # webcord
    nemo

    # CLI utils
    bc
    bottom
    brightnessctl
    cliphist
    ffmpeg
    ffmpegthumbnailer
    fzf
    git-graph
    grimblast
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
    unzip zip
    hyprshot
    ranger
    gh lazygit
    # nvtop

    # media downloader
    lux 
    yt-dlp 
    cava    # console based auto visualiser
    # light brightnessctl
    swww # dynamic wallpaper
    openssl
    bluez 
    bluez-tools
  ];
}
