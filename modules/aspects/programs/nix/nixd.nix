{
  den.aspects.nixd.homeManager =
    { pkgs, ... }:
    {
      # nix lsp
      home.packages = [ pkgs.nixd ];
    };
}
