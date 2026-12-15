#!/bin/bash
# Runs the test suite here and on the upstream commit this branch builds on, and fails only on a
# test that fails here but passes there: some need a real display or model, which a runner lacks.
set -uo pipefail
BASE="$(git merge-base HEAD upstream/main)"
echo "Baseline: upstream $(git log -1 --format='%h %s' "$BASE")"
git worktree add --detach "$RUNNER_TEMP/base" "$BASE" >/dev/null || exit 1
command -v xcodegen >/dev/null || brew install xcodegen || exit 1

# The fork's own suites live in files upstream's committed project doesn't list, so regenerate.
run_suite() {
    local dir="$1" name="$2"
    echo "::group::Tests on $name"
    (
        cd "$dir" && xcodegen generate --quiet && xcodebuild test -project Tinycast.xcodeproj \
            -scheme Tinycast -destination "platform=macOS,arch=$(uname -m)" \
            -derivedDataPath "$RUNNER_TEMP/$name-DerivedData" \
            -resultBundlePath "$RUNNER_TEMP/$name.xcresult" \
            CODE_SIGN_IDENTITY=- -quiet
    ) 2>&1 | tee "$RUNNER_TEMP/$name.log"
    echo "::endgroup::"
}
run_suite . branch
git checkout -- Tinycast.xcodeproj && git clean -fdq Tinycast.xcodeproj
run_suite "$RUNNER_TEMP/base" upstream

# One line per failed test, or a marker when no test ran at all.
failures() {
    local bundle="$RUNNER_TEMP/$1.xcresult" total
    total="$(xcrun xcresulttool get test-results summary --path "$bundle" 2>/dev/null \
        | jq -r '.totalTestCount // 0')"
    if [ "${total:-0}" -eq 0 ]; then
        echo "__suite_did_not_run__"
        return
    fi
    xcrun xcresulttool get test-results tests --path "$bundle" \
        | jq -r '.. | objects | select(.nodeType == "Test Case" and .result == "Failed")
            | .nodeIdentifier' | sort -u
}
failures branch > "$RUNNER_TEMP/branch.failed"
failures upstream > "$RUNNER_TEMP/upstream.failed"

if grep -q '__suite_did_not_run__' "$RUNNER_TEMP/branch.failed"; then
    echo "::error::The branch's tests did not run; see the build log above"
    exit 1
fi
if grep -q '__suite_did_not_run__' "$RUNNER_TEMP/upstream.failed"; then
    echo "::error::The upstream baseline's tests did not run, so there is nothing to compare with"
    exit 1
fi
comm -12 "$RUNNER_TEMP/branch.failed" "$RUNNER_TEMP/upstream.failed" | while IFS= read -r NAME; do
    echo "::warning::$NAME fails on upstream too, so it is not counted against the branch"
done
NEW="$(comm -23 "$RUNNER_TEMP/branch.failed" "$RUNNER_TEMP/upstream.failed")"
if [ -n "$NEW" ]; then
    while IFS= read -r NAME; do echo "::error::$NAME fails on the branch but passes on upstream"; done <<<"$NEW"
    exit 1
fi
echo "No test fails on the branch that passes on upstream"
