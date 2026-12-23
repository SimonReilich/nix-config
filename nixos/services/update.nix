{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    mkEnableOption
    mkIf
    mkMerge
    mkOption
    types
    ;

  cfg = config.services.update;
in
{
  options.services.update = {
    enable = mkEnableOption "Automatic updates";
  };

  config = mkIf cfg.enable (mkMerge [
    {
      systemd.timers.weekly-git-pull-rebuild = {
        description = "Weekly Git Pull and NixOS Rebuild";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "Sun *-*-* 23:00:00";
          Persistent = true;
        };
      };

      systemd.services.weekly-git-pull-rebuild = {
        description = "Pull Git Repository and Rebuild NixOS";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        restartIfChanged = false;
        stopIfChanged = false;
        path = [
          config.nix.package
          pkgs.coreutils
          pkgs.git
          pkgs.nixos-rebuild
          pkgs.openssh
          pkgs.systemd
        ];
        serviceConfig = {
          Type = "oneshot";
          User = "root";
          WorkingDirectory = "/root/nix-config";
          Environment = [ "HOME=/root" ];
        };
        script = ''
          set -euo pipefail
          git pull --ff-only
          nixos-rebuild switch --flake /root/nix-config#server
          nix-collect-garbage --delete-older-than 7d
        '';
      };
    }
  ]);
}
