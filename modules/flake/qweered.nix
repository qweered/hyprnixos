{ den, inputs, ... }:
{
  den.users.qweered = {
    hosts = [ "hyprnix" ];
    classes = [ "homeManager" ];

    aspect = {
      includes = [
        den.batteries.define-user
        den.aspects.spotify
        den.aspects.discord
      ];
      user = {
        description = "The only and the greatest admin";
        extraGroups = [
          "networkmanager"
          "wheel"
          "libvirtd"
          "audio"
          "video"
          "input"
          "podman"
          "adbusers"
          "keys" # read group-gated sops secrets
        ];
      };
      homeManager.imports = (inputs.import-tree.matchNot ".*/hacking/.*").leaves ../home ++ [
        inputs.nix-index-database.homeModules.nix-index
        inputs.nvf.homeModules.default
      ];
    };
  };
}
