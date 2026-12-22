{ lib, options, ... }:
let
  # Group definitions by their source directory before Den merges each aspect.
  namespace =
    option:
    lib.mkMerge (
      map ({ file, value, ... }: {
        ${baseNameOf (dirOf file)} = value;
      }) option.definitionsWithLocations
    );
in
{
  options.host = lib.mkOption { type = lib.types.deferredModule; };
  options.user = lib.mkOption { type = lib.types.deferredModule; };

  config.den.ful = {
    host = namespace options.host;
    user = namespace options.user;
  };
}
