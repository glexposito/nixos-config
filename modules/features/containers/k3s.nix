{ lib, ... }:
{
  options.nixos.containers.k3s = lib.mkOption {
    type = lib.types.deferredModule;
    description = "k3s Kubernetes cluster.";
  };

  config.nixos.containers.k3s =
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
