#!/usr/bin/env bash
#MISE description="Check prerequisites for the action tasks"
#MISE quiet=true
#MISE hide=true

set -euo pipefail

if ! command -v git &> /dev/null; then
    echo "❌ Git is not installed"
    exit 1
fi

if ! command -v yq &> /dev/null; then
    echo "❌ yq is not installed (run: mise install)"
    exit 1
fi

# The tests simulate dates with GNU date -d (BSD date on macOS does not support it)
if ! date -d "2026-01-01" &> /dev/null; then
    echo "❌ GNU date is required (on macOS: brew install coreutils)"
    exit 1
fi
