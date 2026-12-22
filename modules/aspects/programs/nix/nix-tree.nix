{
  den.aspects.nix-tree.homeManager =
    { pkgs, ... }:
    {
      # inspect nix tree
      home.packages = [ pkgs.nix-tree ];
    };
}
