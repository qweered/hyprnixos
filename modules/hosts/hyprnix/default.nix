{ den, inputs, ... }:
{
  den.hosts.x86_64-linux.${builtins.baseNameOf ./.}.aspect = {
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
        hardware.facter.reportPath = ./facter.json;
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
