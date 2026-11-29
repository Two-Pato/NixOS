{
  flake.nixosModules.nixos-server-kaede = { pkgs, ... }: {
    systemd.timers.handbrake-watch = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "2min";
        OnUnitInactiveSec = "30min";
      };
    };

    systemd.services.handbrake-watch = {
      description = "Encode videos from /mnt/media/Handbrake/in with HandBrake";
      path = with pkgs; [
        handbrake
        coreutils
        findutils
      ];

      environment = {
        IN_DIR = "/mnt/media/Handbrake/in";
        OUT_DIR = "/mnt/media/Handbrake/out";
        FAILED_DIR = "/mnt/media/Handbrake/failed";
        DONE_DIR = "/mnt/media/Handbrake/done";
        PRESET_FILE = "/mnt/media/Handbrake/Presets/Anime.json";
        PRESET_NAME = "Anime";
        OUT_EXT = "mkv";
      };

      unitConfig.RequiresMountsFor = "/mnt/media";

      serviceConfig = {
        Type = "oneshot";
        User = "laurent";
        Group = "users";
        ExecStart = "${import ../../../scripts/handbrake-watch.nix { inherit pkgs; }}/bin/handbrake-watch";
        Nice = 19;
        IOSchedulingClass = "idle";
        TimeoutStartSec = "infinity";
      };
    };
  };
}
