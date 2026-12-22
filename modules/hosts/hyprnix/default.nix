{
  den,
  inputs,
  lib,
  ...
}:
let
  name = builtins.baseNameOf ./.;
  report = ./facter.json;
  inherit (lib.importJSON report) system;
in
{
  den.hosts.${system}.${name}.aspect = {
    includes = [
      den.batteries.hostname
      den.batteries.user-aspects
      den.aspects.nixpkgs
      den.aspects.sops
      den.aspects.base-system
      den.aspects.desktop-system
      den.aspects.hardware
      den.aspects.system-programs
      den.aspects.security
      den.aspects.services
      den.aspects.virtualization
    ];
    nixos =
      { pkgs, ... }:
      {
        imports = [
          (inputs.import-tree ./nixos)
          inputs.disko.nixosModules.disko
        ];
        hardware.facter.reportPath = report;
        sops = {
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
        users.mutableUsers = false;
        users.defaultUserShell = pkgs.nushell;
        home-manager = {
          verbose = true;
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
        };
      };
  };
}
