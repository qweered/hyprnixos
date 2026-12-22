{ den, ... }:
{
  den.aspects.services.includes = [
    den.aspects.ananicy
    den.aspects.automatic-timezoned
    den.aspects.dconf
    den.aspects.fstrim
    den.aspects.fwupd
    den.aspects.gvfs
    den.aspects.jigd-remote
    den.aspects.postgresql
    den.aspects.scx
    den.aspects.tailscale
    den.aspects.tlp
    den.aspects.udisks2
    den.aspects.upower
    den.aspects.userborn
  ];
}
