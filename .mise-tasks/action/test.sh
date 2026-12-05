#!/usr/bin/env bash
#MISE description="Test the tag generation of the action"
#MISE depends=["action:check-prerequisites"]

set -euo pipefail

# Run the real generate-tag script of action.yml against throwaway git repositories,
# with a simulated date, and check the tag and version it writes to GITHUB_OUTPUT.

root="${MISE_PROJECT_ROOT:-$PWD}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

script="$tmp/generate-tag.sh"
yq '.runs.steps[] | select(.id == "generate-tag") | .run' "$root/action.yml" > "$script"
if [[ ! -s "$script" ]]; then
    echo "❌ Step 'generate-tag' not found in action.yml"
    exit 1
fi

# date is replaced by a function that answers for FAKE_DATE; bash child processes inherit it
date() { command date -d "$FAKE_DATE" "$@"; }
export -f date

run_number=42
failures=0

# Usage: check <name> <date> <prefix> <expected tag> [existing tags...]
check() {
    local name="$1" fake_date="$2" prefix="$3" expected="$4"
    shift 4

    local repo output tag version object
    repo="$(mktemp -d "$tmp/repo.XXXXXX")"
    output="$repo.out"
    git -C "$repo" init -q
    # Tags point to an empty blob, so no commit (and no git identity) is needed
    object="$(git -C "$repo" hash-object -w --stdin < /dev/null)"
    for existing in "$@"; do
        git -C "$repo" tag "$existing" "$object"
    done

    (
        cd "$repo"
        FAKE_DATE="$fake_date" INPUT_TAG_PREFIX="$prefix" GITHUB_RUN_NUMBER="$run_number" \
            GITHUB_OUTPUT="$output" bash "$script" > /dev/null
    )

    tag="$(sed -n 's/^tag=//p' "$output")"
    version="$(sed -n 's/^version=//p' "$output")"

    if [[ "$tag" == "$expected" && "$version" == "$expected+$run_number" ]]; then
        echo "✅ $name: $tag"
    else
        echo "❌ $name: expected $expected (+$run_number), got tag '$tag', version '$version'"
        failures=$((failures + 1))
    fi
}

check "first tag of the week" 2026-12-04 "" 26.49.0
check "next patch after the highest one" 2026-12-04 "" 26.49.3 26.49.0 26.49.2
check "non-numeric patches are ignored" 2026-12-04 "" 26.49.1 26.49.0 26.49.foo 26.49.1.2 26.490.7
check "patch with a leading zero" 2026-12-04 "" 26.49.9 26.49.08
check "two-digit patch" 2026-12-04 "" 26.49.11 26.49.9 26.49.10
check "other weeks are ignored" 2026-12-04 "" 26.49.0 26.48.5 25.49.3
check "prefix" 2026-12-04 "api-" api-26.49.6 api-26.49.5 26.49.9
check "week without leading zero" 2026-02-02 "" 26.6.0
check "ISO year ahead of the calendar year" 2025-12-29 "" 26.1.0
check "ISO year behind the calendar year" 2027-01-01 "" 26.53.0

if (( failures > 0 )); then
    echo "❌ $failures test(s) failed"
    exit 1
fi
echo "✅ All tests passed"
