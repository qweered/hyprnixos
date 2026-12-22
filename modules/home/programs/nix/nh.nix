{ config, ... }:

{
  programs.nh = {
    enable = true;
    flake = "${config.home.homeDirectory}/hyprnixos";
  };

  home.sessionVariables.NH_ASK = 1;

  # TODO(dendritic): auto-optimise-store = false; in this file
}
