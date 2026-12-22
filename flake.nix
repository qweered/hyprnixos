{
  description = "HyprNixOS";
  outputs =
    { self, ... }@args:
    let
      inputs = import ./.tack { overrides = args.tackOverrides or { }; } // {
        inherit self;
      };
    in
    (inputs.nixpkgs.lib.evalModules {
      # TODO: Once hosts and users are Den aspects, capture inputs there and drop
      # NixOS specialArgs and Home Manager extraSpecialArgs. Keep inputs available for imports here.
      # Tack shares this pin between dependencies. Den detects flake-parts by input name.
      specialArgs.inputs = builtins.removeAttrs inputs [ "flake-parts" ];
      modules = [ ./entrypoint.nix ];
    }).config.flake;
}
