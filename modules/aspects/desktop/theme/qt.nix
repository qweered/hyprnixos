{
  den.aspects.qt.homeManager =
    { config, pkgs, ... }:
    let
      settings = package: {
        Appearance = {
          style = "Fusion";
          icon_theme = config.gtk.iconTheme.name;
          custom_palette = true;
          color_scheme_path = "${package}/share/${package.pname}/colors/darker.conf";
        };
      };
    in
    {
      qt = {
        enable = true;
        platformTheme.name = "qtct";
        qt5ctSettings = settings pkgs.libsForQt5.qt5ct;
        qt6ctSettings = settings pkgs.qt6Packages.qt6ct;
      };
    };
}
