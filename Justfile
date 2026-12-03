[no-exit-message]
check:
    nix develop --command actionlint
    tests/test-coverage-input.sh

[no-exit-message]
pre-commit: check
