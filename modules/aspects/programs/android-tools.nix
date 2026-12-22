{
  den.aspects.android-tools.homeManager =
    { pkgs, ... }:
    {
      # debug android devices
      home.packages = [ pkgs.android-tools ];
    };
}
