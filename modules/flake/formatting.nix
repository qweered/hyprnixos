{
  den,
  inputs,
  lib,
  ...
}:
{
  den.schema.flake-system.includes = [ den.aspects.formatting ];
  den.aspects.formatting =
    { system }:
    let
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      formatter = pkgs.treefmt.withConfig {
        settings = {
          tree-root-file = "flake.nix";
          on-unmatched = "info";
          excludes = [
            ".tack/**"
            "**/.tack/**"
            ".direnv/**"
          ];
          # TODO: keep-sorted, nixf-diagnose
          formatter = {
            deadnix = {
              command = lib.getExe pkgs.deadnix;
              options = [ "--edit" ];
              includes = [ "*.nix" ];
              priority = 0;
            };
            statix = {
              # statix fix accepts a single target, while treefmt batches files.
              command = pkgs.writeShellScript "statix-fix" ''
                set -e
                for file in "$@"; do
                  ${lib.getExe pkgs.statix} fix "$file"
                done
              '';
              includes = [ "*.nix" ];
              priority = 1;
            };
            nixfmt = {
              command = lib.getExe pkgs.nixfmt-rs;
              options = [
                "--width=140"
                "--strict"
              ];
              includes = [ "*.nix" ];
              priority = 2;
            };
          };
        };
      };
    in
    {
      flake.flake.formatter.${system} = formatter;
      checks.formatting = formatter.check inputs.self.outPath;
    };
}
