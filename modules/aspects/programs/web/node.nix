{
  den.aspects.node.homeManager =
    { pkgs, ... }:

    {
      home.packages = [ pkgs.nodejs ];
    };
}
