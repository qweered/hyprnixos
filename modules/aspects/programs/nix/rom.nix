{
  den.aspects.rom.homeManager =
    { pkgs, ... }:
    {
      # pretty rebuild output
      home.packages = [ pkgs.rom ];
    };
}
