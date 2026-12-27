{
  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      url = "git+https://gitlab.com/rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    popprotosim-neo = {
      url = "github:SimonReilich/PopProtoSim-Neo";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zsh-plugins = {
      url = "github:SimonReilich/Zsh-Plugin-Flake";
    };

    obsidian-plugins = {
      url = "github:SimonReilich/Obsidian-Plugin-Flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    thunderbird-gnome-theme = {
      url = "github:rafaelmardojai/thunderbird-gnome-theme";
      flake = false;
    };

    pandora-nix = {
      url = "github:simonreilich/pandoralauncher-flake-wrapper";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    newsreader-font = {
      url = "github:productiontype/Newsreader";
      flake = false;
    };

    mitos = {
      url = "github:mitos-editor/mitos/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixos-hardware,
      home-manager,
      lanzaboote,
      stylix,
      ...
    }@inputs:
    let
      nixCompatibilityOverlay = final: prev: {
        nix = prev.nixVersions.nix_2_36;
        nixVersions = prev.nixVersions // {
          stable = prev.nixVersions.nix_2_36;
          nix_2_35 = prev.nixVersions.nix_2_36;
          nixComponents_2_35 = prev.nixVersions.nixComponents_2_36;
        };
      };
    in
    {
      nixosConfigurations = {
        desktop = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            { nixpkgs.overlays = [ nixCompatibilityOverlay ]; }
            ./hosts/desktop/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.simonr = import ./hosts/desktop/home.nix;
              home-manager.extraSpecialArgs = { inherit inputs; };
            }
            stylix.nixosModules.stylix
          ];
        };

        tablet = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            { nixpkgs.overlays = [ nixCompatibilityOverlay ]; }
            ./hosts/tablet/configuration.nix
            nixos-hardware.nixosModules.microsoft-surface-pro-intel
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.simonr = import ./hosts/tablet/home.nix;
              home-manager.extraSpecialArgs = { inherit inputs; };
            }
            lanzaboote.nixosModules.lanzaboote
            stylix.nixosModules.stylix

            # Fixing broken hidrd-package
            {
              nixpkgs.overlays = [
                (final: prev: {
                  hidrd = prev.hidrd.overrideAttrs (oldAttrs: {
                    postPatch = ''
                      substituteInPlace lib/util/hex.c \
                        --replace "map[16]" "map[17]"
                    '';
                  });
                })
              ];
            }
          ];
        };

        server = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            { nixpkgs.overlays = [ nixCompatibilityOverlay ]; }
            ./hosts/server/configuration.nix
            stylix.nixosModules.stylix
          ];
        };
      };
    };
}
