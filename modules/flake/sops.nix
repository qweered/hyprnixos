{ inputs, ... }:
let
  userSecrets = ../../secrets/users/qweered.yaml;
in
{
  den.aspects.sops.nixos = { config, ... }: {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    sops = {
      defaultSopsFile = ../../secrets/common.yaml;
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

        "qweered/password" = {
          sopsFile = userSecrets;
          key = "password";
          neededForUsers = true;
        };
        "qweered/context7-api-key" = {
          sopsFile = userSecrets;
          key = "context7-api-key";
          owner = "qweered";
        };
      };
    };

    users.users.qweered.hashedPasswordFile = config.sops.secrets."qweered/password".path;
  };
}
