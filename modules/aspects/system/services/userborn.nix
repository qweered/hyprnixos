{
  den.aspects.userborn.nixos = {
    # declarative user management
    services.userborn = {
      enable = true;
      importLegacyState = false;
    };
  };
}
