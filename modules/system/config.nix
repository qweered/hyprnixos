{
  lib,
  pkgs,
  cfg,
  config,
  inputs,
  ...
}:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  users = {
    mutableUsers = false;
    # TODO: customize per user
    defaultUserShell = pkgs.nushell;
    users = lib.mapAttrs (
      name: user:
      let
        hashedPasswordFile = config.sops.secrets."${name}/password".path or null;
      in
      {
        isNormalUser = true;
        initialPassword = if hashedPasswordFile == null then "password" else null;
        inherit hashedPasswordFile;
        inherit (user) description;
        extraGroups = [
          "networkmanager"
          "wheel"
          "libvirtd"
          "audio"
          "video"
          "input"
          "podman"
          "adbusers"
          "keys" # read group-gated sops secrets (nix-access-tokens)
        ]
        ++ user.groups;
      }
    ) cfg.users;
  };

  home-manager = {
    verbose = true; # its a systemd unit so no spam in console
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs; };
    users = lib.mapAttrs (_: user: {
      # TODO: customize imports by user
      _module.args = { inherit user cfg; };
      imports = [ (inputs.import-tree.matchNot ".*/hacking/.*" ../home) ];
    }) cfg.users;
  };
}
