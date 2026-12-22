{
  den.aspects.telegram.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.ayugram-desktop ];
    };
}
