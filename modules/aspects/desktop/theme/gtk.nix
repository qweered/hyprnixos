{
  den.aspects.gtk.homeManager =
    { pkgs, ... }:

    {
      gtk = {
        enable = true;
        colorScheme = "dark";
        theme = {
          name = "adw-gtk3-dark";
          package = pkgs.adw-gtk3;
        };
        iconTheme = {
          name = "Papirus-Dark";
          package = pkgs.papirus-icon-theme;
        };
        font = {
          name = "Adwaita Sans";
          size = 11;
        };
        gtk4.theme = null;
      };
    };
}
