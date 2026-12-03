{
  flake.nixosModules.core-settings = { config, lib, pkgs, ... }: {
    environment.shellAliases = lib.mkMerge [
      # All
      {
        # Useful stuff
        count-folder = "find . -mindepth 1 -maxdepth 1 -type d | wc -l";
        error = "journalctl -b -p err";
        ipv4 = "ip addr show | grep 'inet ' | grep -v '127.0.0.1' | cut -d' ' -f6 | cut -d/ -f1";

        # Nix
        garbage = "sudo nix-collect-garbage --delete-old && nix-collect-garbage --delete-old";
        "rebuild-${config.networking.hostName}" = "sudo nixos-rebuild switch --flake /home/laurent/NixOS/.#${config.networking.hostName}";
        update = "nix flake update --flake /home/laurent/NixOS/";
      }

      # Kaede
      (lib.mkIf (config.networking.hostName == "kaede") {
        handbrake-logs = "journalctl -u handbrake-watch -b -f";
        handbrake-queue = "find /mnt/media/Handbrake/in -type f ! -name '.*' | wc -l";
        handbrake-run = "sudo systemctl start --no-block handbrake-watch";
        handbrake-status = "systemctl status handbrake-watch.service handbrake-watch.timer --no-pager";
        handbrake-stop = "sudo systemctl stop handbrake-watch";
        handbrake-up = "systemctl is-active handbrake-watch.timer";
      })

      # Mihari
      (lib.mkIf (config.networking.hostName == "mihari") {
        manga-convert = "nix-shell -p python3 python3Packages.lxml --run 'python \"/home/laurent/Programs/Manga-Converter/converter.py\"' && exit";
      })

      # Miyo
      (lib.mkIf (config.networking.hostName == "miyo") {
        comfy-clean = "sudo find /var/lib/comfyui/input /var/lib/comfyui/output -type f \\( -iname '*.jpg' -o -iname '*.png' \\) -delete";
        comfy-logs = "journalctl -u comfyui -b -f";
        comfy-status = "systemctl status comfyui --no-pager";
        comfy-up = "systemctl is-active comfyui";
      })
    ];

    environment.systemPackages = with pkgs; [
      (import ../../../scripts/magick-cut.nix { inherit pkgs; })
      (import ../../../scripts/magick-fix.nix { inherit pkgs; })
      (import ../../../scripts/magick-merge.nix { inherit pkgs; })
      (import ../../../scripts/mkv-convert.nix { inherit pkgs; })
    ];
  };

  flake.darwinModules.core-settings = { ... }: {
    environment.shellAliases = {
      garbage = "sudo nix-collect-garbage --delete-old && nix-collect-garbage --delete-old";
      rebuild-momiji = "sudo darwin-rebuild switch --flake ./NixOS/.#momiji";
    };
  };
}
