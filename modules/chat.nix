{
  nixos.pc =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.discord ];
    };

  homeManager.pc.xdg.mimeApps.defaultApplications = {
    "x-scheme-handler/discord-464069837237518357" = "discord-464069837237518357.desktop";
  };
}
