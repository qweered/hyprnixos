{ inputs, ... }:
{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  # CONFIG
  programs.nixcord = {
    enable = true;
    discord.phoenix = {
      enable = true;
      clientMod = "sunbird";
    };
  };
}
