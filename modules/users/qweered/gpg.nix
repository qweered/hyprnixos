{ lib, ... }:
let
  githubKeygrip = "15A62BA1053933114EE6050D4AF397DED3D12B55";
  # GnuPG names private keys by keygrip and revocation certificates by fingerprint.
  files = {
    signing = "private-keys-v1.d/F9E5D2ED65E48744D91CAB768A91679BE75CCDD9.key";
    encryption = "private-keys-v1.d/7CF44EA746E88AF1BE6CD8D20BBE3C702F480109.key";
    github = "private-keys-v1.d/${githubKeygrip}.key";
    revocation = "openpgp-revocs.d/4D3C1993340D0ACEF6AF1903CACB28BA93CE71A2.rev";
  };
in
{
  user.nixos.sops.secrets = lib.mapAttrs' (
    key: _:
    lib.nameValuePair "qweered/gpg/${key}" {
      inherit key;
      sopsFile = ./gpg.yaml;
      owner = "qweered";
    }
  ) files;

  user.homeManager =
    { config, osConfig, ... }:
    {
      services.gpg-agent.sshKeys = [ githubKeygrip ];

      programs.gpg.publicKeys = [
        {
          source = ./public-key.asc;
          trust = "ultimate";
        }
      ];

      home.file = lib.mapAttrs' (
        key: file:
        lib.nameValuePair "${config.programs.gpg.homedir}/${file}" {
          source = config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets."qweered/gpg/${key}".path;
        }
      ) files;
    };
}
