# Logs in through the real login screen, then checks that the compositor,
# Noctalia and the wallpaper come up.
{
  compositor,
  hostModule,
  testUser,
  testUid,
}:
{
  name = "${compositor}-login";

  # Our modules set nixpkgs.config, which the test's read-only pkgs rejects.
  node.pkgsReadOnly = false;

  # Fail instead of hanging if something never starts.
  globalTimeout = 180;

  # Reads pixels from screenshots.
  extraPythonPackages = p: [ p.pillow ];

  nodes.machine = {
    imports = [ hostModule ];

    users.users.${testUser}.password = "test";

    # The first-start welcome window would cover the wallpaper.
    home-manager.users.${testUser}.programs.noctalia.settings.shell.setup_wizard_enabled = false;

    virtualisation = {
      cores = 4;
      memorySize = 4096;
      # Same virtual graphics card as nixpkgs' own Wayland tests.
      qemu.options = [ "-vga none -device virtio-gpu-pci" ];
    };
  };

  testScript = builtins.readFile ./login.py + ''
    run_test(
        machine, subtest, retry,
        ${builtins.toJSON testUser}, ${toString testUid}, ${builtins.toJSON compositor},
    )
  '';
}
