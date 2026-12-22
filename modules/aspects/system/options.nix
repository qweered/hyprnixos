{
  den.aspects.system-options.nixos =
    {
      lib,
      config,
      ...
    }:

    {
      options.hyprnixos = {
        sessions = lib.mkOption {
          type = lib.types.listOf (
            lib.types.enum [
              "hyprland"
              "kde"
            ]
          );
          example = [ "hyprland" ];
          description = "Desktop environments and window managers to install; the greeter offers one session per entry.";
        };
        secureBootConfigured = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Set to true if manual configuration for secure boot has been performed";
        };
        kernelFlavour = lib.mkOption {
          # `*` marks the flavours that also ship -march builds
          type = lib.types.enum [
            "bore" # * BORE scheduler over EEVDF, CachyOS' flagship
            "bore-lto" # *
            "latest" # * newest stable mainline
            "latest-lto" # *
            "lts" # * long-term support series
            "lts-lto" # *
            # All of kernels below have lts variants but without cache
            "server" # server workload tuning
            "hardened" # hardening patch set; trails mainline by a series
            "rc" # mainline release candidate
            "bmq" # BMQ (Project C) scheduler
            "deckify" # handheld / Steam Deck tuning
            "eevdf" # stock mainline EEVDF, no alternative scheduler
            "rt-bore" # PREEMPT_RT realtime + BORE
          ];
          default = "latest-lto";
          example = "server";
          description = ''
            CachyOS kernel flavour, without the `linuxPackages-cachyos-` prefix and
            without any `-x86_64-vN` suffix: that is derived from the facter report.
            `-lto` variants are the same tree built with Clang+ThinLTO.
          '';
        };
      };

      config._module.args.cfg = config.hyprnixos;
    };
}
