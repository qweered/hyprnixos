{ den, ... }:
{
  den.aspects.system-programs.includes = [
    den.aspects.cade
    den.aspects.flatpak
    den.aspects.ncro
    den.aspects.nh-clean
    den.aspects.nix-builders
    den.aspects.nix-settings
    den.aspects.steam
    den.aspects.tack
    den.aspects.system-tools
  ];
}
