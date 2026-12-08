{
  nixos.core =
    { ... }:
    {
      services.xserver.xkb.layout = "us";
      services.printing.enable = false;
      services.fstrim.enable = true;

      # Luciole's Trash and remote folders need the system GVfs services.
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
