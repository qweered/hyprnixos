{
  host.nixos = {
    system.stateVersion = "26.05";
    hyprnixos = {
      kernelFlavour = "bore-lto"; # or rt-bore-lto
      sessions = [ "hyprland" ];
      secureBootConfigured = true;
    };
  };
}
