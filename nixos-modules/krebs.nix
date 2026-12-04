# krebs mesh user registry.
#
# Historically derived from the kartei flake (github:krebs/kartei). savarcast
# only ever consumes makefu's ssh public keys, so they are set explicitly here
# and the kartei dependency is gone.
{ lib, ... }:
{
  options.krebs.users = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    description = "All users known to the mesh, keyed by username.";
  };

  config.krebs.users.makefu.pubkeys = [
    # makefu@x
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCl3RTOHd5DLiVeUbUr/GSiKoRWknXQnbkIf+uNiFO+XxiqZVojPlumQUVhasY8UzDzj9tSDruUKXpjut50FhIO5UFAgsBeMJyoZbgY/+R+QKU00Q19+IiUtxeFol/9dCO+F4o937MC0OpAC10LbOXN/9SYIXueYk3pJxIycXwUqhYmyEqtDdVh9Rx32LBVqlBoXRHpNGPLiswV2qNe0b5p919IGcslzf1XoUzfE3a3yjk/XbWh/59xnl4V7Oe7+iQheFxOT6rFA30WYwEygs5As//ZYtxvnn0gA02gOnXJsNjOW9irlxOUeP7IOU6Ye3WRKFRR0+7PS+w8IJLag2xb makefu@x"
  ];
}
