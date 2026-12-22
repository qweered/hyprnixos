{
  den.aspects.nil.homeManager =
    { pkgs, ... }:
    {
      # nix lsp
      home.packages = [ pkgs.nil ];
    };
}
