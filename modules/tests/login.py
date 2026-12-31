import json
import shlex
from datetime import timedelta


def run_test(machine, subtest, test_user: str, test_uid: int, compositor: str) -> None:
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
        # Gives the wallpaper time to appear in the screenshot.
        machine.sleep(duration=timedelta(seconds=1))
        machine.screenshot("2-desktop")
