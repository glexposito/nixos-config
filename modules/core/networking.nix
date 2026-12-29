{
  # Lets every user on the host change Wi-Fi and network settings.
  den.aspects.core.provides.to-users.user.extraGroups = [ "networkmanager" ];

  den.aspects.core.nixos = {
    networking.networkmanager.enable = true;
    networking.firewall.enable = true;
    systemd.services.NetworkManager-wait-online.enable = false;
  };
}
