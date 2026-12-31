import json
import shlex
from datetime import timedelta
from pathlib import Path

from PIL import Image


def middle_pixel_colour(path: str | Path) -> tuple[int, ...]:
    image = Image.open(path).convert("RGB")
    pixel = image.getpixel((image.width // 2, image.height // 2))
    assert isinstance(pixel, tuple)
    return pixel


def similar_colours(a: tuple[int, ...], b: tuple[int, ...]) -> bool:
    return all(abs(x - y) <= 10 for x, y in zip(a, b))


def run_test(machine, subtest, retry, test_user: str, test_uid: int, compositor: str) -> None:
    def noctalia(command: str) -> str:
        return (
            f"runuser -u {shlex.quote(test_user)} -- env XDG_RUNTIME_DIR=/run/user/{test_uid} "
            f"/etc/profiles/per-user/{test_user}/bin/noctalia msg {command}"
        )

    with subtest("Home Manager finishes"):
        machine.wait_for_unit(f"home-manager-{test_user}.service")

    with subtest("login screen"):
        machine.wait_for_unit("greetd.service")
        # Logged once the password field is ready.
        machine.wait_until_succeeds(
            "journalctl -b -t noctalia-greeter | grep -F 'greeter initialized'", timeout=timedelta(seconds=60)
        )
        machine.screenshot("1-greeter")
        machine.send_chars("test\n")

    with subtest(f"{compositor} starts"):
        # Nix wrappers rename the process to ".<name>-wrapped".
        machine.wait_until_succeeds(
            f"pgrep -u {shlex.quote(test_user)} {shlex.quote(f'^[.]?{compositor}')}",
            timeout=timedelta(seconds=30),
        )

    with subtest("Noctalia starts and shows its bar"):
        machine.wait_until_succeeds(noctalia("status"), timeout=timedelta(seconds=30))
        status = json.loads(machine.succeed(noctalia("status")))
        assert status["barVisible"], status
        assert not status["locked"], status

    with subtest("wallpaper is on the screen"):
        wallpaper = machine.succeed(noctalia("wallpaper-get")).strip()
        assert wallpaper, "Noctalia has no active wallpaper"
        machine.succeed(f"test -f {shlex.quote(wallpaper)}")
        machine.copy_from_machine(wallpaper, "wallpaper-source")
        source = Path(machine.out_dir) / "wallpaper-source" / Path(wallpaper).name
        try:
            wallpaper_colour = middle_pixel_colour(source)
        finally:
            source.unlink()
            source.parent.rmdir()

        def wallpaper_drawn(_last_try: bool) -> bool:
            machine.screenshot("2-desktop")
            screen_colour = middle_pixel_colour(f"{machine.out_dir}/2-desktop.png")
            print(f"middle pixel: {screen_colour}, wallpaper: {wallpaper_colour}")
            return similar_colours(screen_colour, wallpaper_colour)

        retry(wallpaper_drawn, timeout=timedelta(seconds=30))
