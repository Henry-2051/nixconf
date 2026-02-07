# This is your home-manager configuration file
# Use this to configure your home environment (it replaces ~/.config/nixpkgs/home.nix)
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  # You can import other home-manager modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/home-manager):
    # inputs.self.homeManagerModules.example

    # Or modules exported from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModules.default

    # You can also split up your configuration and import pieces of it here:
    # ./nvim.nix

    ./home-packages.nix
    ./modules
  ];

  programs.bash = {
    enable = true;

    # your aliases go here
    shellAliases = {
    # alias name = "command"
    # ls="exa --icons --color=always --group-directories-first";
    ll="exa -lah --icons --color=always --group-directories-first";
    la="exa -a --icons --color=always --group-directories-first";
    wallpaper-switch="swww img \"$(echo $HOME)/my_cyberpunk_wallpapers/$(ls /home/quartz/my_cyberpunk_wallpapers | shuf -n 1)\"";
    homeswitch="export LASTDIR1=$PWD && cd $HOME/nixconf && home-manager --flake .#quartz@laptop1A switch && hyprctl reload && cd $LASTDIR1";
    on-nvidia="/home/quartz/sync/scripts/on-nvidia.sh";
    };
    
    # win11rd="xfreerdp /v:192.168.22.230 /u:henri /p:********** /dynamic-resolution /sound:sys:alsa /network:lan";

    # optional extra bits you want in your bashrc:
    initExtra = ''
      export EDITOR=nvim  
      export HISTSIZE=10000 
    '';
  };

  # Environment variables for GTK scaling
  home.sessionVariables = {
    GDK_SCALE = "1";      # integer
    GDK_DPI_SCALE = "1.0"; # float, usually 1.0 / GDK_SCALE
    EDITOR = "nvim";
  };

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # Add overlays your own flake exports (from overlays and pkgs dir):
      inputs.self.overlays.additions
      inputs.self.overlays.modifications
      inputs.self.overlays.unstable-packages

      # You can also add overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = false;
    };
  };

  # TODO: Set your username
  home.username = "quartz";
  home.homeDirectory = "/home/quartz";

  # Add stuff for your user as you see fit:
  # programs.neovim.enable = true;
  # home.packages = with pkgs; [ steam ];

  # Enable home-manager and git
  programs.git.enable = true;

  # ensure hyprland is installed
  # wayland.windowManager.hyprland = {
  #     enable = true;
  #     package = pkgs.hyprland;
  # };

  xdg.configFile."hypr".source = ./dotfiles/hypr;
  xdg.configFile."waybar".source = ./dotfiles/waybar;
  xdg.configFile."nvim".source = ./dotfiles/nvim;
  xdg.configFile."alacritty".source = ./dotfiles/alacritty;
  xdg.configFile."wofi".source = ./dotfiles/wofi;
  xdg.configFile."gtk-3".source = ./dotfiles/gtk-3;


  # xdg.configFile."hypr".source = "${config.home.homeDirectory}/sync/dotfiles/hypr";
  # xdg.configFile."waybar".source = "${config.home.homeDirectory}/sync/dotfiles/waybar";
  # # xdg.configFile."nvim".source = "${config.home.homeDirectory}/sync/dotfiles/nvim";
  # xdg.configFile."alacritty".source = "${config.home.homeDirectory}/sync/dotfiles/alacritty";

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    tmux
    xclip

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
    nerd-fonts.hasklug
    nerd-fonts.fira-code
    nerd-fonts.hack
    noto-fonts-color-emoji
    noto-fonts
    hack-font
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  fonts.fontconfig.defaultFonts = {
      serif = ["Hack Nerd Font Regular"];
      sansSerif = ["Hack Nerd Font Regular"];
      monospace = ["Hack Nerd Font Mono Regular"];
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";


  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "25.05";
}
