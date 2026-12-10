#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cp "$SCRIPT_DIR/bashrc" "$HOME/.bashrc_lab"

SOURCE_LINE='source "$HOME/.bashrc_lab"'

if ! grep -Fxq "$SOURCE_LINE" "$HOME/.bashrc" 2>/dev/null; then
    printf '\n# Conservation Genomics Lab\n%s\n' \
        "$SOURCE_LINE" >> "$HOME/.bashrc"
fi

echo "Conservation Genomics Lab - Environment ready"
