{
  den.aspects.nixpkgs-review.homeManager =
    { pkgs, ... }:
    {
      # review nixpkgs changes
      home.packages = [ pkgs.nixpkgs-review ];
    };
}
