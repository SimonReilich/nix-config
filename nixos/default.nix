{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    mkOption
    types
    ;

  cfg = config.system;
in
{
  imports = [
    ./configuration
    ./programs
    ./services
  ];

  options.system = {
    headless = mkOption {
      type = types.bool;
      default = false;
      description = "Whether gui applications should be installed";
    };

    gnome = mkOption {
      type = types.bool;
      default = true;
      description = "Whether the gnome DE should be used";
    };

    has_touchscreen = mkOption {
      type = types.bool;
      default = true;
      description = "Whether touchscreen related packages should be installed";
    };
  };

  config = {
    nix.settings = {
      trusted-users = [
        "root"
        "@wheel"
      ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-substituters = [
        "https://nix-simonreilich.cachix.org"
      ];
      extra-trusted-public-keys = [
        "simonreilich.cachix.org-1:idm+gxt7ER9J335sRqM0TuR2ERNfMHFrZmasdqhG0BE="
      ];
    };

    nixpkgs.config.permittedInsecurePackages = [
      "firefox-esr-140-bin-unwrapped-140.17.0esr"
      "electron-42.11.18"
    ];
  };
}
