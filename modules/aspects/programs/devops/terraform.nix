{
  den.aspects.terraform.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.opentofu ];
    };
}
