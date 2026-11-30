{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    kubectl
    krew
  ];

  # krew install radar

  programs.nushell.extraEnv = lib.mkAfter ''
    $env.PATH = ($env.PATH | append ($env.KREW_ROOT? | default $"($env.HOME)/.krew" | path join "bin"))
  '';
}
