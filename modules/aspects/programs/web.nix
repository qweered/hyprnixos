{ den, ... }:
{
  den.aspects.web.includes = [
    den.aspects.bun
    den.aspects.node
    den.aspects.pnpm
  ];
}
