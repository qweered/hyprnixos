{
  config,
  den,
  inputs,
  ...
}:
{
  imports = [ inputs.flake-file.flakeModules.tack ];

  den.schema.flake-system.includes = [ den.aspects.tack ];
  den.aspects.tack =
    { system }:
    let
      pkgs = inputs.nixpkgs.legacyPackages.${system};
    in
    {
      packages.write-tack = config.flake-file.apps.write-tack pkgs;
      packages.write-lock = config.flake-file.apps.write-lock pkgs;
      checks.tack = config.flake-file.check-tack pkgs;
    };

  flake-file = {
    tack = {
      recomposable = null;
      shorturls = {
        gh = "github:{path}";
        nixpkgs-pr = "https://github.com/NixOS/nixpkgs/pull/{path}";
      };
      allFollow = {
        nixpkgs = [
          "nixpkgs"
          "nixpkgs-lib"
        ];
        home-manager = "home-manager";
        systems = "systems";
        # TODO: should we use it?
        import-tree = "import-tree";
        flake-parts = "flake-parts";
        flake-compat = "flake-compat";
      };
      omitInputs = [
        "git-hooks"
        "git-hooks-nix"
        "nix-darwin"
        "treefmt-nix"
      ];
    };

    inputs = {
      den.url = "gh:denful/den/main";
      flake-file = {
        url = "gh:denful/flake-file/main";
        patches = [ "https://github.com/denful/flake-file/pull/160" ]; # check-tack
      };
      flake-parts.url = "gh:hercules-ci/flake-parts";
      import-tree.url = "gh:denful/import-tree";

      nixpkgs = {
        url = "gh:NixOS/nixpkgs/nixos-unstable";
        patches = [
          # "nixpkgs-pr:535346" # singularity-app: init
          "https://github.com/qweered/nixpkgs/pull/8" # Unfree by default
          "nixpkgs-pr:595518" # xdg-utils-nu: init
          "nixpkgs-pr:582335" # t3code: use nixpkgs Chromium for browser previews (required by #589125)
          "nixpkgs-pr:589125" # t3code: update
        ];
      };

      determinate = {
        url = "https://flakehub.com/f/DeterminateSystems/nix-src/*";
        # Keep upstream nixpkgs for cache hits.
        excludeFollow = [ "nixpkgs" ];
        omitInputs = [
          "nixpkgs-23-11"
          "nixpkgs-regression"
        ];
      };
      nix-cachyos-kernel = {
        url = "gh:xddxdd/nix-cachyos-kernel/release";
        excludeFollow = [ "nixpkgs" ]; # Keep upstream nixpkgs for cache hits.
      };
      systems = {
        url = "gh:nix-systems/triplet";
        frozen = "6de7bc09397911ce03636afbcf6118745ab2cda0";
      };
      nixcord = {
        url = "gh:4evy/nixcord";
        inputs.nixpkgs-packages.follows = "nixpkgs";
        inputs.nixpkgs-ci.follows = "nixpkgs";
      };

      home-manager.url = "gh:nix-community/home-manager";
      evaml.url = "gh:TheDSCPL/evaml";
      flake-compat.url = "gh:NixOS/flake-compat";
      disko.url = "gh:nix-community/disko";
      nvf.url = "gh:notashelf/nvf";
      llm-agents.url = "gh:numtide/llm-agents.nix";
      nix-index-database.url = "gh:nix-community/nix-index-database";
      spicetify.url = "gh:Gerg-L/spicetify-nix";
      ucodenix.url = "gh:e-tho/ucodenix";
      sops-nix.url = "gh:Mic92/sops-nix";
      declarative-flatpak.url = "gh:in-a-dil-emma/declarative-flatpak/latest";

      # TODO: add to nixpkgs
      nib.url = "gh:manic-systems/nib";
      nib.excludeFollow = [ "nixpkgs" ]; # Keep upstream nixpkgs for cache hits.
      ncro.url = "gh:manic-systems/ncro";
      ncro.excludeFollow = [ "nixpkgs" ]; # Keep upstream nixpkgs for cache hits.
      cade.url = "gh:manic-systems/cade";
      cade.excludeFollow = [ "nixpkgs" ]; # Keep upstream nixpkgs for cache hits.
    };
  };
}
