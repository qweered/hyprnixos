{ den, ... }:
{
  den.aspects.security.includes = [
    den.aspects.keyring
    den.aspects.sudo
    den.aspects.systemd-ssh-vsock
    den.aspects.throne
  ];

  # Require hybrid post-quantum key exchange for all OpenSSH clients.
  den.aspects.security.nixos.programs.ssh.kexAlgorithms = [
    "mlkem768x25519-sha256"
    "mlkem768nistp256-sha256"
    "sntrup761x25519-sha512"
    "sntrup761x25519-sha512@openssh.com"
  ];
}
