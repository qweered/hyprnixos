{ den, ... }:
{
  den.aspects.devops.includes = [
    den.aspects.kubernetes
    den.aspects.talos
    den.aspects.terraform
  ];
}
