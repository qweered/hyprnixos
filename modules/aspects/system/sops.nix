{ inputs, ... }:
{
  den.aspects.sops = {
    darwin.imports = [ inputs.sops-nix.darwinModules.sops ];
    nixos = {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      sops = {
        age.sshKeyPaths = [ ];
        age.keyFile = "/var/lib/sops-nix/pq-key.txt";
        gnupg.sshKeyPaths = [ ];
      };
    };
  };
}
