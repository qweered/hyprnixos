{
  den,
  lib,
  ...
}:
let
  inherit (den.ful) host user;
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

    create-darwin =
      dir: system:
      createHost dir system {
        darwin.home-manager = homeManager;
      };

    create-home =
      dir: hosts:
      let
        name = baseNameOf dir;
      in
      {
        ${name} = {
          inherit hosts;
          classes = [ "homeManager" ];
          aspect = {
            # Keep Den from deduplicating different users' OS settings.
            name = "home/${name}";
            includes = [
              den.batteries.define-user
              user.${name}
            ];
            homeManager = { osConfig, pkgs, ... }: {
              # Darwin's numeric state version isn't a Home Manager release.
              home.stateVersion = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (lib.mkDefault osConfig.system.stateVersion);
            };
          };
        };
      };
  };
}
