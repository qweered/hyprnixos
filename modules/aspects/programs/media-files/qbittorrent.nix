{
  den.aspects.qbittorrent.homeManager =
    { pkgs, ... }:
    {
      # over deluge, transmission
      home.packages = [ pkgs.qbittorrent ];
    };
}
