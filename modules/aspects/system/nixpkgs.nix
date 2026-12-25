{ inputs, ... }:
{
  den.aspects.nixpkgs =
    { host }:
    let
      nix = inputs.determinate.packages.${host.system}.default;
      llm-agents = inputs.llm-agents.packages.${host.system};
    in
    {
      nixos = {
        nix.package = nix;
        nixpkgs.overlays = [
          inputs.nix-cachyos-kernel.overlays.pinned
          (_final: prev: {
            # TODO: nuke even more nix duplicates
            nurl = prev.nurl.override { inherit nix; };
            nixpkgs-review = prev.nixpkgs-review.override { inherit nix; };
            nix-update = prev.nix-update.override { inherit nix; };

            inherit (llm-agents)
              antigravity-cli
              claude-code
              # TODO: Revisit the Codex override when llm-agents is ahead of nixpkgs.
              freebuff
              opencode
              ;
          })
        ];
      };
    };
}
