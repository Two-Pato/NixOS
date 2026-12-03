{
  flake.nixosModules.nixos-server-miyo = { pkgs, ... }: {
    services.comfyui = {
      enable = true;

      package = pkgs.pkgsCuda.comfyui;

      extraPackages = ps: with ps; [
        comfyui-manager
      ];

      extraArgs = [ "--enable-manager" ];
      listen = [ "10.0.20.23" ];
    };

    systemd.services.comfyui = {
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
    };

    nix.settings = {
      extra-substituters = [ "https://cache.nixos-cuda.org" ];
      extra-trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
    };
  };
}
