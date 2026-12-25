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

[`.sops.yaml`](.sops.yaml) encrypts `secrets.yaml` and `gpg.yaml` under host and
user directories for the two configured age recipients. For a host with
different recipients, put a host-specific rule before the general rule.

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

On reinstall, restore the host age identity at `/var/lib/sops-nix/pq-key.txt`
before activation. Persist it across reboots on an ephemeral root. Both the
login password hash and GPG recovery depend on it.

[`gpg.nix`](modules/users/qweered/gpg.nix) declares the public key and its
owner trust. SOPS decrypts the passphrase-protected signing, encryption and
GitHub SSH keys and the revocation certificate from `gpg.yaml` into
`/run/secrets/qweered/gpg/`. Home Manager links those files into `~/.gnupg`.
Keep an independent backup and retain the GPG passphrase. When rotating
keys, update the encrypted files, public key, keygrips, fingerprint and
[`default-key`](modules/aspects/programs/gpg.nix) together.

### Why Sequoia still needs GnuPG

[Sequoia Chameleon](https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg/-/tree/v0.13.1)
provides `gpg`, `gpg2`, `gpgv` and Git's OpenPGP signer. Version 0.13.1
delegates signing and decryption to GnuPG's `gpg-agent`. Its `gpgconf`
wrapper also calls GnuPG's implementation. The same agent exposes the
GitHub Ed25519 key through its SSH socket.

Keep `programs.gpg.package` at its GnuPG default in
[`gpg.nix`](modules/aspects/programs/gpg.nix). Home Manager uses that
package to build `pubring.kbx` and `trustdb.gpg` and to start the agent.
Setting it to Chameleon would leave the agent service without its executable.
Instead, `lib.hiPrio` selects Chameleon on `PATH`, and Git uses its
`gpg` wrapper explicitly.

The pinned package uses the OpenSSL backend because its bundled
`nettle-sys` fails to compile with this toolchain. A local build can spend
several minutes on one core during link-time optimization, even when
Cargo builds dependencies in parallel.

### SSH key exchange

The [system SSH policy](modules/aspects/system/security.nix) requires hybrid
post-quantum key exchange for every OpenSSH destination. Home Manager uses
the same list for `Host *`. Connections fail if the server supports only
classical key exchange. Git remotes using HTTPS use their own transport settings.

### Desktop keyring and password prompts

Dux Shell handles Polkit prompts. Starting another authentication agent
can prevent the shell from registering at login.

GPG and SSH use `gpg-agent` with `pinentry-gnome3`. It shares the GCR 3
prompter with oo7. Keep `gcr_3` registered on D-Bus in the
[keyring module](modules/aspects/system/security/keyring.nix) so graphical
prompts work outside GNOME.

oo7 provides the desktop Secret Service and the Hyprland Secret portal.
The PAM login stack passes the login password to oo7. On the first login
after switching, oo7 can migrate the encrypted legacy login keyring on
unlock. Keep `~/.local/share/keyrings/` across reboots, including the
`v1/` directory and migration markers.

Vivaldi and Git use libsecret to talk to oo7. GitHub HTTPS authentication
uses the GitHub CLI with its SOPS-managed token.

The [previous multi-host setup](unused/sops/) is archived.

## Secure Boot (first boot on a new host)

Key creation and enrollment are handled automatically by the Limine bootloader:
on the first `nixos-rebuild` where no keys exist yet, it runs `sbctl create-keys`,
`sbctl enroll-keys`, and signs the bootloader. This only triggers when the host
sets `secureBootConfigured = true` and `/var/lib/sbctl` does not already exist.

# TODO: so default should be always true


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

## PIN-free TPM2 unlock on hyprnix

The initrd tries the TPM before prompting for the LUKS passphrase. Enrollment
is a one-time change to the LUKS2 header on this laptop. Keep the passphrase
available for recovery.

1. Apply the configuration with `nh os switch`. Boot the new generation with
   Secure Boot enabled and unlock the disk with the existing passphrase.
2. Run `sudo enroll-cryptroot-tpm2` and enter the LUKS passphrase locally.
   The command adds a TPM key without removing any existing key slots.
3. Reboot and check that the login screen appears without a disk prompt.

The key is bound to the Secure Boot policy (PCR 7). Changes to Secure Boot
or its certificates can require the passphrase again. This policy does not
pin a specific kernel or initrd. Anyone who can boot the laptop under the
accepted policy can reach the login screen with the disk unlocked.

## Sleep on hyprnix

The [HP 887A host configuration](modules/hosts/hyprnix/hardware.nix) adds an
early SSDT that exposes the S3 values from the F.35 firmware's `XS3` package.
The default entry uses `deep` for `systemctl suspend`. Check the selected mode
in `/sys/power/mem_sleep`. Before changing the BIOS, remove the experimental
SSDT and `mem_sleep_default=deep`, rebuild and reboot. Recheck the new firmware
tables before using the override again.

`systemctl hibernate` uses a 16 GiB swap file at
`/var/lib/hp-s4/swapfile` on the LUKS2 root volume. The systemd initrd uses
the EFI HibernateLocation variable to locate the image. Keep the same boot
entry for resume and avoid mounting the volume elsewhere while hibernated.
UPower requests hibernation at the critical action threshold. Use hibernation
directly for long breaks because the RTC missed a scheduled wake during testing.

The [desktop profile](modules/users/qweered/default.nix) sets a 30-minute
idle suspend timer on battery in Dux Shell. It respects idle inhibitors and
leaves the AC settings unchanged.

## Attributions

- [Zaney](https://gitlab.com/Zaney/zaneyos) and his ZaneyOS for the solid base
  for my system
- [Fufexan](https://github.com/fufexan/dotfiles) for the Hyprland, hyprlock, and
  hypridle stuff
