{
  nixos.core =
    { ... }:
    {
      services.xserver.xkb.layout = "us";
      services.printing.enable = false;
      services.fstrim.enable = true;

      # Trash and network folders for file managers and GTK apps. Luciole needs it.
      services.gvfs.enable = true;

      services.pulseaudio.enable = false;
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };
    };
}
