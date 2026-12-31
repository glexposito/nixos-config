{
  den.aspects.pc.shell = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.fastfetch ];
      };

    homeManager =
      { host, pkgs, ... }:
      {
        programs.fish = {
          enable = true;
          interactiveShellInit = ''
            set fish_greeting
          '';
          shellAliases = {
            cat = "bat";
            nfu = "nix flake update --flake ~/nixos-config";
            # Rebuilds the machine it runs on.
            nrs = "sudo nixos-rebuild switch --flake ~/nixos-config#${host.name}";
            ff = "fastfetch -c ${pkgs.fastfetch}/share/fastfetch/presets/examples/13.jsonc";
          };
          # Run the login tests with transient screenshots, videos and logs.
          functions.ntest = ''
            set -l repo
            if set -q argv[1]
              set repo $argv[1]
            else
              set repo (git rev-parse --show-toplevel 2>/dev/null)
            end
            if test -z "$repo"; or not test -f "$repo/modules/checks.nix"
              echo 'ntest: run from the config checkout, or pass its path' >&2
              return 2
            end
            if not set -q XDG_RUNTIME_DIR; or not test -d "$XDG_RUNTIME_DIR"
              echo 'ntest: XDG_RUNTIME_DIR is required for transient test output' >&2
              return 2
            end

            set -l checks "$repo#checks.x86_64-linux"
            set -l result 0
            for test in umbriel mango
              echo $test
              set -l output "$XDG_RUNTIME_DIR/nixos-login-tests/$test"
              mkdir -p "$output"
              or return $status
              rm -rf -- "$output/frames"
              rm -f "$output/greeter.png" "$output/desktop.png" "$output/login.mp4" "$output/test.log" "$output/video.log"

              nix build --out-link "$output/driver" "$checks.$test-login.driver"
              if test $status -ne 0
                set result 1
                continue
              end

              env NTEST_RECORD=1 "$output/driver/bin/nixos-test-driver" -o "$output" > "$output/test.log" 2>&1
              set -l run_status $status
              if test -f "$output/frames/000000.png"
                ${pkgs.ffmpeg-headless}/bin/ffmpeg -hide_banner -loglevel error -y \
                  -framerate 2 -start_number 0 -i "$output/frames/%06d.png" \
                  -c:v libx264 -pix_fmt yuv420p -movflags +faststart "$output/login.mp4" \
                  > "$output/video.log" 2>&1
                if test $status -eq 0
                  rm -rf -- "$output/frames"
                  rm -f "$output/video.log"
                else
                  echo "  video encoding failed; see $output/video.log" >&2
                  set result 1
                end
              end
              sed -n \
                -e 's/.*(finished: subtest: \(.*\), in \(.*\) seconds).*/  ✓ \1 (\2s)/p' \
                -e 's/.*Test "\(.*\)" failed with error: \(.*\)/  ✗ \1: \2/p' \
                "$output/test.log"
              if test $run_status -ne 0
                echo "  test failed; full log: $output/test.log" >&2
                set result 1
              end
              for artifact in greeter.png desktop.png login.mp4
                set -l path "$output/$artifact"
                if test -f "$path"
                  printf '  %s: \e]8;;file://%s\a%s\e]8;;\a\n' "$artifact" "$path" "$path"
                end
              end
            end
            return $result
          '';
        };

        # Full preset for plain `fastfetch`; the ff alias shows a shorter one.
        xdg.configFile."fastfetch/config.jsonc".source =
          "${pkgs.fastfetch}/share/fastfetch/presets/examples/6.jsonc";

        programs.cava = {
          enable = true;
          settings = {
            general.framerate = 60;
            # Quotes are part of the value: Noctalia looks for exactly theme="noctalia".
            color.theme = ''"noctalia"'';
            smoothing = {
              noise_reduction = 85;
              monstercat = 1;
              gravity = 120;
            };
            eq = {
              "1" = 0.8;
              "2" = 0.9;
              "3" = 1.0;
              "4" = 1.1;
              "5" = 1.2;
            };
          };
        };

        programs.bat = {
          enable = true;
          # Uses the terminal's colours.
          config.theme = "ansi";
        };

        programs.eza = {
          enable = true;
          icons = "auto";
          enableFishIntegration = true;
        };

        programs.fd.enable = true;
        programs.fzf.enable = true;
        programs.ripgrep.enable = true;

        programs.starship = {
          enable = true;
          presets = [
            "bracketed-segments"
            "nerd-font-symbols"
          ];
        };
      };
  };
}
