# Disabled: `system.replaceDependencies` relies on IFD (builds `references.nix.drv`
# during evaluation) and is hacky (pads replacement store-path names with 'v'
# to match original lengths and copies missing GNU man pages to keep `mandb` happy).
# Vendored from https://gist.github.com/Malix-Labs/d4157e47f0f7175242cf717b936af5e3
{ pkgs, lib, ... }:
let
  padName =
    targetName: prefix:
    let
      padLength = lib.stringLength targetName - lib.stringLength prefix;
    in
    assert lib.assertMsg (padLength >= 0) "Prefix '${prefix}' is longer than target name '${targetName}'";
    prefix + lib.strings.replicate padLength "v";

  candidates = pkgs.stdenv.initialPath ++ [ pkgs.coreutils-full ];

  oldDependencies = lib.filter (old: lib.hasPrefix "coreutils" old.pname || lib.hasAttr "uutils-${old.pname}" pkgs) candidates;
in
{
  system.replaceDependencies.replacements = map (
    oldDependency:
    let
      new = if lib.hasPrefix "coreutils" oldDependency.pname then pkgs.uutils-coreutils-noprefix else pkgs."uutils-${oldDependency.pname}";

      prefix = lib.replaceStrings [ "utils" ] [ "uutils" ] oldDependency.pname + "-";
      name = padName oldDependency.name prefix;
    in
    {
      inherit oldDependency;
      newDependency = pkgs.symlinkJoin {
        inherit name;
        paths = [ new ];
        postBuild = ''
          # Preserve man pages from the replaced GNU package that uutils lacks
          # (e.g. chcon/runcon, find/xargs) so mandb does not fail on dangling symlinks.
          if [ -d "${oldDependency}/share/man" ]; then
            while IFS= read -r -d "" f; do
              rel="''${f#${oldDependency}/}"
              if [ ! -e "$out/$rel" ]; then
                mkdir -p "$(dirname "$out/$rel")"
                cp -L "$f" "$out/$rel"
              fi
            done < <(find "${oldDependency}/share/man" \( -type f -o -type l \) -print0)
          fi
        '';
      };
    }
  ) oldDependencies;
}
