{ den, inputs, ... }:
{
  den.aspects.hyprnix = {
    includes = [
      den.batteries.hostname
      den.aspects.sops
    ];
    nixos =
      { pkgs, ... }:
      {
        imports =
          inputs.import-tree.leaves ../system
          ++ inputs.import-tree.leaves ../hosts/hyprnix
          ++ [
            inputs.disko.nixosModules.disko
            inputs.cade.nixosModules.default
            inputs.declarative-flatpak.nixosModules.default
            inputs.ncro.nixosModules.ncro
            inputs.ucodenix.nixosModules.default
          ];
        _module.args.inputs = inputs;
        hardware.facter.reportPath = ../hosts/hyprnix/facter.json;
        users.mutableUsers = false;
        users.defaultUserShell = pkgs.nushell;
        home-manager = {
          extraSpecialArgs = { inherit inputs; };
          verbose = true;
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
        };
      };
  };
}
