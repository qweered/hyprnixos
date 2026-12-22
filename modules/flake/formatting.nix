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
            # TODO: Replace nib's bundled ShellCheck with a Rust implementation.
            nib = {
              command = lib.getExe inputs.nib.packages.${system}.default;
              options = [
                "check"
                "--fix"
              ];
              includes = [ "*.nix" ];
              priority = 0;
            };
            nixfmt = {
              command = lib.getExe pkgs.nixfmt-rs;
              options = [
                "--width=140"
                "--strict"
              ];
              includes = [ "*.nix" ];
              priority = 1;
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
