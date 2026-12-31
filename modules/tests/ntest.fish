function _ntest_build --argument-names compositor output
    nix build --out-link $output/driver ~/nixos-config#checks.x86_64-linux.$compositor-login.driver
end

function _ntest_run_login_py --argument-names output
    $output/driver/bin/nixos-test-driver -o $output >$output/test.log 2>&1
end

function _ntest_show_steps --argument-names output
    string replace -rf '.*finished: subtest: (.*), in (.*) seconds.*' '  ✓ $1 ($2s)' <$output/test.log
    string replace -rf '.*Test "(.*)" failed with error: (.*)' '  ✗ $1: $2' <$output/test.log
end

function _ntest_show_files --argument-names output
    for file in $output/*.png $output/test.log
        echo "  file://$file"
    end
end

function _ntest_compositor --argument-names compositor
    set -l output $XDG_RUNTIME_DIR/nixos-login-tests/$compositor
    rm -rf $output
    mkdir -p $output

    echo $compositor
    _ntest_build $compositor $output
    or return 1

    _ntest_run_login_py $output
    set -l result $status

    _ntest_show_steps $output
    _ntest_show_files $output
    return $result
end

set -l result 0
for compositor in umbriel mango
    _ntest_compositor $compositor
    or set result 1
end
return $result
