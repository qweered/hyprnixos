{
  den.aspects.pwvucontrol.homeManager =
    { pkgs, ... }:
    {
      # over pavucontrol, pulsemixer
      home.packages = [ pkgs.pwvucontrol ];
    };
}
