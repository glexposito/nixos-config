# nixos-config

My OS as IaC: a [dendritic](https://github.com/mightyiam/dendritic) NixOS configuration in Git, built with [Den](https://github.com/denful/den), that brings together Umbriel, Mango and Noctalia with [local LLMs](modules/features/ai/) on a 16 GB AMD GPU.

![Umbriel with Noctalia Shell](assets/umbriel.png)

## What you get

- **Easy to navigate:** every file is named after what it sets up, and each machine is a short list of what it uses. See [how it's organised](#how-its-organised).
- **A polished desktop:** [Umbriel](https://github.com/noctalia-dev/umbriel) and [Noctalia](https://github.com/noctalia-dev/noctalia) with one Gruvbox look across the desktop, editors and terminals. [Mango](https://github.com/mangowm/mango) is there too if you prefer it.
- **Local AI on a 16 GB GPU:** tuned llama.cpp presets for models up to 30B, with [measured speeds](modules/features/ai/README.md#benchmarks), connected to the [Pi](https://pi.dev/) coding agent.
- **Ready for daily use:** [devenv](https://devenv.sh/), Node, Rust and Python out of the box. To get [gaming](modules/features/gaming.nix), [containers](modules/features/containers/) or [virtual machines](modules/features/virtualisation.nix), add them to your machine's list.

## How it's organised

Each topic lives in one place, with its system and user settings together. [Den](https://github.com/denful/den) calls these "aspects", and each machine lists the ones it uses.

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
├── desktop/             Umbriel, Mango
│
│   # Off by default, turn on per machine
└── features/
    ├── ai/                  local AI models
    ├── containers/          Podman, Docker, Kiri, k3s
    ├── gaming.nix           Steam, RetroArch, OpenRA, Beyond All Reason
    └── virtualisation.nix   virtual machines
```

## Quick start

You need NixOS installed on an x86_64 machine that boots in UEFI mode.

In these steps, replace `<host>` with a name for your machine and `<user>` with your current account name. Use two different names, and don't reuse an aspect's name, such as `pc` or `gaming`.

> [!IMPORTANT]
> This replaces your current bootloader with Limine. To keep yours, change [`boot.nix`](modules/core/boot.nix) before building.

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

       # `pc` includes everything in modules/pc/. To skip a part, such as Discord:
       # excludes = [ den.aspects.pc.chat ];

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

6. **Check your password before you reboot.** If `<user>` is a new account, it has none yet and you won't be able to log in. Set one with:

   ```bash
   sudo passwd <user>
   ```

   The login screen uses a US keyboard. To change it, edit both `us` values in [`greetd.nix`](modules/pc/greetd.nix) and rebuild.

## Maintenance

- **Update:** run `nfu` to update `flake.lock`, then `nrs` to rebuild.
- **Automatic updates (optional):** [`update-flake-lock.yml`](.github/workflows/update-flake-lock.yml) updates `flake.lock` every 3 days and merges it if the hosts still build. Setup steps are at the top of the file.
- **Flake inputs:** `flake.nix` is generated, so don't edit it. Change the `flake-file.inputs` block in the module that needs the input, like [`kiri.nix`](modules/features/containers/kiri.nix), then run `nix run .#write-flake`. Do the same after deleting a file that has one.

## My philosophy: keep it simple

I want enough tools for everyday work, without unnecessary bloat. I pick good existing components and make them work well together.

AI has made it easy to clone a project or reinvent the wheel, and end up with one more half-baked bespoke tool that someone has to maintain. I'd rather use AI to improve the original, where everyone benefits.

## License

The code is [MIT](LICENSE). The wallpapers in `assets/wallpapers/` come from [gruvbox-wallpapers](https://github.com/AngelJumbo/gruvbox-wallpapers), with credit to their original authors.
