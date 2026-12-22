{
  den.aspects.mpv.homeManager =
    { pkgs, ... }:
    {
      # CONFIG
      programs.mpv = {
        enable = true;
        defaultProfiles = [ "gpu-hq" ];
        scripts = [ pkgs.mpvScripts.mpris ];
      };
    };
}
