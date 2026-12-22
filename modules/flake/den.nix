{ inputs, lib, ... }:
{
  imports = [
    inputs.den.flakeModule
    inputs.den.flakeOutputs.packages
    inputs.den.flakeOutputs.checks
  ];

  den.systems = lib.systems.flakeExposed;
}
