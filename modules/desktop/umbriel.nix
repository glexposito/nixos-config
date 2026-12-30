{
  inputs,
  den,
  ...
}:
{
  # No nixpkgs follows: it would miss umbriel.cachix.org. The cachix branch
  # only tracks commits whose binaries are already in that cache.
  flake-file.inputs.umbriel.url = "github:noctalia-dev/umbriel/cachix";

  den.aspects.umbriel = {
    includes = [ den.aspects.noctalia ];

    nixos =
      { lib, ... }:
      {
        imports = [ inputs.umbriel.nixosModules.default ];

        programs.umbriel.enable = true;

        # Preselected on the login screen.
        services.displayManager.noctalia-greeter.settings.session.default = lib.mkDefault "Umbriel";

        nix.settings = {
          extra-substituters = [ "https://umbriel.cachix.org" ];
          extra-trusted-public-keys = [
            "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
          ];
        };
      };

    homeManager =
      {
        config,
        lib,
        host,
        ...
      }:
      {
        imports = [ inputs.umbriel.homeModules.default ];

        # Noctalia writes Umbriel's colours too.
        programs.noctalia.settings.theme.templates.builtin_ids = lib.mkBefore [ "umbriel" ];

        programs.umbriel = {
          enable = true;
          settings = {
            include = {
              # Umbriel's own config, for its keybinds and window rules. Ours goes on top.
              files = [ "${config.programs.umbriel.package}/share/umbriel/config.toml" ];
              # Colours written by noctalia. Optional, because they don't exist on first start.
              optional.files = [ "noctalia.toml" ];
            };

            general.autostart = [ "noctalia" ];
            # Don't open the keybind cheatsheet on every start.
            general.show_cheatsheet = false;

            # Without this umbriel picks each monitor's preferred mode, which may not be its fastest.
            output = lib.listToAttrs (
              map (m: {
                name = m.output;
                value = {
                  mode = "${toString m.width}x${toString m.height}@${toString m.refresh}";
                  position = [
                    m.x
                    m.y
                  ];
                  scale = m.scale;
                };
              }) host.monitors
            );

            # Focus the window under the pointer, like mango does by default.
            input.focus.follows_mouse = "sloppy";
            # Warp the cursor to the centre of a keyboard-focused window, like
            # mango's warp_cursor.
            input.cursor.follows_focus = true;

            # Only our binds; the packaged ones (Mod+Q, Mod+O, ...) come from the
            # include. Mod+W and Mod+Comma are taken there, so these use free keys.
            keybinds = {
              # Replaces the packaged kitty bind with the default terminal.
              "Mod+Return" = {
                action = "spawn xdg-terminal-exec";
                repeat = false;
              };
              "Mod+B" = "spawn firefox";
              "Mod+C" = "spawn xdg-terminal-exec nvim";
              "Mod+Z" = "spawn zeditor";
              "Mod+E" = "spawn alacritty -o font.size=16 -e superfile";
              "Mod+Shift+E" = "spawn luciole";
              "Mod+S" = "spawn noctalia msg panel-toggle control-center";
              "Mod+Shift+S" = "spawn noctalia msg settings-toggle";
              # Cycle scrolling -> dwindle -> master -> stacking on this workspace.
              "Mod+Shift+L" = "workspace-set-layout toggle";
              # Workspaces stack vertically, so Up/Down walks them.
              "Mod+Ctrl+Up" = "workspace-previous";
              "Mod+Ctrl+Down" = "workspace-next";
              # Unstack: split the focused window out of its column (stacks it if alone).
              "Mod+BracketLeft" = "window-consume-or-expel-left";
              "Mod+BracketRight" = "window-consume-or-expel-right";
              # Noctalia's window switcher, as its umbriel page recommends.
              "Alt+Tab" = "spawn noctalia msg window-switcher hold";
              "Alt+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse";
            };
          };
        };
      };
  };
}
