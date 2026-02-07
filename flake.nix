{
  description = "NixOS + standalone home-manager config flakes to get you started!";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";
  };

  outputs = {nixpkgs, ...}: let
    forAllSystems = nixpkgs.lib.genAttrs [
      "aarch64-linux"
      "i686-linux"
      "x86_64-linux"
      "aarch64-darwin"
      "x86_64-darwin"
    ];
  in {
    templates = {
      minimal = {
        description = ''
          Minimal flake - contains only the configs.
          Contains the bare minimum to migrate your existing legacy configs to flakes.
        '';
        path = ./minimal;
      };
      standard = {
        description = ''
          Standard flake - augmented with boilerplate for custom packages, overlays, and reusable modules.
          Perfect migration path for when you want to dive a little deeper.
        '';
        path = ./standard;
      };
      desktop = {
        description = ''
          Powerful desktop based setup with 64GB of ram and a rtx 3080, also used as a development machine and server, sits on a starlink network
          and talks to the outside world over a wireguard vpn.
        '';
        path = ./my_desktop;
      };
      thinkpad = {
        description = ''
          P15 Gen2 laptop with 32GB of ram and an rtx a4000 gpu, used for mobile work connected to public wifi, access to the wireguard vpn.
        '';
        path = ./my_thinkpad;
      };
    };
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
