{ inputs, ... }:
{
  host.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.disko.nixosModules.disko ];

      security.tpm2.enable = true; # TODO: why i need both?
      boot.initrd.systemd.tpm2.enable = true;

      # Enrollment needs the live TPM and the owner's LUKS passphrase.
      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "enroll-cryptroot-tpm2";
          runtimeInputs = [ config.systemd.package ];
          text = ''
            if ! systemd-analyze --quiet condition ConditionSecurity=uefi-secureboot; then
              echo "Boot with Secure Boot enabled before enrolling the TPM." >&2
              exit 1
            fi
            exec systemd-cryptenroll --tpm2-device=auto --tpm2-with-pin=no --tpm2-pcrs=7:sha256 \
              ${lib.escapeShellArg config.boot.initrd.luks.devices.cryptroot.device}
          '';
        })
      ];

      disko.devices.disk.main = {
        type = "disk";
        device = "/dev/nvme0n1"; # TODO: fix
        content = {
          type = "gpt";
          partitions = {
            boot = {
              size = "2G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "umask=0077"
                ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "luks";
                name = "cryptroot";
                settings.crypttabExtraOpts = [
                  "tpm2-device=auto"
                  "token-timeout=5s"
                ];
                content = {
                  type = "filesystem";
                  format = "xfs";
                  mountpoint = "/";
                };
              };
            };
          };
        };
      };
    };
}
