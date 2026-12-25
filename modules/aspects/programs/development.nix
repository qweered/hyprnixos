{ den, ... }:
{
  den.aspects.development.includes = [
    # TODO: Re-enable devenv after verifying the build fix.
    # den.aspects.devenv
    den.aspects.neovim
    den.aspects.python
    den.aspects.uv
    den.aspects.zed
  ];
}
