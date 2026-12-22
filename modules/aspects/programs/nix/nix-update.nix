{
  den.aspects.nix-update.homeManager =
    { pkgs, ... }:
    {
      # update nix packages
      home.packages = [ pkgs.nix-update ];
    };
}
