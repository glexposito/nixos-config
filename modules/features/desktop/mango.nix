{ lib, inputs, config, ... }:
let
  hm = config.homeManager;
in
{
  options.nixos.mango = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Mango (mangowc) desktop.";
  };
  options.homeManager.mango = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Home side of Mango: compositor config and Noctalia.";
  };

  config.nixos.mango =
    { lib, config, pkgs, ... }:
    {
      imports = [ inputs.mango.nixosModules.mango ];

      home-manager.sharedModules = [ hm.mango ];

      programs.mango = {
        enable = true;
        addLoginEntry = true;
      };

      # mango's fallback config path is compiled in as the literal string "/etc",
      # not the package's own $out/etc, so its packaged default config.conf has to
      # be placed at the real /etc/mango/config.conf by hand for the home-manager
      # config's `source_optional=/etc/mango/config.conf` to find it.
      #
      # Drops the default CTRL+Left/Right tag-switch and CTRL+SHIFT+Left/Right
      # movewin binds, which otherwise eat word navigation/selection in every
      # app. Overriding them from the user config instead trips mango's
      # keybind-conflict nag bar on every login.
      #
      # Also drops the default Ctrl+1-9 view / Alt+1-9 tag binds, which games
      # need (e.g. control groups); they're rebound to SUPER in the user config.
      environment.etc."mango/config.conf".source =
        pkgs.runCommand "mango-default-config.conf" { } ''
          sed -E -e '/^bind=CTRL(\+SHIFT)?,(Left|Right),/d' \
                 -e '/^bind=(Ctrl|Alt),[1-9],(view|tag),/d' \
            ${config.programs.mango.package}/etc/mango/config.conf > $out
        '';

      # Noctalia's recommended companion services.
      hardware.bluetooth.enable = lib.mkDefault true;
      services.upower.enable = lib.mkDefault true;
      services.power-profiles-daemon.enable = lib.mkDefault true;
    };

  config.homeManager.mango =
    { config, pkgs, osConfig, ... }:
    {
      imports = [
        inputs.mango.hmModules.mango
      ];

      # Required by the "Mango Layouts" noctalia plugin (plugins.enabled below)
      # to parse `mmsg` output; without it the widget script fails silently and
      # never renders anything on the bar.
      home.packages = [ pkgs.jq ];

      # Defaults to the generic graphical-session.target, which every other
      # compositor also raises -- causing noctalia to start underneath e.g.
      # Hyprland too. Mango ships and activates its own mango-session.target
      # (mangowm/mango@e835ca0), so scope noctalia to that instead.
      wayland.systemd.target = "mango-session.target";

      wayland.windowManager.mango = {
        enable = true;
        systemd.enable = true;

        # The module only writes its systemd-activation script (dbus-update-
        # activation-environment, needed so xdg portals see WAYLAND_DISPLAY
        # etc.) and wires it into exec_once when autostart_sh is non-empty --
        # systemd.enable alone does not trigger it. See nix/hm-modules.nix in
        # mangowm/mango.
        autostart_sh = "true";

        # Pulls in mango's packaged default config (see modules/features/desktop/mango.nix)
        # before our overrides, so we keep its built-in keybinds/dispatchers
        # instead of replacing the whole config from scratch. "bind" also has
        # to land before "source": mango matches key bindings in file order and
        # stops at the first match, so our own binds must be parsed before the
        # sourced defaults to actually take priority over them.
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

          bind =
            lib.concatMap (n: [
              "SUPER,${toString n},view,${toString n},0"
              "SUPER+SHIFT,${toString n},tag,${toString n},0"
            ]) (lib.range 1 9)
            ++ [
            "SUPER,Return,spawn,kitty"
            "SUPER,w,spawn,firefox"
            "SUPER,c,spawn,zeditor"
            "SUPER,e,spawn,kitty --override font_size=16 -- superfile"
            "SUPER+SHIFT,E,spawn,nautilus"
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

          # Per Noctalia's Mango docs: mango draws the shadows (including on
          # bars/panels via layer_shadows) instead of Noctalia, and blur stays
          # off behind layer surfaces (blur_layer=0) but on for app windows.
          blur = 1;
          blur_layer = 0;
          blur_optimized = 1;
          blur_params = {
            num_passes = 2;
            radius = 5;
            noise = 0.02;
            brightness = 0.9;
            contrast = 0.9;
            saturation = 1.0;
          };
          layer_animations = 0;
          unfocused_opacity = 0.9;
          dim_enable = 1;
          shadows = 1;
          layer_shadows = 1;
          shadow_only_floating = 0;
          shadows_size = 4;
          shadows_blur = 12;
          shadows_position_x = 2;
          shadows_position_y = 2;
          shadows_color = "0x000000ff";
        };

        # Border colours generated by noctalia's mango template (see below).
        extraConfig = "source_optional=~/.config/mango/noctalia.conf";
      };

      programs.noctalia = {
        enable = true;
        package = pkgs.noctalia;
        systemd.enable = true;
        settings = {
          theme = {
            mode = "dark";
            source = "builtin";
            builtin = "Dracula";
            templates.builtin_ids = [
              "mango"
              "gtk3"
              "gtk4"
            ];
          };
          wallpaper = {
            enabled = true;
            # Noctalia's docs say this should be an absolute path -- it's a
            # QML app, not a shell, so it never expands "~".
            default.path = "${config.home.homeDirectory}/.local/share/wallpapers/nix-dracula.png";
          };
          location = {
            auto_locate = false;
            address = "Auckland, New Zealand";
          };
          weather = {
            enabled = true;
            unit = "celsius";
          };
          idle.behavior = {
            lock = {
              timeout = 600;
              action = "lock";
              enabled = true;
            };
            lock-and-suspend = {
              timeout = 900;
              action = "lock_and_suspend";
              enabled = true;
            };
          };
          bar.default = {
            shadow = false;
            contact_shadow = false;
            scale = 1.10;
            # Defaults to 100 (inset from each screen edge); 0 makes the bar
            # span the full screen width edge-to-edge.
            margin_ends = 0;
            # noctalia has no "add one widget" option -- setting `start` replaces
            # the whole lane, so this reproduces its built-in default
            # (src/config/config_types.h: launcher, wallpaper, workspaces) with
            # the Mango Layouts plugin widget (see plugins.enabled below) added
            # next to workspaces. center/end are left undeclared and keep
            # noctalia's own defaults untouched.
            start = [
              "launcher"
              "wallpaper"
              "workspaces"
              "ezequiel/mango_layouts:btn"
            ];
          };
          widget.launcher = {
            # Swap the default "search" glyph for the NixOS snowflake, tinted
            # like every other bar glyph instead of shown in its original colours.
            custom_image = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            custom_image_colorize = true;
          };
          widget.media.hide_when_no_media = true;
          dock.shadow = false;
          shell.panel.shadow = false;

          # "Mango Layouts" community plugin: shows/switches mango's current
          # tiling layout from a bar widget; the widget itself is placed on the
          # bar by bar.default.start above.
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
