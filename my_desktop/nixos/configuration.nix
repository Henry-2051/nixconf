# This is your system's configuration file.
# Use this to configure your system environment (it replaces /etc/nixos/configuration.nix)
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  # You can import other NixOS modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/nixos):
    # inputs.self.nixosModules.example

    # Or modules from other flakes (such as nixos-hardware):
    # inputs.hardware.nixosModules.common-cpu-amd
    # inputs.hardware.nixosModules.common-ssd

    # You can also split up your configuration and import pieces of it here:
    # ./users.nix

    # Import your generated (nixos-generate-config) hardware configuration
    ./hardware-configuration.nix
  ];

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "nvidia-x11"
    "nvidia-settings"

    "cuda_cudart"
    "libcublas"
    "cuda_cccl"
    "cuda_nvcc"

    "steam"
    "steam-original"
    "steam-unwrapped"
    "steam-run"

    "open-webui"
  ];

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

  nix = let
    flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
  in {
    settings = {
      # Enable flakes and new 'nix' command
      experimental-features = "nix-command flakes";
      # Opinionated: disable global registry
      flake-registry = "";
      # Workaround for https://github.com/NixOS/nix/issues/9574
      nix-path = config.nix.nixPath;
    };
    # Opinionated: disable channels
    channel.enable = false;

    # Opinionated: make flake registry and nix path match flake inputs
    registry = lib.mapAttrs (_: flake: {inherit flake;}) flakeInputs;
    nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
  };

  networking.hostName = "my_super_cool_desktop";

  # FIXME: Add the rest of your current configuration

  # Use the systemd-boot EFI boot loader.
  boot.loader.grub.enable = true;
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.device = "nodev";
  boot.loader.efi.canTouchEfiVariables = true;

  # networking.wireless.enable = true;  
  networking.networkmanager.enable = true;  

  networking.networkmanager.unmanaged = ["wlp12s0"];

  time.timeZone = "Europe/London";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";
  console.keyMap = "uk";


  # Configure keymap in X11
  services.xserver.xkb.layout = "gb";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # programs.firejail.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };

  # wireguard setup
  # Enable WireGuard
  networking.wireguard.enable = true;
#  networking.wg-quick.interfaces = {
#    wg0 = {
#      address = [ "10.0.0.2/32" ];
#      privateKeyFile = "/var/secrets/normal-wireguard-keys/private";
#      peers = [
#      {
#        publicKey = "DMbrspMO91m4jHg/xqyZlwVWZUEgogtN4B3nDOcG0VA=";
#        allowedIPs = [ "10.0.0.0/24" ];
#        endpoint = "212.71.233.172:45340";
#        persistentKeepalive = 25;
#	  }
#      ];
#    };
#     wg0 = {
#       address = [ "10.200.200.2/32" ];
#       privateKeyFile = "/var/secrets/headscale-management-keys/endpoint-a.key";
#       peers = [
#         {
# 	  publicKey = "h8Ldcquj6EqGRPjwD7qS9ii1s3VTCiKdgpgWPEk+H2A=";
# 	  allowedIPs = [ "10.200.200.1/32" ];
#           endpoint = "172.236.123.139:51820"; 
# 	}
#       ];
#     };
# };

  services.mullvad-vpn.enable = true;

  # services.xrdp.enable = true;
  # services.xrdp.defaultWindowManager = "${pkgs.icewm}/bin/icewm";

  programs.nix-ld.enable = true;

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;
  users.groups.libvirtd.members = ["quartz" "henry"];
  virtualisation.spiceUSBRedirection.enable = true;

  services.ollama.enable = true;
  services.ollama.acceleration = "cuda";
  services.open-webui = {
    enable = true;
    port = 11111;
    environment = {
      ANONYMIZED_TELEMETRY = "False";
      DO_NOT_TRACK = "True";
      SCARF_NO_ANALYTICS = "True";
      OLLAMA_API_BASE_URL = "http://127.0.0.1:11434/api";
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
    };
  };



  hardware.graphics.enable = true;
  boot.blacklistedKernelModules = ["nouveau"];
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.open = true;
  hardware.nvidia.modesetting.enable = true;
  hardware.nvidia.nvidiaSettings = true;
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.latest;

  # this allows us to set power settings via nvidia-smi
  services.xserver.deviceSection = ''
    Option "Coolbits" "28"
  '';

  # Enable sound.
  services.pulseaudio.enable = false;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    alsa.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.quartz= {
    isNormalUser = true;
    extraGroups = [ "render" "wheel" "networkmanager" "libvirtd" "quartz" "docker"]; 
    packages = with pkgs; [
    ];
    openssh.authorizedKeys.keys = [
      # TODO: Add your SSH public key(s) here, if you plan on using SSH to connect
    ];
  };

  users.users.vintagestory = {
    isNormalUser = true;
  };

  programs.firefox.enable = true;
  programs.hyprland.enable = true; # enable Hyprland
  programs.xwayland.enable = true;

  services.displayManager.gdm.enable = true;
  services.displayManager.gdm.autoSuspend = false;

  services.displayManager.defaultSession = "hyprland";

  ## gnome
  # Pre 25.11
  services.xserver.enable = true;
  services.desktopManager.gnome.enable = true;

  # To disable installing GNOME's suite of applications
  # and only be left with GNOME shell.
  services.gnome.core-apps.enable = false;
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;
  services.gnome.gcr-ssh-agent.enable = false;
  environment.gnome.excludePackages = with pkgs; [ gnome-tour gnome-user-docs ];

  programs.dconf.profiles.user.databases = [
    {
      settings = {
        "org/gnome/mutter" = {
          experimental-features = [
            "scale-monitor-framebuffer" # Enables fractional scaling (125% 150% 175%)
            "variable-refresh-rate" # Enables Variable Refresh Rate (VRR) on compatible displays
            "xwayland-native-scaling" # Scales Xwayland applications to look crisp on HiDPI screens
          ];
        };
      };
    }
  ];
  ## gnome

  systemd.settings.Manager = {
    KExecWatchdogSec = "5min";
    RebootWatchdogSec = "10min";
    RuntimeWatchdogSec = "30s";
    WatchdogDevice = "/dev/watchdog";
    DefaultTimeoutStopSec = "10s";
  };


  environment.systemPackages = with pkgs; [
    texlive.combined.scheme-full
    file
    eza
    git 
    fastfetch
    kitty
    vim
    neovim
    wget
    gcc
    home-manager
    alacritty
    wofi
    waybar
    swww
    ntfs3g
    mullvad-vpn
    wireguard-tools
    oterm
    gwe
    gpu-viewer


    pavucontrol
    pamixer
    bluez
    bluez-tools
    pkg-config

    hyprlock

    gnomeExtensions.blur-my-shell
    gnomeExtensions.just-perfection
    gnomeExtensions.arc-menu
    screen
    procps
  ];

  # services.tailscale.enable = true;
  environment.variables.EDITOR = "neovim";
  environment.variables.SDL_VIDEODRIVER = "x11";

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    # ports = [ 5432 ];
    settings = {
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "quartz" ];
    };
  };

  services.fail2ban.enable = true;
  # enable ssh agent
  programs.ssh.startAgent = true;
  # Open ports in the firewall.
  networking.firewall.enable = false;
  networking.firewall.allowedUDPPorts = [ 53 67 68 51820 443];
  networking.firewall.allowedTCPPorts = [ 53 11111 338 443];
  # (DHCP uses 67/68, DNS 53)
  networking.nat.enable = true;          # enable IP masquerading
  networking.nat.internalInterfaces = [ "virbr0" ];  # libvirt bridg

  virtualisation.docker.enable = true;
  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.05";
}
