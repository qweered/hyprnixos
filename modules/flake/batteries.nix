{
  den,
  inputs,
  lib,
  ...
}:
let
  inherit (den.ful) host user;
  readSecrets =
    dir:
    let
      file = dir + "/secrets.yaml";
      yaml = if builtins.pathExists file then inputs.evaml.lib.importYAML file else { };
    in
    {
      inherit file;
      keys = lib.remove "sops" (builtins.attrNames yaml);
    };

  createHost =
    dir: system: platform:
    let
      name = baseNameOf dir;
      secrets = readSecrets dir;
    in
    {
      ${system}.${name}.aspect.includes = [
        den.batteries.hostname
        den.batteries.user-aspects
        den.aspects.sops
        {
          os.sops = {
            defaultSopsFile = secrets.file;
            secrets = lib.genAttrs secrets.keys (_: { });
          };
        }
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
        secrets = readSecrets dir;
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
            os.sops.secrets = lib.genAttrs' (lib.remove "password" secrets.keys) (
              key:
              lib.nameValuePair "${name}/${key}" {
                inherit key;
                sopsFile = secrets.file;
                owner = name;
              }
            );
            nixos =
              { config, ... }:
              lib.optionalAttrs (builtins.elem "password" secrets.keys) {
                sops.secrets."${name}/password" = {
                  sopsFile = secrets.file;
                  key = "password";
                  neededForUsers = true;
                };
                users.users.${name}.hashedPasswordFile = config.sops.secrets."${name}/password".path;
              };
            homeManager = { osConfig, pkgs, ... }: {
              # Darwin's numeric state version isn't a Home Manager release.
              home.stateVersion = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (lib.mkDefault osConfig.system.stateVersion);
            };
          };
        };
      };
  };
}
