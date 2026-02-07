{ config, pkgs, ... }:

{
  imports = [
    ./home-packages.nix
    ./modules
  ];

  # programs.vscode = {
  #   enable = true;
  #   extensions = with pkgs.vscode-extensions; [
  #     dracula-theme.theme-dracula
  #     vscodevim.vim
  #     yzhang.markdown-all-in-one
  #   ];
  # };

  programs.bash = {
    enable = true;

    # your aliases go here
    shellAliases = {
    # alias name = "command"
    # ls="exa --icons --color=always --group-directories-first";
    ll="exa -lah --icons --color=always --group-directories-first";
    la="exa -a --icons --color=always --group-directories-first";
    wallpaper-switch="swww img \"$(echo $HOME)/Pictures/cyberpunk_wallpapers/wallpaper_cycle_png/$(ls /home/quartz/Pictures/cyberpunk_wallpapers/wallpaper_cycle_png | shuf -n 1)\"";

    
    win11rd="xfreerdp /v:192.168.22.230 /u:henri /p:*m0bD3k_xn /dynamic-resolution /sound:sys:alsa /network:lan";

    # optional extra bits you want in your bashrc:
    initExtra = ''
    export EDITOR=nvim
    export HISTSIZE=10000
    '';
    };
  };

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "quartz";
  home.homeDirectory = "/home/quartz";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.05"; # Please read the comment before changing.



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
      serif = ["Hasklug Nerd Font Regular"];
      sansSerif = ["Hasklug Nerd Font Regular"];
      monospace = ["Hasklug Nerd Font Mono Regular"];
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/quartz/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    EDITOR = "nvim";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
