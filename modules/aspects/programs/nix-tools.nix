{ den, ... }:
{
  den.aspects.nix-tools.includes = [
    den.aspects.hydra-check
    den.aspects.nh
    den.aspects.nil
    den.aspects.nix-check-deps
    den.aspects.nix-index
    den.aspects.nix-tree
    den.aspects.nix-update
    den.aspects.nixd
    den.aspects.nixpkgs-review
    den.aspects.rom
  ];
}
