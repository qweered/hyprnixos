{ den, ... }:
{
  den.users = den.batteries.create-home ./. [ "hyprnix" ];

  user = {
    includes = [
      den.aspects.admin
      den.aspects.greeter

      den.aspects.home
      den.aspects.hyprland
      den.aspects.activate-linux
      den.aspects.ai-tools
      den.aspects.android-tools
      den.aspects.vivaldi
      den.aspects.devops
      den.aspects.gpg
      den.aspects.hyprpolkitagent
      den.aspects.media-files
      den.aspects.music
      den.aspects.nix-tools
      den.aspects.popsicle
      den.aspects.development
      den.aspects.telegram
      den.aspects.terminal
      den.aspects.web
      den.aspects.theme
      den.aspects.spotify
      den.aspects.discord
    ];

    homeManager.home.file.".face".source = ../../../assets/face.png;
    homeManager.xdg.configFile."dms/config.d/battery-sleep.json".text = builtins.toJSON {
      batterySuspendTimeout = 30 * 60;
      batterySuspendBehavior = 0; # Suspend using the selected boot entry.
    };

    user = {
      description = "The only and the greatest admin";
      extraGroups = [
        "libvirtd"
        "audio"
        "video"
        "input"
        "podman"
        "adbusers"
      ];
    };
  };
}
