{
  den.aspects.throne.nixos = {
    # vpn client
    programs.throne = {
      enable = true;
      tunMode = {
        enable = true;
        setuid = true;
      };
    };
  };
}
