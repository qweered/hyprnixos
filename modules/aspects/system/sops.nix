{ inputs, ... }:
{
  den.aspects.sops = {
    darwin.imports = [ inputs.sops-nix.darwinModules.sops ];
    nixos = {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      sops = {
        # Keep the host key outside the read-only /etc overlay.
        age.sshKeyPaths = [ "/var/lib/ssh/ssh_host_ed25519_key" ];
        gnupg.sshKeyPaths = [ ];
      };
    };
  };
}
