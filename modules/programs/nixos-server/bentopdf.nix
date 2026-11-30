{
  flake.nixosModules.nixos-server-kaede = { pkgs, ... }: {
    services.bentopdf = {
      enable = true;

      package = pkgs.bentopdf;
    };
  };
}
