{ inputs, lib, ... }:
let
  hostsDir = ./modules/hosts;
  usersDir = ./modules/users;

  # A host is a sub-directory of modules/hosts holding a nixos-facter report: its
  # name becomes the nixosConfiguration (and hostname), and the directory holds
  # that host's private modules. Everything else under modules/ is shared.
  # The report is required because every module reads it unguarded, so a
  # directory without one (new-host) is a template to copy, not a machine.
  hostReport = name: hostsDir + "/${name}/facter.json";
  hostNames = lib.filter (name: builtins.pathExists (hostReport name)) (lib.attrNames (builtins.readDir hostsDir));

  # A host is the shared system tree plus its own directory -- the rest of
  # modules/ belongs to someone else: home/ to home-manager (imported by
  # system/config.nix), users/ to the selected profiles, flake/ to the flake.
  mkHost =
    name:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        (inputs.import-tree [
          ./modules/system
          (hostsDir + "/${name}")
        ])
        inputs.disko.nixosModules.disko # needed for every host
        ({ cfg, ... }: {
          hyprnixos.users = lib.genAttrs cfg.userProfiles (user: import (usersDir + "/${user}.nix"));

          # The directory name is the single source of truth for the hostname: it
          # already keys this nixosConfiguration, so deriving networking.hostName
          # from it makes a folder/hostname mismatch impossible by construction.
          networking.hostName = name;
          hardware.facter.reportPath = hostReport name;
        })
      ];
    };
in
{
  imports = [
    inputs.den.flakeModules.dendritic
    inputs.den.flakeOutputs.packages
    inputs.den.flakeOutputs.checks
    inputs.den.flakeOutputs.devShells
    (inputs.import-tree ./modules/flake)
  ];

  flake.nixosConfigurations = lib.genAttrs hostNames mkHost;
  den.systems = lib.systems.flakeExposed;
  den.lib.onSystems = systems: aspect: { system }: {
    includes = lib.optional (lib.elem system systems) aspect;
  };
}
