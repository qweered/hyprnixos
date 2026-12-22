{ den, ... }:
{
  den.aspects.security.includes = [
    den.aspects.keyring
    den.aspects.sudo
    den.aspects.systemd-ssh-vsock
    den.aspects.throne
  ];
}
