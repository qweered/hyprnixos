{
  den.aspects.talos.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.talosctl ];
    };
}
