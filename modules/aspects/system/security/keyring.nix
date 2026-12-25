{
  den.aspects.keyring.nixos =
    { pkgs, ... }:
    {
      services.oo7.enable = true;
      # Both oo7 and pinentry-gnome3 use GCR's D-Bus prompter on Hyprland.
      services.dbus.packages = [ pkgs.gcr_3 ];
      services.gnome.gcr-ssh-agent.enable = false; # managed by gpg-agent instead

      # TODO: Upstream a fix for oo7 memory locking under PrivateUsers to
      # nixpkgs and remove these overrides once the packaged unit works.
      # On hyprnix, qweered is UID 1000. Keep the 8 MiB soft limit for
      # the user manager but let it start oo7 with a higher limit.
      systemd.services."user@1000" = {
        overrideStrategy = "asDropin";
        restartIfChanged = false;
        serviceConfig.LimitMEMLOCK = "8M:128M";
      };

      # PrivateUsers confines the wrapper's IPC_LOCK capability to its
      # namespace. Use the unprivileged daemon so glibc honors the arena cap.
      systemd.user.services.oo7-daemon = {
        environment.MALLOC_ARENA_MAX = "1";
        serviceConfig = {
          ExecStart = [
            ""
            "${pkgs.oo7-server}/libexec/oo7-daemon"
          ];
          LimitMEMLOCK = "128M";
          MemorySwapMax = 0;
        };
      };
    };
}
