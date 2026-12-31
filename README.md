# My computer, written down

*Praise the Omnissiah.*

![Umbriel with Noctalia Shell](assets/umbriel.png)

A [dendritic](https://github.com/mightyiam/dendritic) NixOS configuration in Git, built with [Den](https://github.com/denful/den), that brings together Umbriel, Mango and Noctalia with [local LLMs](modules/features/ai/) on a 16 GB AMD GPU.

## What you get

- **Easy to navigate:** every file is named after what it sets up, and each machine is a short list of what it uses. See [how it's organised](#how-its-organised).
- **A polished desktop:** [Umbriel](https://github.com/noctalia-dev/umbriel) and [Noctalia](https://github.com/noctalia-dev/noctalia) with one Gruvbox look across the desktop, editors and terminals. [Mango](https://github.com/mangowm/mango) is there too: swap `umbriel` for `mango` in your machine's list. I use Umbriel every day, so Mango gets less testing.
- **Local AI on a 16 GB GPU:** tuned llama.cpp presets for models up to 30B, with [measured speeds](modules/features/ai/README.md#benchmarks), connected to the [Pi](https://pi.dev/) coding agent.
- **Ready for daily use:** [devenv](https://devenv.sh/), Node, Rust and Python out of the box. To get [gaming](modules/features/gaming.nix), [containers](modules/features/containers/) or [virtual machines](modules/features/virtualisation.nix), add them to your machine's list.

## How it's organised

Each topic lives in one place, with its system and user settings together. [Den](https://github.com/denful/den) calls these "aspects", and each machine lists the ones it uses.

```
modules/
├── den.nix              connects Den to the hosts and users
├── hosts/               one folder per machine, lists what it uses
├── tests/               proves you can log in to Umbriel and Mango and reach the desktop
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

       # Optional: without this, your monitor runs in its preferred mode, which
       # may not be its fastest. After the first boot, run `umbriel outputs` to
       # find your values.
       # monitors = [
       #   {
       #     output = "DP-3";
       #     width = 3840;
       #     height = 2160;
       #     refresh = 240;
       #     scale = 1; # try 1.25 or more if everything looks tiny
       #     # A second monitor also needs x and y, or it overlaps this one.
       #     # To put it on the right: x = 3840;
       #   }
       # ];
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

   The login screen uses a US keyboard. To change it, edit the `us` value in [`greetd.nix`](modules/pc/greetd.nix) and rebuild.

## Maintenance

- **Update:** run `nfu` to update `flake.lock`, then `nrs` to rebuild.
- **Test before you switch (optional):** run `ntest` from this checkout before `nrs`. It boots the shared desktop config in a VM for both Umbriel and Mango, types the password at the real login screen, and checks that Home Manager, the compositor, the Noctalia bar and the wallpaper all come up. You get a ✓ or ✗ for each step and links to the screenshots, so a broken login shows up in the VM and not on your PC.
- **Flake inputs:** `flake.nix` is generated from the `flake-file.inputs` in `modules/`, so don't edit it by hand. Whenever you add, change or remove an input, run `nix run .#write-flake`.

## My philosophy: keep it simple

I pick a few good tools that already exist and make them work well together, instead of reinventing the wheel.

## License

The code is [MIT](LICENSE). The wallpapers in `assets/wallpapers/` come from [gruvbox-wallpapers](https://github.com/AngelJumbo/gruvbox-wallpapers), with credit to their original authors.
