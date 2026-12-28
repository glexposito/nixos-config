# Den turns the hosts, users and aspects in this repo into NixOS systems.
# Docs: https://den.denful.dev
{
  inputs,
  den,
  lib,
  ...
}:
{
  imports = [ inputs.den.flakeModule ];

  den.schema = {
    # Sets each machine's hostname from its `hostName`.
    host.includes = [ den.batteries.hostname ];

    user = {
      classes = lib.mkDefault [ "homeManager" ];
      includes = [
        # Creates the account and its home directory.
        den.batteries.define-user
        # Gives users the homeManager half of every aspect their host includes.
        den.batteries.host-aspects
      ];
    };
  };
}
