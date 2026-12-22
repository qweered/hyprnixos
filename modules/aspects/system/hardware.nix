{ den, ... }:
{
  den.aspects.hardware.includes = [
    den.aspects.bluetooth
    den.aspects.boot
    den.aspects.amd-cpu
    den.aspects.intel-cpu
    den.aspects.facter
    den.aspects.keyboard
    den.aspects.networking
    den.aspects.sound
    den.aspects.tweaks
  ];
}
