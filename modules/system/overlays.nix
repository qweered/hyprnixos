{
  config,
  inputs,
  ...
}:
let
  inherit (config.hardware.facter.report) system;
  llm-agents = inputs.llm-agents.packages.${system};
in
{
  nixpkgs.overlays = [
    inputs.nix-cachyos-kernel.overlays.pinned
    (_final: prev: {
      # TODO: nuke even more nix duplicates
      nurl = prev.nurl.override { nix = config.nix.package; };
      nixpkgs-review = prev.nixpkgs-review.override { nix = config.nix.package; };
      nix-update = prev.nix-update.override { nix = config.nix.package; };

      inherit (llm-agents)
        antigravity-cli
        claude-code
        codex
        freebuff
        opencode
        ;
    })
  ];
}
