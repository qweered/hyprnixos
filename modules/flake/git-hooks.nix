{
  den,
  inputs,
  lib,
  ...
}:
{
  den.schema.flake-system.includes = [
    (den.lib.onSystems (lib.attrNames inputs.git-hooks.lib) den.aspects.git-hooks)
  ];

  den.aspects.git-hooks =
    { system }:
    let
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      preCommit = inputs.git-hooks.lib.${system}.run {
        src = inputs.self.outPath;
        excludes = [ "(^|/)\\.tack/" ];

        # TODO: keep-sorted, nixf-diagnose
        hooks = {
          deadnix = {
            enable = true;
            priority = 0;
            settings.edit = true;
          };
          statix = {
            enable = true;
            entry = "${lib.getExe pkgs.statix} fix";
            priority = 1;
          };
          nixfmt = {
            enable = true;
            package = pkgs.nixfmt-rs;
            settings.width = 140;
            args = [ "--strict" ];
            priority = 2;
          };
        };
      };
    in
    {
      checks.pre-commit = preCommit;
      devShells.default = pkgs.mkShell {
        name = "hyprnixos";
        inherit (preCommit) shellHook;
      };
      flake.flake.formatter.${system} = preCommit.formatter;
    };
}
