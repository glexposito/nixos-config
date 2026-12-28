{
  lib,
  inputs,
  config,
  ...
}:
let
  hm = config.homeManager;
  noctaliaSettings = config.noctaliaSettings;
in
{
  options.nixos.desktop.mango = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Mango (mangowc) desktop.";
  };
  options.homeManager.desktop.mango = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Home side of Mango: compositor config and Noctalia.";
  };

  config.nixos.desktop.mango =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.mango.nixosModules.mango ];

      home-manager.sharedModules = [ hm.desktop.mango ];

      programs.mango = {
        enable = true;
        addLoginEntry = true;
      };

      # Mango only looks for its default config in the real /etc, so put it there.
      # Drops the Ctrl+arrow binds, which break word navigation in apps, and
      # Ctrl+1-9, which games need (rebound to SUPER below). Overriding them in
      # the user config instead triggers mango's keybind-conflict warning.
      environment.etc."mango/config.conf".source = pkgs.runCommand "mango-default-config.conf" { } ''
        sed -E -e '/^bind=CTRL(\+SHIFT)?,(Left|Right),/d' \
               -e '/^bind=Ctrl,[1-9],view,/d' \
          ${config.programs.mango.package}/etc/mango/config.conf > $out
      '';

      # Noctalia's recommended companion services.
      hardware.bluetooth.enable = lib.mkDefault true;
      services.upower.enable = lib.mkDefault true;
      services.power-profiles-daemon.enable = lib.mkDefault true;
    };

  config.homeManager.desktop.mango =
    {
      config,
      pkgs,
      osConfig,
      ...
    }:
    {
      imports = [
        inputs.mango.hmModules.mango
      ];

      # Needed by the Mango Layouts plugin below; without it the widget silently
      # doesn't render.
      home.packages = [ pkgs.jq ];

      # The default, graphical-session.target, would also start noctalia under
      # other compositors.
      wayland.systemd.target = "mango-session.target";

      wayland.windowManager.mango = {
        enable = true;
        systemd.enable = true;

        # Must be non-empty, or the module skips the systemd activation that xdg
        # portals need.
        autostart_sh = "true";

        # Mango uses the first matching bind, so ours must come before the sourced
        # defaults.
        topPrefixes = [
          "bind"
          "source"
        ];

        settings = {
          source_optional = "/etc/mango/config.conf";

          monitor_rule = map (
            m:
            "name:^${m.output}$,width:${toString m.width},height:${toString m.height},refresh:${toString m.refresh},x:0,y:0,scale:${toString m.scale}"
          ) osConfig.monitors;

          env = [
            "QT_QPA_PLATFORMTHEME,gtk3"
          ];

          bind = map (n: "SUPER,${toString n},view,${toString n},0") (lib.range 1 9) ++ [
            "SUPER,Return,spawn,xdg-terminal-exec"
            "SUPER,w,spawn,firefox"
            "SUPER,c,spawn,xdg-terminal-exec nvim"
            "SUPER,z,spawn,zeditor"
            "SUPER,e,spawn,alacritty -o font.size=16 -e superfile"
            "SUPER+SHIFT,E,spawn,luciole"
            "NONE,Print,spawn,noctalia msg screenshot-region"
            "SUPER,space,spawn,noctalia msg panel-toggle launcher"
            "SUPER,s,spawn,noctalia msg panel-toggle control-center"
            "SUPER,comma,spawn,noctalia msg settings-toggle"
            "NONE,XF86AudioRaiseVolume,spawn,noctalia msg volume-up"
            "NONE,XF86AudioLowerVolume,spawn,noctalia msg volume-down"
            "NONE,XF86AudioMute,spawn,noctalia msg volume-mute"
            "NONE,XF86MonBrightnessUp,spawn,noctalia msg brightness-up"
            "NONE,XF86MonBrightnessDown,spawn,noctalia msg brightness-down"
          ];

          # From Noctalia's Mango docs: mango draws the shadows, not Noctalia.
          blur = 1;
          blur_params.saturation = 1.0;
          layer_animations = 0;
          unfocused_opacity = 0.9;
          dim_enable = 1;
          shadows = 1;
          shadow_only_floating = 0;
          shadows_size = 4;
          shadows_blur = 12;
          shadows_position_x = 2;
          shadows_position_y = 2;
        };

        # Border colours written by noctalia.
        extraConfig = "source_optional=~/.config/mango/noctalia.conf";
      };

      programs.noctalia = {
        enable = true;
        package = pkgs.noctalia;
        systemd.enable = true;
        settings = lib.recursiveUpdate (noctaliaSettings pkgs "mango" config.home.homeDirectory) {
          # Replaces the whole lane, so repeat noctalia's defaults and add the
          # Mango Layouts button.
          bar.default.start = [
            "launcher"
            "wallpaper"
            "workspaces"
            "ezequiel/mango_layouts:btn"
          ];

          # Bar button that shows and switches mango's tiling layout.
          plugins = {
            enabled = [ "ezequiel/mango_layouts" ];
            source = [
              {
                name = "community";
                kind = "git";
                location = "https://github.com/noctalia-dev/community-plugins";
                enabled = true;
              }
            ];
          };
        };
      };
    };
}
