{
  den,
  lib,
  ...
}:
let
  inherit (den.ful) host;
  createHost =
    dir: system: platform:
    let
      name = baseNameOf dir;
    in
    {
      ${system}.${name}.aspect.includes = [
        den.batteries.hostname
        den.batteries.user-aspects
        den.aspects.sops
        platform
        host.${name}
      ];
    };

  homeManager = {
    verbose = true;
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
  };
in
{
  den.batteries = {
    create-nixos =
      dir:
      let
        report = dir + "/facter.json";
      in
      createHost dir (lib.importJSON report).system {
        includes = [
          den.aspects.nixpkgs
          den.aspects.base-system
        ];
        nixos = { pkgs, ... }: {
          hardware.facter.reportPath = report;
          users.mutableUsers = false;
          users.defaultUserShell = pkgs.nushell;
          home-manager = homeManager;
        };
      };

  };
}
