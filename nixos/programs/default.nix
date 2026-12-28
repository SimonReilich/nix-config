{ config, pkgs, ... }:

{
  imports = [
    ./coolercontrol.nix
    ./git.nix
    ./steam.nix
  ];
  
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    fzf
    jless
    bat
    cachix
    (devenv.override {
      # https://github.com/NixOS/nixpkgs/issues/606560
      nixVersions = pkgs.nixVersions // {
        nixComponents_git = pkgs.nixVersions.nixComponents_git.overrideScope (
          finalScope: prevScope: { libgit2 = pkgs.libgit2; }
        );
      };
    })
  ];
}
