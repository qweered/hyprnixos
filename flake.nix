{
  description = "HyprNixOS";
  outputs =
    { self, ... }@args:
    let
      # TODO: self here is most likely incorrect
      inputs = import ./.tack { overrides = args.tackOverrides or { }; } // {
        inherit self;
      };
    in
    (inputs.nixpkgs.lib.evalModules {
      # Tack shares this pin between dependencies. Den detects flake-parts by input name.
      # TODO: can i remove inputs from here?
      specialArgs.inputs = builtins.removeAttrs inputs [ "flake-parts" ];
      modules = [ (inputs.import-tree ./modules) ];
    }).config.flake;
}
