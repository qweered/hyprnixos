{
  den.aspects.admin.user.extraGroups = [
    "networkmanager"
    "wheel"
    "keys" # read group-gated sops secrets
  ];
}
