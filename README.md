# nixos-config

Dendritic NixOS config with Umbriel, Mango and Noctalia, plus [local LLMs](modules/features/ai/) on a 16 GB AMD GPU.

![Umbriel with Noctalia Shell](assets/umbriel.png)

Use it as a starting point for your own machines, or just borrow ideas from [`modules/features/`](modules/features/).

## What you get

Every machine gets the base: Fish with Starship, Neovim, Zed, Alacritty, Kitty and Ghostty, Firefox, the Zen kernel and the Limine bootloader, mostly themed in Gruvbox.

On top of that, each machine lists the features it wants:

| Feature | What it adds |
| --- | --- |
| `nixos.umbriel` | [Umbriel](https://github.com/noctalia-dev/umbriel) desktop with [Noctalia](https://github.com/noctalia-dev/noctalia) as its bar, launcher and lock screen (shown above) |
| `nixos.mango` | [Mango](https://github.com/mangowm/mango) desktop, also with Noctalia |
| `nixos.gnome` | GNOME desktop with a few extensions and shortcuts |
| `nixos.ai` | llama.cpp (Vulkan) with [model presets](modules/features/ai/), and the [Pi](https://pi.dev/) agent |
| `nixos.gaming` | Steam with Proton GE, GameMode, RetroArch, OpenRA and Beyond All Reason |
| `nixos.podman` | Podman with Docker compatibility, Podman Desktop and lazydocker |
| `nixos.docker` | Docker, Docker Compose and lazydocker |
| `nixos.k3s` | Single-node Kubernetes with kubectl, Helm and k9s |
| `nixos.virtualisation` | Virtual machines with GNOME Boxes |

You can list several desktops and pick one on the login screen.

## Quick start

You need NixOS already installed on an x86_64 machine that boots in UEFI mode. In these steps, replace `<host>` with any name for your machine and `<user>` with the account name you already use.

> [!NOTE]
> This replaces your current bootloader with Limine. To keep yours, change `modules/core/boot.nix` before building.

1. **Fork this repo**, then clone your fork into `~/nixos-config`. Some aliases and links expect it there.

   ```bash
   nix-shell -p git
   git clone https://github.com/<your-github-name>/nixos-config.git ~/nixos-config
   cd ~/nixos-config
   ```

2. **Generate your hardware config:**

   ```bash
   mkdir modules/hosts/<host>
   sudo nixos-generate-config --show-hardware-config > modules/hosts/<host>/_hardware-configuration.nix
   ```

3. **Create your user** in `modules/users/<user>.nix`:

   ```nix
   { lib, ... }:
   {
     options.nixos.<user> = lib.mkOption {
       type = lib.types.deferredModule;
     };

     config.nixos.<user> =
       { pkgs, ... }:
       {
         users.users.<user> = {
           isNormalUser = true;
           uid = 1000; # must match the output of `id -u`
           extraGroups = [ "networkmanager" "wheel" ]; # wheel allows sudo
           shell = pkgs.fish;
         };

         home-manager.users.<user>.programs.git.settings.user = {
           name = "Your Name";
           email = "you@example.com";
         };
       };
   }
   ```

4. **Create your machine** in `modules/hosts/<host>/default.nix`:

   ```nix
   { inputs, config, ... }:
   let
     nixos = config.nixos;
   in
   {
     flake.nixosConfigurations.<host> = inputs.nixpkgs.lib.nixosSystem {
       system = "x86_64-linux";
       modules = [
         ./_hardware-configuration.nix
         nixos.core
         nixos.<user>
         nixos.umbriel # add more features here

         {
           networking.hostName = "<host>";
           time.timeZone = "Europe/Madrid";
           i18n.defaultLocale = "en_US.UTF-8";
           system.stateVersion = "26.05"; # copy yours from /etc/nixos/configuration.nix
         }
       ];
     };
   }
   ```

   Keep the `stateVersion` you installed NixOS with, even when you upgrade later.

5. **Build it.** Flakes ignore files Git doesn't know about, so add them first:

   ```bash
   git add .
   sudo nixos-rebuild switch --flake .#<host>
   ```

6. **Check your password before you reboot.** If `<user>` is a new account, it has none yet and you won't be able to log in. Set one with `sudo passwd <user>`.

### Make it yours

These are set for me, so change them in your fork:

- **Weather location:** `location.address` in `modules/features/desktop/noctalia.nix`.
- **Rebuild aliases:** `nrs-w` and `nrs-z` in `modules/home/shell.nix` point to my machines.
- **Login screen:** the keyboard layout (`us`) and default desktop (Umbriel) in `modules/core/greetd.nix`.
- **Monitors:** to set the resolution, refresh rate and scale, add `monitors` to your host as in [`workstation`](modules/hosts/workstation/default.nix).
- **My hosts and users:** once yours works, delete mine from `modules/hosts/` and `modules/users/`. Then put your host's name in `.github/workflows/update-flake-lock.yml`, which checks both of mine.

## How it's organised

| Folder | What's in it |
| --- | --- |
| `modules/core/` | `nixos.core`, the system base every machine gets |
| `modules/home/` | `homeManager.base`, the shell, editors and terminals every user gets |
| `modules/features/` | Optional features, one per file or folder |
| `modules/users/` | One file per account |
| `modules/hosts/` | One folder per machine: its features and its own settings |

Every `.nix` file under `modules/` is loaded automatically, so there's nothing to register in `flake.nix`. The exception is any path containing `/_`, like the generated hardware files.

This is the [dendritic pattern](https://github.com/mightyiam/dendritic), built with [flake-parts](https://flake.parts) and [import-tree](https://github.com/denful/import-tree). Each file adds to a named module, such as `nixos.gaming`, and a machine turns it on by listing that name. There are no `enable` options. A feature's system and Home Manager settings live in the same file.

## Development environments

> [!TIP]
> I strongly suggest using a devenv per project for local development, instead of installing languages and SDKs system-wide. Check the [devenv docs](https://devenv.sh/getting-started/) to learn how it works.

Home Manager installs [devenv](https://devenv.sh/) with Fish integration. `~/nixos-config/devenvs/` holds [out-of-tree devenvs](https://devenv.sh/guides/out-of-tree-devenvs/), currently one for .NET (`dotnet`). You can use them from any project without adding devenv files to it. From your project directory, run the following command with `<name>` replaced by a folder name from `~/nixos-config/devenvs/`.

```fish
devenv --from "path:$HOME/nixos-config/devenvs/<name>" shell
```

Run `exit` to leave the shell.

To update the project's `devenv.lock` to the latest inputs, run `update` instead of `shell`. This only affects the current project.

## My machines

The names come from the Adeptus Mechanicus of Warhammer 40k:

- `omnissiah` (`workstation`, desktop with AMD GPU): the Machine God, the source of all knowledge and the spirit inside every machine.
- `servitor` (`zenbook`, ASUS Zenbook laptop): a mind-wiped cyborg that obediently serves the Omnissiah.

## License

[MIT](LICENSE), except the wallpaper in `assets/wallpapers/`, which comes from [gruvbox-wallpapers](https://github.com/AngelJumbo/gruvbox-wallpapers) and belongs to its original author.
