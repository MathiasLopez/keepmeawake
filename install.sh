#!/bin/bash
#
# Installer for keepmeawake.
#
#   ./install.sh              Install (symlink 'keepmeawake' onto your PATH)
#   ./install.sh --uninstall  Remove the symlink
#
set -euo pipefail

LINK_NAME="keepmeawake"

# Resolve the directory this installer lives in, so it works from any CWD.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/keepmeawake.sh"

# Candidate install dirs, in order of preference.
SYSTEM_BIN="/usr/local/bin"
USER_BIN="$HOME/.local/bin"

find_installed() {
    # Echo the path of an existing keepmeawake symlink, if any.
    local dir
    for dir in "$SYSTEM_BIN" "$USER_BIN"; do
        if [[ -L "$dir/$LINK_NAME" ]]; then
            echo "$dir/$LINK_NAME"
            return 0
        fi
    done
    return 1
}

uninstall() {
    local found=1
    local link
    for link in "$SYSTEM_BIN/$LINK_NAME" "$USER_BIN/$LINK_NAME"; do
        if [[ -L "$link" ]]; then
            rm -f "$link"
            echo "✓ Removed $link"
            found=0
        fi
    done

    if [[ "$found" -ne 0 ]]; then
        echo "✗ No keepmeawake symlink found in $SYSTEM_BIN or $USER_BIN."
    fi

    echo "  State (if any) is still under ~/.keepmeawake — remove with: rm -rf ~/.keepmeawake"
}

install() {
    if [[ ! -f "$SOURCE" ]]; then
        echo "✗ Cannot find keepmeawake.sh next to this installer ($SOURCE)." >&2
        exit 1
    fi

    chmod +x "$SOURCE"

    # Prefer /usr/local/bin if we can write to it; otherwise ~/.local/bin.
    local target_dir
    if [[ -d "$SYSTEM_BIN" && -w "$SYSTEM_BIN" ]]; then
        target_dir="$SYSTEM_BIN"
    else
        target_dir="$USER_BIN"
        mkdir -p "$target_dir"
    fi

    local target="$target_dir/$LINK_NAME"
    ln -sf "$SOURCE" "$target"
    echo "✓ Installed: $target -> $SOURCE"

    # Warn if the chosen dir isn't on PATH.
    case ":$PATH:" in
        *":$target_dir:"*)
            echo "✓ '$target_dir' is on your PATH."
            ;;
        *)
            echo "⚠ '$target_dir' is not on your PATH. Add this to ~/.zshrc:"
            echo "    export PATH=\"$target_dir:\$PATH\""
            ;;
    esac

    echo "  Try it:  $LINK_NAME status"
}

case "${1:-}" in
    --uninstall|-u)
        uninstall
        ;;
    "")
        install
        ;;
    *)
        echo "Usage: $0 [--uninstall]" >&2
        exit 1
        ;;
esac
