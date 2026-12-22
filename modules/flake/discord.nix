{ inputs, ... }:
{
  den.aspects.discord.homeManager = {
    imports = [ inputs.nixcord.homeModules.nixcord ];
    programs.nixcord = {
      enable = true;
      discord.phoenix = {
        enable = true;
        clientMod = "sunbird";
      };
    };
  };
}
