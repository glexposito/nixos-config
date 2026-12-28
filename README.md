# nixos-config

Dendritic NixOS config with Umbriel, Mango and Noctalia, plus [local LLMs](modules/features/ai/) on a 16 GB AMD GPU.

**Want to try it? Go to the [Quick start](#quick-start).**

![Umbriel with Noctalia Shell](assets/umbriel.png)

## What you get

- **Easy to find your way around:** every file is named after what it sets up, and each machine is a short list of what it uses. Want gaming? Add `nixos.gaming` to the list. See [how it's organised](#how-its-organised).
- **A polished desktop:** [Umbriel](https://github.com/noctalia-dev/umbriel) and [Noctalia](https://github.com/noctalia-dev/noctalia) set up to work together, with one Gruvbox look across the desktop, editors and terminals. [Mango](https://github.com/mangowm/mango) and GNOME are there too: add them to your host and you can switch between them on the login screen.
- **Local AI that fits a 16 GB GPU:** llama.cpp presets for models up to 30B, tuned on real hardware, with the [measured speeds](modules/features/ai/README.md#benchmarks). They're already connected to the [Pi](https://pi.dev/) coding agent.
- **Ready for daily use:** gaming with Steam, RetroArch and OpenRA, development with devenv, Node, Rust and Python, containers with Podman, Docker or [Kiri](https://github.com/libracoder/kiri), Kubernetes and virtual machines.

## My philosophy: keep it simple

I want enough tools for everyday work, without unnecessary bloat. Rather than reinvent the wheel, I pick good existing components and make them work well together.

I also try not to fork things just for the sake of it. AI makes that easy, but a fork still has to be maintained. If configuration can't do the job, I'd rather use AI to help contribute the change upstream, where everyone benefits.

## How it's organised

Every file in `modules/` is named after what it sets up. Looking for the browsers? Open `pc/browsers.nix`.

I follow the [dendritic pattern](https://github.com/mightyiam/dendritic): everything about a topic goes in one place. That means the system part and also each user's apps and settings, which [Home Manager](https://github.com/nix-community/home-manager) takes care of.

```
modules/
├── hosts/               one folder per machine, lists what it uses
│
│   # On every machine
├── core/                boot, networking, Home Manager
├── pc/                  login screen, sound, browsers, editors, dev tools
│
│   # Pick per machine
├── users/               one file per account
├── desktop/             Umbriel, Mango, GNOME
│
│   # Optional features
└── features/
    ├── ai/                  local AI models
    ├── containers/          Podman, Docker, Kiri, k3s
    ├── gaming.nix           Steam, RetroArch, OpenRA
    └── virtualisation.nix   virtual machines
```

### Choosing what a machine gets

Each machine has a short list of what it uses:

| Name                                            | What you get                                                                             |
| ----------------------------------------------- | ---------------------------------------------------------------------------------------- |
| `nixos.core`                                    | What the computer needs to run                                                           |
| `nixos.pc`                                      | Login screen, graphics, sound and everyday apps: browsers, editors, terminals, dev tools |
| `nixos.guille`, etc.                            | A user account                                                                           |
| `nixos.desktop.umbriel`, etc.                   | The desktop                                                                              |
| `nixos.gaming`, `nixos.containers.podman`, etc. | Optional features: only on machines that list them                                       |

My laptop uses these:

```nix
nixos.core
nixos.pc
nixos.guille
nixos.sol
nixos.desktop.umbriel
```

My desktop adds gaming, local AI and Podman. The lists are in [`modules/hosts/`](modules/hosts/), with each machine's own settings, like its name and screen.

## Quick start

You need NixOS already installed on an x86_64 machine that boots in UEFI mode. In these steps, replace `<host>` with any name for your machine and `<user>` with the account name you already use.

> [!IMPORTANT]
> This replaces your current bootloader with Limine. To keep yours, change `modules/core/boot.nix` before building.

1. **Fork this repo**, then clone your fork into `~/nixos-config`. Some aliases and links expect it there.

   ```bash
   nix-shell -p git
   git clone https://github.com/<your-github-name>/nixos-config.git ~/nixos-config
   cd ~/nixos-config
   ```

   Stay in this shell until step 5 is done, because it's what provides `git`.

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
         nixos.pc
         nixos.<user>
         nixos.desktop.umbriel # add optional features here

         {
           networking.hostName = "<host>";
           time.timeZone = "Pacific/Auckland";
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

To make this config yours, check these in your fork:

- **Your apps and services** won't carry over automatically. Add, remove or adjust them in the file for their topic, such as [`browsers.nix`](modules/pc/browsers.nix) or [`dev.nix`](modules/pc/dev.nix). Keep machine-specific settings in your host file.
- **Optional features** such as [`gaming.nix`](modules/features/gaming.nix) are only on for the hosts that list them. To drop one, remove it from your host's `modules` list. If none of your hosts use it, you can delete the file too. To add your own, copy how `gaming.nix` does it. Keep `modules/desktop/noctalia.nix`, though: the login screen uses its theme.
- **Weather location:** `location.address` in `modules/desktop/noctalia.nix`.
- **Rebuild aliases:** `nrs-w` and `nrs-z` in `modules/pc/shell.nix` point to my machines.
- **Login screen:** the keyboard layout (`us`) and default desktop (Umbriel) in `modules/pc/greetd.nix`.
- **Monitors:** to set the resolution, refresh rate and scale, add `monitors` to your host as in [`workstation`](modules/hosts/workstation/default.nix).
- **My hosts and users:** once yours works, delete mine from `modules/hosts/` and `modules/users/`.
- **Automatic updates (optional):** `.github/workflows/update-flake-lock.yml` updates `flake.lock` every 3 days and merges it if `workstation` is valid and `zenbook` builds. Feel free to delete it and run `nfu` when you want to update. To use it, replace `workstation` and `zenbook` with your host's name, enable the workflow in your fork's **Actions** tab, and allow Actions to create pull requests in **Settings → Actions → General**.

## Development environments

[devenv](https://devenv.sh/) is already installed, and I strongly recommend it for development. Each project gets its own languages, tools and services, such as PostgreSQL or Redis, without installing anything system-wide. See [Getting started](https://devenv.sh/getting-started/) to set one up.

Node, Rust and Python are still there for quick scripts and tools, in [`dev.nix`](modules/pc/dev.nix).

## My machines

The names come from the Adeptus Mechanicus of Warhammer 40k:

- `omnissiah` (`workstation`, desktop with AMD GPU): the Machine God, the source of all knowledge and the spirit inside every machine.
- `servitor` (`zenbook`, ASUS Zenbook laptop): a mind-wiped cyborg that obediently serves the Omnissiah.

## License

The code is [MIT](LICENSE). The wallpapers in `assets/wallpapers/` come from [gruvbox-wallpapers](https://github.com/AngelJumbo/gruvbox-wallpapers), with credit to their original authors.
