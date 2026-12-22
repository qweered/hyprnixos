{ den, ... }:
{
  den.hosts = den.batteries.create-nixos ./.;

  host = {
    includes = [
      den.aspects.desktop-system
      den.aspects.hardware
      den.aspects.system-programs
      den.aspects.security
      den.aspects.services
      den.aspects.virtualization
    ];
    nixos.sops = {
      defaultSopsFile = ./secrets.yaml;
      secrets = {
        nix-access-tokens = {
          mode = "0440";
          group = "keys";
        };
        nix-builder-key = { };
        cachix-auth-token = { };
      };
    };
  };
}
