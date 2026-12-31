# Body of the `ntest` fish function (modules/pc/shell.nix). Runs the login tests
# and shows each step. Screenshots and logs go to the runtime directory.
set -l repo $argv[1]
if test -z "$repo"
    set repo (git rev-parse --show-toplevel 2>/dev/null)
end
if test -z "$repo"; or not test -f "$repo/modules/tests/checks.nix"
    echo 'ntest: run from the config checkout, or pass its path' >&2
    return 2
end
if not test -d "$XDG_RUNTIME_DIR"
    echo 'ntest: XDG_RUNTIME_DIR is required for transient test output' >&2
    return 2
end

set -l result 0
for test in umbriel mango
    echo $test
    set -l output "$XDG_RUNTIME_DIR/nixos-login-tests/$test"
    mkdir -p "$output"
    or return 1
    rm -f "$output/greeter.png" "$output/desktop.png" "$output/test.log"

    if not nix build --out-link "$output/driver" "$repo#checks.x86_64-linux.$test-login.driver"
        set result 1
        continue
    end

    "$output/driver/bin/nixos-test-driver" -o "$output" >"$output/test.log" 2>&1
    set -l run_status $status
    sed -n \
        -e 's/.*(finished: subtest: \(.*\), in \(.*\) seconds).*/  ✓ \1 (\2s)/p' \
        -e 's/.*Test "\(.*\)" failed with error: \(.*\)/  ✗ \1: \2/p' \
        "$output/test.log"
    if test $run_status -ne 0
        echo "  test failed; full log: $output/test.log" >&2
        set result 1
    end

    # Clickable links
    for path in "$output/greeter.png" "$output/desktop.png"
        if test -f "$path"
            printf '  %s: \e]8;;file://%s\a%s\e]8;;\a\n' (basename "$path") "$path" "$path"
        end
    end
end
return $result
