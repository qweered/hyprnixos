{ den, ... }:
{
  den.aspects.base-system.includes = [
    den.aspects.debloat-modernize
    den.aspects.locale
    den.aspects.system-options
  ];
}
