{ inputs, lib, ... }:
{
  imports = [
    inputs.den.flakeModule
    inputs.den.flakeOutputs.packages
    inputs.den.flakeOutputs.checks
  ];

  den.systems = lib.systems.flakeExposed;
  den.default.homeManager = { osConfig, ... }: { home.stateVersion = lib.mkDefault osConfig.system.stateVersion; };
}
