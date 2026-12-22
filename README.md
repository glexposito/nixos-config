# nixos-config

NixOS configuration for my machines.

### Hyprland + Caelestia

![Caelestia lock screen](assets/celestia-lock-screen.png)

![Hyprland with Caelestia Shell](assets/hyprland.png)

### Mango + Noctalia

![Mango with Noctalia Shell](assets/mango.png)

### Umbriel + Noctalia

![Umbriel with Noctalia Shell](assets/umbriel.png)

## Hosts

Hostnames come from the Adeptus Mechanicus of Warhammer 40k:

- `omnissiah` (`workstation`, desktop with AMD GPU): the Machine God, the source of all knowledge and the spirit inside every machine.
- `servitor` (`zenbook`, ASUS Zenbook laptop): a mind-wiped cyborg that obediently serves the Omnissiah.

## Usage

The hosts and users in this repo are mine. To use it on your machine, add your own. It assumes an x86_64 machine booting in UEFI mode, as `modules/core/boot.nix` installs the Limine bootloader with EFI support.

This is a personal config, so fork it rather than cloning it directly. Your fork is where you commit your own hosts and users, and you can still pull in updates from this repo. If you add a feature others could use, pull requests are welcome.

1. Fork the repo on GitHub, then clone your fork into `~/nixos-config`. The shell aliases and the AI config symlinks expect it there. A fresh NixOS install has no Git, so get a shell with it first:

   ```bash
   nix-shell -p git
   git clone https://github.com/<your-user>/nixos-config.git ~/nixos-config
   cd ~/nixos-config
   ```

2. Create a folder for your host and generate its hardware config. Replace `<host>` with any name you like, here and in the next steps:

   ```bash
   mkdir modules/hosts/<host>
   sudo nixos-generate-config --show-hardware-config > modules/hosts/<host>/_hardware-configuration.nix
   ```

   The leading `_` keeps it out of the automatic import (see [Structure](#structure)).

3. Create your user as `modules/users/<user>.nix`, following [Users](#users). Replace `<user>` with your account name, here and in the next steps.

4. Create `modules/hosts/<host>/default.nix`. List the features you want, your user, and your machine's hostname, timezone, locale and state version:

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
         nixos.<user>         # your account from step 3

         nixos.desktop-all    # installs GNOME, Hyprland, Mango and Umbriel; pick one at login

         {
           networking.hostName = "<hostname>";
           time.timeZone = "<Region/City>";     # e.g. "Europe/Madrid"
           i18n.defaultLocale = "<locale>";     # e.g. "en_US.UTF-8"
           system.stateVersion = "<version>";   # e.g. "26.05", see step 5
         }
       ];
     };
   }
   ```

   Available features are defined in `modules/features/` (see [Features](#features)). For a real host, see `modules/hosts/workstation/default.nix`, my desktop with an AMD GPU (it uses `nixos.desktop-noctalia`). There's nothing to register in `flake.nix`; every file under `modules/` is picked up automatically. Noctalia Greeter is configured in `modules/core/greetd.nix`; choose an installed desktop from its session list at login.

5. For the state version, use the `system.stateVersion` value from your machine's `/etc/nixos/configuration.nix`. Set it in your host file, and set `home.stateVersion` in `modules/home/base.nix` to the same value. It's the release you installed with, so leave both alone when you upgrade later.

6. `git add` the new files (flakes ignore untracked files), then rebuild:

   ```bash
   sudo nixos-rebuild switch --flake .#<host>
   ```

7. Before rebooting, set a password for your account (`sudo passwd <user>`), otherwise you can't log in.

## Users

Accounts are defined under `modules/users/`, each as `nixos.<name>`. This repo ships with my own accounts as examples; replace them with your own.

- `nixos.guille` is part of `nixos.pc`, which both hosts list. It uses Fish, has admin access, and gets Docker and GameMode access on hosts that include `nixos.docker` or `nixos.gaming`.
- `nixos.sol` is listed only by the Zenbook, so it exists only there. It uses Fish with the shared shell aliases and has network management access.

Every account receives the shared home configuration (`homeManager.base`, from `modules/home/`) through `home-manager.sharedModules` in `modules/core/home-manager.nix`, plus the home half of each feature the host lists. Home Manager derives each username and home directory from the corresponding NixOS account.

To define your own user, create `modules/users/<name>.nix`, declaring `options.nixos.<name>` and setting `users.users.<name>` and `home-manager.users.<name>` in `config.nixos.<name>`, like the existing users. Then add `nixos.<name>` to the hosts that should have it. Remove or replace the example accounts you don't need.

After adding a new user and rebuilding the target host, set their login password. Replace `username` with the new account's name:

```bash
sudo passwd username
```

Existing passwords are retained with NixOS's default `users.mutableUsers = true`.

## Structure

The config follows the [dendritic pattern](https://github.com/mightyiam/dendritic) on top of [flake-parts](https://flake.parts): every `.nix` file under `modules/` is a flake-parts module, loaded automatically by [import-tree](https://github.com/denful/import-tree). Files store NixOS and Home Manager modules in my own options, `nixos.<name>` and `homeManager.<name>`, each declared once with type `deferredModule`. Several files can add to the same one (all of `modules/core/` adds to `nixos.core`), and each host picks the ones it wants. Paths containing `/_` are skipped, which is how the generated hardware files stay out.

- `flake.nix` defines the flake inputs and hands `modules/` to flake-parts.
- Both NixOS hosts explicitly target `x86_64-linux` in their host modules.
- `modules/core/` is `nixos.core`, the base every host gets: Nix settings, boot, networking, packages, services, graphics, greetd, the `monitors` option and the Home Manager setup.
- `modules/home/` is `homeManager.base`, the user-level config every account gets (e.g. Git tooling in `git.nix`, Fish aliases in `shell.nix`).
- `modules/users/` contains each account's NixOS settings and Git identity.
- `modules/features/` contains opt-in features, one concern per file. Features with user-level config keep both halves in one file. A feature that ships its own config files gets a folder for them (e.g. `ai/`).
- `modules/profiles/` contains bundles that compose modules across areas, like `nixos.pc`.
- `modules/hosts/` contains per-machine configuration, including generated hardware files (see [Hosts](#hosts)).

Host files should stay small: a list of features plus machine-specific settings. Shared behavior belongs in `modules/core/`, `modules/home/`, or a feature under `modules/features/`.

## Features

A host gets a feature by listing it; there are no `enable` options. Desktop environments:

- **GNOME**: `nixos.gnome`
- **Hyprland**: `nixos.hyprland` (uses [Caelestia Shell](https://github.com/caelestia-dots/shell) with Lua config from [caelestia-dots](https://github.com/caelestia-dots/caelestia))
- **Mango**: `nixos.mango` (uses [mango](https://github.com/mangowm/mango), a dwl-based Wayland compositor, with [Noctalia Shell](https://github.com/noctalia-dev/noctalia))
- **Umbriel**: `nixos.umbriel` (uses [Umbriel](https://github.com/noctalia-dev/umbriel) with its own Noctalia profile)
- **Noctalia ones (Mango, Umbriel)**: `nixos.desktop-noctalia`
- **All of them**: `nixos.desktop-all`

`nixos.pc` bundles what every one of my machines gets: `nixos.core` and `nixos.guille`. Each host adds its own desktops on top.

Each desktop's system and Home Manager config live together in `modules/features/desktop/<name>.nix`. With several listed, pick one per session from the greetd login screen.

Other features (`nixos.ai`, `nixos.gaming`, `nixos.docker`, `nixos.podman`, `nixos.k3s`, `nixos.virtualisation`) work the same way. See `modules/features/` for what each one installs.

## Development environments

> [!TIP]
> I strongly suggest using a devenv per project for local development, instead of installing languages and SDKs system-wide. Check the [devenv docs](https://devenv.sh/getting-started/) to learn how it works.

Home Manager installs [devenv](https://devenv.sh/) with Fish integration. `~/nixos-config/devenvs/` holds a few [out-of-tree devenvs](https://devenv.sh/guides/out-of-tree-devenvs/) as examples. You can use one from any project without adding devenv files to it. From your project directory, run the following command with `<name>` replaced by a folder name from `~/nixos-config/devenvs/`.

```fish
devenv --from "path:$HOME/nixos-config/devenvs/<name>" shell
```

Run `exit` to leave the shell.

To update the project's `devenv.lock` to the latest inputs, run `update` instead of `shell`. This only affects the current project.
