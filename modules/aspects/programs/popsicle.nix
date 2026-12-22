{
  den.aspects.popsicle.homeManager =
    { pkgs, ... }:
    {
      # burn drives
      home.packages = [ pkgs.popsicle ];
    };
}
