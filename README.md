# HyprNixOS

A NixOS configuration flake for a Hyprland-based desktop, built with
[Den](https://github.com/denful/den) and [`import-tree`](https://github.com/denful/import-tree).

[`modules/flake/den.nix`](modules/flake/den.nix) declares the x86_64 Linux host
`hyprnix`. The [host aspect](modules/flake/hyprnix.nix) imports the system and
hardware configuration. [`den.users.qweered`](modules/flake/qweered.nix) assigns
`qweered` to `hyprnix` and defines the account and Home Manager configuration
in its inline aspect.
The [previous host discovery and user profiles](modules/_unused/multihost/)
are archived.

## Formatting and checks

Run `nix fmt` to apply [nib](https://github.com/manic-systems/nib) fixes and
then nixfmt-rs. Nib reads [nib.toml](nib.toml) on top of your personal
settings. Remaining warnings and errors need manual fixes.

`nix flake check` verifies the generated Tack pins on every configured system.
It also checks formatting wherever nib publishes a package, currently
`x86_64-linux`, `aarch64-linux` and `aarch64-darwin`.

Check unused arguments when editing module headers. For example, nib leaves
`lib` in `{ pkgs, lib, ... }: pkgs.hello` because it skips top-level named
parameters. It also leaves eta reductions and empty argument patterns alone.

## Updating inputs

Edit `flake-file.inputs` and `flake-file.tack` in
[`modules/flake/flake-file.nix`](modules/flake/flake-file.nix).
[`flake-file`](https://github.com/denful/flake-file) generates `.tack/pins.toml`,
and [Tack](https://github.com/manic-systems/tack) locks the revisions in
`.tack/pins.lock.json`. Keep both files in Git.

Run from the repository root. Omit the input names to update all unfrozen pins.

```bash
nix run .#write-lock -- den flake-file
```

`nix flake check` compares `.tack/pins.toml` with the generated file without
updating any pins. To run just this check on x86_64 Linux, use
`nix build --no-link .#checks.x86_64-linux.tack`.

## Secrets on hyprnix

[`.sops.yaml`](.sops.yaml) is maintained by hand. Both files use the admin
GPG key and the age recipient derived from the SSH host key on `hyprnix`.

```bash
nix run nixpkgs#sops -- secrets/common.yaml
nix run nixpkgs#sops -- secrets/users/qweered.yaml
```

Declare keys and permissions in [the SOPS aspect](modules/flake/sops.nix).
On reinstall, restore the private host key at `/var/lib/ssh/ssh_host_ed25519_key`
before activation. The login password hash for `qweered` depends on it.

The [previous multi-host setup](modules/_unused/sops/) is archived.
Adding a host or user no longer enrolls it for secrets.

## Secure Boot (first boot on a new host)

Key creation and enrollment are handled automatically by the Limine bootloader:
on the first `nixos-rebuild` where no keys exist yet, it runs `sbctl create-keys`,
`sbctl enroll-keys`, and signs the bootloader. This only triggers when the host
sets `secureBootConfigured = true` and `/var/lib/sbctl` does not already exist.

Only the firmware-side steps remain manual, because they require physical
presence and cannot be scripted:

1. `systemctl reboot --firmware-setup`
2. In the firmware, enable Secure Boot **Setup Mode** (or erase the existing
   keys). `sbctl enroll-keys` only succeeds while the Platform Key is cleared.
   Take care on ThinkPad and Framework 13.
3. Set `secureBootConfigured = true` in the host options.
4. Run `nixos-rebuild boot --flake .` — the module now creates, enrolls, and
   signs with no further input.
5. Reboot into the firmware once more and confirm Secure Boot is enabled.

## Attributions

- [Zaney](https://gitlab.com/Zaney/zaneyos) and his ZaneyOS for the solid base
  for my system
- [Fufexan](https://github.com/fufexan/dotfiles) for the Hyprland, hyprlock, and
  hypridle stuff
