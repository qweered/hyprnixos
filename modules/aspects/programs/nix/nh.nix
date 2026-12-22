{
  # Run nh clean all once per host, independently of user profiles.
  den.aspects.nh-clean.nixos.programs.nh.clean = {
    enable = true;
    dates = "weekly";
    extraArgs = "--optimise --keep 3 --keep-one --cross-filesystems";
  };

  den.aspects.nh.homeManager =
    { config, ... }:
    {
      programs.nh = {
        enable = true;
        flake = "${config.home.homeDirectory}/hyprnixos";
      };

      home.sessionVariables.NH_ASK = 1;

      # TODO(dendritic): auto-optimise-store = false; in this file
    };
}
