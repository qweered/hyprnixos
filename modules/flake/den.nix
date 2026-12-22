{ inputs, lib, ... }:
{
  imports = [
    inputs.den.flakeModule
    inputs.den.flakeOutputs.packages
    inputs.den.flakeOutputs.checks
  ];

  den.systems = lib.systems.flakeExposed;
  den.hosts.x86_64-linux.hyprnix.users.qweered.classes = [ "homeManager" ];
}
