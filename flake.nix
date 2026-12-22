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
      # Hosts and users import their own class modules.
      modules = [ (inputs.import-tree.matchNot ".*/(unused|nixos|homeManager)/.*" ./modules) ];
    }).config.flake;
}
