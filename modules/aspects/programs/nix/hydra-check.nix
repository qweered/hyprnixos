{
  den.aspects.hydra-check.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.hydra-check ];
    };
}
