# nixos-config

My OS as IaC: a [dendritic](https://github.com/mightyiam/dendritic) NixOS configuration in Git, built with [Den](https://github.com/denful/den), that brings together Umbriel, Mango and Noctalia with [local LLMs](modules/features/ai/) on a 16 GB AMD GPU.

**Want to try it? Go to the [Quick start](#quick-start).**

![Umbriel with Noctalia Shell](assets/umbriel.png)

## What you get

- **Easy to find your way around:** every file is named after what it sets up, and each machine is a short list of what it uses. Want gaming? Add `gaming` to the list. See [how it's organised](#how-its-organised).
- **A polished desktop:** [Umbriel](https://github.com/noctalia-dev/umbriel) and [Noctalia](https://github.com/noctalia-dev/noctalia) set up to work together, with one Gruvbox look across the desktop, editors and terminals. [Mango](https://github.com/mangowm/mango) and GNOME are there too: add them to your host and you can switch between them on the login screen.
- **Local AI that fits a 16 GB GPU:** llama.cpp presets for models up to 30B, tuned on real hardware, with the [measured speeds](modules/features/ai/README.md#benchmarks). They're already connected to the [Pi](https://pi.dev/) coding agent.
- **Ready for daily use:** gaming with Steam, RetroArch, OpenRA and Beyond All Reason, development with devenv, Node, Rust and Python, containers with Podman, Docker or [Kiri](https://github.com/libracoder/kiri), Kubernetes and virtual machines.

## How it's organised

Every file in `modules/` is named after what it sets up. Looking for the browsers? Open `pc/browsers.nix`.

I follow the [dendritic pattern](https://github.com/mightyiam/dendritic): everything about a topic goes in one place, both the system settings and the user settings managed by [Home Manager](https://github.com/nix-community/home-manager). [Den](https://github.com/denful/den) calls each topic an "aspect" and builds every machine from the ones it lists.

```
modules/
├── den.nix              connects Den to the hosts and users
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
│   # Off by default, turn on per machine
└── features/
    ├── ai/                  local AI models
    ├── containers/          Podman, Docker, Kiri, k3s
    ├── gaming.nix           Steam, RetroArch, OpenRA, Beyond All Reason
    └── virtualisation.nix   virtual machines
```

## Quick start

You need NixOS already installed on an x86_64 machine that boots in UEFI mode. In these steps, replace `<host>` with a name for your machine and `<user>` with the account name you already use. They must be different, and neither can be the name of an existing aspect, such as `pc` or `gaming`.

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
   { den, ... }:
   {
     den.aspects.<user> = {
       includes = [
         den.batteries.primary-user # allows sudo and changing the network settings
         (den.batteries.user-shell "fish") # your login shell
       ];

       # Your account. Den creates it with a home in /home/<user>.
       user = {
         uid = 1000; # must match the output of `id -u`
       };

       homeManager.programs.git.settings.user = {
         name = "Your Name";
         email = "you@example.com";
       };
     };
   }
   ```

4. **Create your machine** in `modules/hosts/<host>/default.nix`:

   ```nix
   { den, ... }:
   {
     den.hosts.x86_64-linux.<host> = {
       hostName = "<host>";
       users.<user> = { };
     };

     den.aspects.<host> = {
       includes = with den.aspects; [
         core
         pc
         umbriel

         # Add features here, for example:
         # ai
       ];

       nixos = {
         imports = [ ./_hardware-configuration.nix ];

         time.timeZone = "Pacific/Auckland";
         i18n.defaultLocale = "en_US.UTF-8";
         system.stateVersion = "26.05"; # copy yours from /etc/nixos/configuration.nix
       };
     };
   }
   ```

   Keep the `stateVersion` you installed NixOS with, even when you upgrade later.

5. **Build it.** Flakes ignore files Git doesn't know about, so add them first:

   ```bash
   git add .
   sudo nixos-rebuild switch --flake .#<host>
   ```

   The first build takes longer because it compiles a few things, such as Umbriel. After that, the config downloads them ready-made.

   From then on, run `nrs` in a new terminal to rebuild.

6. **Check your password before you reboot.** If `<user>` is a new account, it has none yet and you won't be able to log in. Set one with `sudo passwd <user>`.

### Make it yours

To make this config yours, check these in your fork:

- **Your apps and services** won't carry over automatically. Add, remove or adjust them in the file for their topic, such as [`browsers.nix`](modules/pc/browsers.nix) or [`dev.nix`](modules/pc/dev.nix). Keep machine-specific settings in your host file.
- **Leaving something out:** `pc` includes everything in `modules/pc/`. To skip a part, such as Discord, add `excludes = [ den.aspects.pc.chat ];` to your host, next to `includes`.
- **Features** are off by default. To turn one on, add it to your host's `includes` list, like `gaming`, `ai` or `podman`. To turn it off, remove it. If none of your hosts use one, you can delete its file too, then run `nix run .#write-flake`. To add your own, copy how [`gaming.nix`](modules/features/gaming.nix) does it. Keep `modules/desktop/noctalia.nix`, though: the login screen uses its theme.
- **Flake inputs:** don't edit `flake.nix`, it's generated. Each file in `modules/` declares the inputs it needs, like [`kiri.nix`](modules/features/containers/kiri.nix), and the shared ones are in [`inputs.nix`](modules/inputs.nix). After changing one, run `nix run .#write-flake`.
- **Weather location:** `location.address` in `modules/desktop/noctalia.nix`.
- **Login screen:** the keyboard layout (`us`) in `modules/pc/greetd.nix`. The default desktop follows the ones your host includes: Umbriel first, then Mango, then GNOME.
- **Monitors:** to set the resolution, refresh rate and scale, add `monitors` to your host as in [`workstation`](modules/hosts/workstation/default.nix).
- **My hosts and users:** once yours works, delete `workstation/` and `zenbook/` from `modules/hosts/`, and `guille.nix` and `sol.nix` from `modules/users/`. Keep `modules/hosts/monitors.nix`.
- **Automatic updates (optional):** `.github/workflows/update-flake-lock.yml` updates `flake.lock` every 3 days and merges it if `workstation` is valid and `zenbook` builds. Feel free to delete it and run `nfu` (updates `flake.lock`) and rebuild when you want to update. To use it, replace `workstation` and `zenbook` with your host's name, enable the workflow in your fork's **Actions** tab, and allow Actions to create pull requests in **Settings → Actions → General**.

## Development environments

[devenv](https://devenv.sh/) is already installed, and I strongly recommend it for development. Each project gets its own languages, tools and services, such as PostgreSQL or Redis, without installing anything system-wide. See [Getting started](https://devenv.sh/getting-started/) to set one up.

Node, Rust and Python are still there for quick scripts and tools, in [`dev.nix`](modules/pc/dev.nix).

## My philosophy: keep it simple

I want enough tools for everyday work, without unnecessary bloat. Rather than reinvent the wheel, I pick good existing components and make them work well together.

I also try not to fork things just for the sake of it. AI makes that easy, but a fork still has to be maintained. If configuration can't do the job, I'd rather use AI to help contribute the change upstream, where everyone benefits.

## My machines

The names come from the Adeptus Mechanicus of Warhammer 40k:

- `omnissiah` (`workstation`, desktop with AMD GPU): the Machine God, the source of all knowledge and the spirit inside every machine.
- `servitor` (`zenbook`, ASUS Zenbook laptop): a mind-wiped cyborg that obediently serves the Omnissiah.

## License

The code is [MIT](LICENSE). The wallpapers in `assets/wallpapers/` come from [gruvbox-wallpapers](https://github.com/AngelJumbo/gruvbox-wallpapers), with credit to their original authors.
