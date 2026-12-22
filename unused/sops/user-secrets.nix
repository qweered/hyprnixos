# Multi-user secret declarations previously wired through entrypoint.nix.
{ cfg, lib, ... }:
let
  userSecretsFile = name: ../../../secrets/users + "/${name}.yaml";

  # The keys of secrets/users/<name>.yaml a profile asks for, as
  # /run/secrets/<name>/<key> owned by them. Namespaced so two profiles can ask
  # for the same key; `key` stays bare, which is how the per-user yaml is keyed.
  # `password` is always present and is the one the system reads itself, before
  # the user exists: sops-nix puts it in /run/secrets-for-users and forbids a
  # non-root owner there.
  userSecrets =
    name: keys:
    let
      secret =
        key: extra:
        lib.nameValuePair "${name}/${key}" (
          {
            inherit key;
            sopsFile = userSecretsFile name;
          }
          // extra
        );
    in
    lib.listToAttrs ([ (secret "password" { neededForUsers = true; }) ] ++ lib.map (key: secret key { owner = name; }) keys);
in
{
  options.hyprnixos.users = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options.secrets = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = [ "context7-api-key" ];
          description = ''
            Keys of secrets/users/<name>.yaml to expose as
            /run/secrets/<name>/<key>, readable only by this user. Declared
            on the hosts that run the profile, which are exactly the hosts
            the file is encrypted to.
          '';
        };
      }
    );
  };

  config.sops.secrets = lib.mergeAttrsList (
    lib.map (name: userSecrets name cfg.users.${name}.secrets) (lib.filter (name: builtins.pathExists (userSecretsFile name)) cfg.userProfiles)
  );
}
