{
  flake.nixosModules.nixos-server = {
    services.qemuGuest = {
      enable = true;
    };
  };
}
