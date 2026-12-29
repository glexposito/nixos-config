{
  # Every user on the host gets this, and it's close to root access.
  den.aspects.k3s.provides.to-users.user.extraGroups = [ "k3s" ];

  den.aspects.k3s.nixos =
    { pkgs, ... }:
    {
      services.k3s = {
        enable = true;
        role = "server";
        # Admin kubeconfig readable only by root and the k3s group, not every local user.
        extraFlags = [
          "--write-kubeconfig-mode=640"
          "--write-kubeconfig-group=k3s"
        ];
      };

      users.groups.k3s = { };

      environment.systemPackages = with pkgs; [
        kubectl
        kubernetes-helm
        k9s
      ];
    };
}
