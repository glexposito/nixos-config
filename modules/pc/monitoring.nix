{
  den.aspects.pc.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        btop
        lm_sensors
        mission-center
        resources
        s-tui
        vulkan-tools
      ];
    };
}
