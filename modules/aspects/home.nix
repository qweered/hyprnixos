{
  den.aspects.home.homeManager =
    {
      config,
      osConfig,
      ...
    }:

    {
      programs.home-manager.enable = true;

      manual.manpages.enable = false;

      home = {
        enableNixpkgsReleaseCheck = false; # flake keep it in sync, produces annoying warning right after release
        sessionVariables = {
          # for nix shell, nix run, etc. https://github.com/NixOS/nix/issues/9875
          NIXPKGS_ALLOW_INSECURE = "1";
          QT_QPA_PLATFORMTHEME = "qt6ct";
          NIXOS_OZONE_WL = "1"; # use wayland in electron packages
          MOZ_ENABLE_WAYLAND = "1"; # use wayland in firefox
          QT_WAYLAND_DISABLE_WINDOWDECORATION = "1"; # disable window decorations in qt apps
          QT_AUTO_SCREEN_SCALE_FACTOR = "1";
          GDK_SCALE = "1";
          GDK_BACKEND = "wayland,x11,*";
          CLUTTER_BACKEND = "wayland";
          SDL_VIDEODRIVER = "wayland"; # QUIRK: Some games might require it to be x11
        };
      };

      xdg = {
        mimeApps = {
          enable = true;
          # Prefer user applications when both profiles handle the same type.
          defaultApplicationPackages = [
            config.home.path
            osConfig.system.path
          ];
          defaultApplications = {
            "application/x-cd-image" = "com.system76.Popsicle.desktop";
            "text/html" = "vivaldi-stable.desktop";
            "text/plain" = "dev.zed.Zed.desktop";
            "text/x-tex" = "ai.storyteller.wordcraft.desktop";
          };
        };

        # TODO: upstream
        configFile."uwsm/env".text = ''
          # Load Home Manager session variables for UWSM-managed Wayland sessions
          if [ -f "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh" ]; then
            . "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"
          fi
        '';

        userDirs = {
          enable = true;
          createDirectories = true;
        };
      };
    };
}
