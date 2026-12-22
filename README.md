# HyprNixOS

A NixOS configuration flake for a Hyprland-based desktop, built with
[Den](https://github.com/denful/den) and [`import-tree`](https://github.com/denful/import-tree).

The directory names under [`modules/hosts/`](modules/hosts/) and
[`modules/users/`](modules/users/) determine host and account names.
The [host](modules/hosts/hyprnix/default.nix) reads the system identifier
from its `facter.json`.

The [flake](flake.nix) imports all of [modules/](modules/) with one
`import-tree` call. The [namespace module](modules/flake/namespaces.nix)
groups `host` and `user` definitions by the name of the directory containing
each file. For example, `host.nixos` in [hardware.nix](modules/hosts/hyprnix/hardware.nix)
contributes to `den.ful.host.hyprnix`, and `user.homeManager` in
[git.nix](modules/users/qweered/git.nix) contributes to `den.ful.user.qweered`.
The [creation batteries](modules/flake/batteries.nix) select these aspects
explicitly so a user named `admin` won't automatically receive the shared
`den.aspects.admin`.

- `den.hosts = den.batteries.create-nixos ./.;` registers a
  NixOS host with the architecture from the report.
- `den.hosts = den.batteries.create-darwin ./. "aarch64-darwin";` registers
  a Mac. Add the nix-darwin flake as `inputs.darwin` before using it.
  Set `user.homeManager.home.stateVersion` explicitly for Mac accounts.
- `den.users = den.batteries.create-home ./. [ "hyprnix" ];` registers an
  account with Home Manager on the listed hosts.

When renaming a host, update the host lists passed to `create-home`.

## Adding a user

Create `modules/users/alice/default.nix` and add it to Git.

```nix
{ den, ... }:
{
  den.users = den.batteries.create-home ./. [ "hyprnix" ];

  user.includes = [
    den.aspects.terminal
    den.aspects.development
  ];
}
```

Choose features from [`modules/aspects/`](modules/aspects/). For example,
[`development`](modules/aspects/programs/development.nix) groups several tools.
Keep personal settings such as Git identity and SSH hosts under
[`modules/users/`](modules/users/). The [admin aspect](modules/aspects/system/admin.nix)
grants `wheel`, `networkmanager` and `keys` membership. Login credentials
are configured separately, as described [below](#secrets-on-hyprnix).

Archived configurations live in [`unused/`](unused/), outside the module tree.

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

[`.sops.yaml`](.sops.yaml) matches `modules/hosts/<host>/secrets.yaml` and
`modules/users/<user>/secrets.yaml` for all hosts and users. The rule encrypts new
files for the admin GPG key and the age recipient of `hyprnix`. For a host
with its own SSH key, put a host-specific rule with its age recipient
before the general rule.

```bash
nix run nixpkgs#sops -- modules/hosts/hyprnix/secrets.yaml
nix run nixpkgs#sops -- modules/users/qweered/secrets.yaml
```

The [creation batteries](modules/flake/batteries.nix) use
[evaml](https://github.com/TheDSCPL/evaml) to read the top-level keys of
each encrypted `secrets.yaml` at evaluation time. They skip SOPS metadata
(`sops`). A missing file means the host or account has no secrets.

Every other top-level key is installed automatically. Keep the file flat
and include only secrets intended for that host or account.

- Host secrets default to root ownership. Set individual permissions in
  the [host entry](modules/hosts/hyprnix/default.nix).
- User secrets belong to the account and appear under
  `/run/secrets/<username>/`.
- The user key `password` is reserved for a NixOS login hash. It stays
  root-owned and is available before account creation. Darwin skips it.

The [SOPS aspect](modules/aspects/system/sops.nix) loads sops-nix and configures
the host key.

On reinstall, restore the private host key at `/var/lib/ssh/ssh_host_ed25519_key`
before activation. The login password hash for `qweered` depends on it.

The [previous multi-host setup](unused/sops/) is archived.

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
