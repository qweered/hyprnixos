{ inputs, ... }:
{
  den.aspects.cade.nixos = {
    imports = [ inputs.cade.nixosModules.default ];

    programs.cade.enable = true;
  };
}
