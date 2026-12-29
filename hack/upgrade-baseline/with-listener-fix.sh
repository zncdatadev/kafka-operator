#!/usr/bin/env bash
# Run in the clean, detached upgrade worktree. With no command, only test the patch.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
base=d18d27f4578ad4f2acf25c3e4af36f5661ccf183
patch=$here/listener.patch
test_file=internal/controller/upgrade_listener_test.go
if [[ $(git rev-parse HEAD) != "$base" || -n $(git status --porcelain) || -e $test_file ]]; then
    echo "Listener fix requires a clean checkout of $base" >&2
    exit 1
fi

echo "Upgrade and rollback baseline: $base plus deterministic listener ordering"
echo "25a95e814d018b9bf60c415dde1138358d123515d994685c9d6597b2e93b162c  $patch" | sha256sum -c -
git apply --unidiff-zero --check "$patch"
git apply --unidiff-zero "$patch"
trap 'rm -f "$test_file"; git apply --unidiff-zero -R "$patch"' EXIT
cp "$here/listener_test.go.txt" "$test_file"
go test -mod=readonly -count=1 -run '^TestUpgradeListenerOrder$' ./internal/controller
rm "$test_file"
"$@"
