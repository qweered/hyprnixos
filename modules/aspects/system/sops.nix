{ inputs, ... }:
{
  den.aspects.sops.nixos = {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    sops = {
      defaultSopsFile = ../../../secrets/common.yaml;
      # Keep the host key outside the read-only /etc overlay.
      age.sshKeyPaths = [ "/var/lib/ssh/ssh_host_ed25519_key" ];
      gnupg.sshKeyPaths = [ ];

      secrets = {
        nix-access-tokens = {
          mode = "0440";
          group = "keys";
        };
        nix-builder-key = { };
        cachix-auth-token = { };
      };
    };
  };
}
