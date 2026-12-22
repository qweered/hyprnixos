{
  den.aspects.kubernetes.homeManager =
    { pkgs, lib, ... }:
    {
      home.packages = with pkgs; [
        kubectl
        krew
      ];

      # krew install radar

      programs.nushell.extraEnv = lib.mkAfter ''
        let krew_bin = ($env.KREW_ROOT? | default $"($env.HOME)/.krew" | path join "bin")
        if $krew_bin not-in $env.PATH {
          $env.PATH = ($env.PATH | append $krew_bin)
        }
      '';
    };
}
