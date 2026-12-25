{ den, ... }:
{
  den.aspects.base-system.includes = [
    den.aspects.debloat-modernize
    den.aspects.locale
    den.aspects.system-options
  ];

  den.aspects.base-system.nixos =
    { config, lib, ... }:
    {
      # Disabling channels leaves the installer's root channel links in place.
      # TODO: integrate into impermamence
      systemd.services.cleanup-nix-channels = lib.mkIf (config.nix.enable && !config.nix.channel.enable) {
        description = "Remove obsolete root Nix channel links";
        wantedBy = [ "multi-user.target" ];
        serviceConfig.Type = "oneshot";
        script = ''
          for link in /root/.nix-defexpr/channels /nix/var/nix/profiles/per-user/root/channels; do
            if [ -L "$link" ]; then
              unlink "$link"
            fi
          done
        '';
      };
    };
}
