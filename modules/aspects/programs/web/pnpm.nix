{
  den.aspects.pnpm.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.pnpm ];
    };
}
