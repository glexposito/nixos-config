# Den turns the hosts, users and aspects in this repo into NixOS systems.
# Docs: https://den.denful.dev
{
  inputs,
  den,
  lib,
  ...
}:
{
  flake-file.inputs.den.url = "github:denful/den";

  imports = [ inputs.den.flakeModule ];

  den.default.includes = [
    # Sets each machine's hostname from its `hostName`.
    den.batteries.hostname
    # Creates each user's account and home directory.
    den.batteries.define-user
  ];

  # Strict: a typo in a host or user setting fails instead of being ignored.
  den.schema.host.isStrict = true;
  den.schema.user = {
    isStrict = true;
    classes = lib.mkDefault [ "homeManager" ];
    # Gives users the homeManager half of every aspect their host includes.
    includes = [ den.batteries.host-aspects ];
  };
}
