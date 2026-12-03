{ inputs, pkgs, ... }:

{
  imports = [
    ./email.nix
    ./obsidian.nix
    ./vscodium.nix
    ./zen.nix
  ];

  home.packages = with pkgs; [
    # Editors and Viewers
    euro-office-desktopeditors
    switcheroo
    video-trimmer
    rnote

    # Info & Entertainment
    spotify
    wike
    # zotero
    nucleus

    # Communication
    discord
    signal-desktop
    fractal
    zulip

    # Creative
    blender
    blockbench
    design
    libresprite
    musescore
    audacity

    # Development
    godot

    # Gaming
    cartridges
    inputs.pandora-nix.packages.x86_64-linux.default

    # Utility
    binary
    eyedropper
    gnome-decoder
    gnome-graphs
    gnome-solanum
    hieroglyphic
    delineate
    eloquent
    gnome-network-displays
    morphosis
    emblem
    icon-library

    # Customization
    gnome-control-center
    gnome-tweaks

    # Passwords
    proton-pass
    proton-authenticator
  ];
}
