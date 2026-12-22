{ den, inputs, ... }:
let
  name = builtins.baseNameOf ./.;
in
{
  den.users.${name} = {
    hosts = [ "hyprnix" ];
    classes = [ "homeManager" ];

    aspect = {
      includes = [
        den.batteries.define-user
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
      homeManager.imports = [ (inputs.import-tree ./homeManager) ];
      nixos = { config, ... }: {
        sops.secrets = {
          "${name}/password" = {
            sopsFile = ./secrets.yaml;
            key = "password";
            neededForUsers = true;
          };
          "${name}/context7-api-key" = {
            sopsFile = ./secrets.yaml;
            key = "context7-api-key";
            owner = name;
          };
        };

        users.users.${name}.hashedPasswordFile = config.sops.secrets."${name}/password".path;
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
  };
}
