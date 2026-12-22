{ den, ... }:
{
  den.aspects.virtualization.includes = [
    den.aspects.distrobox
    den.aspects.podman
  ];
}
