set -l failed 0

for compositor in umbriel mango
    echo $compositor

    set -l results $XDG_RUNTIME_DIR/nixos-login-tests/$compositor
    rm -rf $results
    mkdir -p $results

    # Builds the VM from _login.nix, together with a copy of login.py.
    set -l vm_test $results/driver
    nix build ~/nixos-config#checks.x86_64-linux.$compositor-login.driver --out-link $vm_test
    or return 1

    # Starts the VM and runs login.py (test-script is that copy).
    $vm_test/bin/nixos-test-driver --test-script $vm_test/test-script --output_directory $results &>$results/test.log
    or set failed 1

    # Prints the steps found in the log, then links to the files.
    string replace -rf '.*finished: subtest: (.*), in (.*) seconds.*' '  ✓ $1 ($2s)' <$results/test.log
    string replace -rf '.*Test "(.*)" failed with error: (.*)' '  ✗ $1: $2' <$results/test.log
    for file in $results/*.png $results/test.log
        echo "  file://$file"
    end
end

return $failed
