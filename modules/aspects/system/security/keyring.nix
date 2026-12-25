{
  den.aspects.keyring.nixos =
    { pkgs, ... }:
    {
      services.oo7.enable = true;
      # oo7 uses GCR's D-Bus prompter for interactive unlocks outside Plasma.
      services.dbus.packages = [ pkgs.gcr_3 ];
      services.gnome.gcr-ssh-agent.enable = false; # managed by gpg-agent instead
    };
}
