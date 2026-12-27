{ config, pkgs, ... }:

{
  imports = [
    ./coolercontrol.nix
    ./git.nix
    ./steam.nix
  ];
  
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Keep devenv's pinned Nix 2.35 source paired with matching component build inputs.
  nixpkgs.overlays = [
    (final: prev: {
      devenv = prev.devenv.override {
        nixVersions = prev.nixVersions // {
          nixComponents_git = prev.nixVersions.nixComponents_2_35;
        };
      };
    })
  ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    fzf
    jless
    bat
    devenv
    cachix
  ];
}
