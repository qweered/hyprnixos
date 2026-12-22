{
  den.aspects.activate-linux.homeManager =
    { pkgs, ... }:
    {
      # fun windows-like watermark
      home.packages = [ pkgs.activate-linux ];
    };
}
