import json
import os
import shlex
import shutil
import threading
from contextlib import ExitStack, contextmanager
from datetime import timedelta
from pathlib import Path

from PIL import Image, ImageOps


def centre(path: str | Path) -> tuple[int, ...]:
    image = Image.open(path).convert("RGB")
    pixel = image.getpixel((image.width // 2, image.height // 2))
    assert isinstance(pixel, tuple)
    return pixel


@contextmanager
def record_frames(machine):
    lock = threading.Lock()
    if os.environ.get("NTEST_RECORD") != "1":
        yield lock
        return

    frames = Path(machine.out_dir) / "frames"
    frames.mkdir()

    def save_frame(path: Path) -> None:
        with Image.open(path) as image:
            frame = ImageOps.pad(image.convert("RGB"), (1280, 720), color="black")
        frame.save(path)

    first_frame = frames / "000000.png"
    shutil.copyfile(Path(machine.out_dir) / "greeter.png", first_frame)
    save_frame(first_frame)

    stop = threading.Event()
    errors: list[Exception] = []

    def capture() -> None:
        for index in range(1, 121):
            if stop.wait(0.5):
                return
            try:
                with lock:
                    frame = frames / f"{index:06d}.png"
                    machine.screenshot(str(frame))
                    save_frame(frame)
            except Exception as error:
                errors.append(error)
                return

    thread = threading.Thread(target=capture, daemon=True)
    thread.start()
    try:
        yield lock
    finally:
        stop.set()
        thread.join()
        if errors:
            raise RuntimeError("video frame capture failed") from errors[0]
        desktop = Path(machine.out_dir) / "desktop.png"
        if desktop.exists():
            next_frame = len(list(frames.glob("*.png")))
            for index in range(next_frame, next_frame + 2):
                frame = frames / f"{index:06d}.png"
                shutil.copyfile(desktop, frame)
                save_frame(frame)


def run_test(machine, subtest, retry, test_user: str, test_uid: int, compositor: str) -> None:
    def noctalia(command: str) -> str:
        return (
            f"runuser -u {shlex.quote(test_user)} -- env XDG_RUNTIME_DIR=/run/user/{test_uid} "
            f"/etc/profiles/per-user/{test_user}/bin/noctalia msg {command}"
        )

    with ExitStack() as recording:
        with subtest("Home Manager finishes"):
            machine.wait_for_unit(f"home-manager-{test_user}.service")

        with subtest("login screen"):
            machine.wait_for_unit("greetd.service")
            # Logged once the password field is ready.
            machine.wait_until_succeeds(
                "journalctl -b -t noctalia-greeter | grep -F 'greeter initialized'", timeout=timedelta(seconds=60)
            )
            machine.screenshot("greeter")
            screen_lock = recording.enter_context(record_frames(machine))
            with screen_lock:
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
                expected = centre(source)
            finally:
                source.unlink()
                source.parent.rmdir()

            def wallpaper_drawn(_last_try: bool) -> bool:
                with screen_lock:
                    machine.screenshot("desktop")
                shown = centre(f"{machine.out_dir}/desktop.png")
                print(f"centre pixel: {shown}, wallpaper: {expected}")
                return all(abs(a - b) <= 10 for a, b in zip(shown, expected))

            retry(wallpaper_drawn, timeout=timedelta(seconds=30))
