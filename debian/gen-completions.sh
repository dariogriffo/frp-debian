#!/bin/sh
# Generate frpc's and frps's shell completions into a package root.
#
# Usage: gen-completions.sh <dir-with-frpc-and-frps> <package-root>
#
# Used by build_debian.sh (Docker path) and debian/rules (source path), so the
# two packages ship identical completions. Upstream's release tarballs ship
# none; "frpc completion <shell>" / "frps completion <shell>" print cobra's
# scripts. Neither binary reads a config or touches the network for this.
set -eu

BIN=$1
ROOT=$2

BASH_DIR="$ROOT/usr/share/bash-completion/completions"
ZSH_DIR="$ROOT/usr/share/zsh/vendor-completions"
FISH_DIR="$ROOT/usr/share/fish/vendor_completions.d"
mkdir -p "$BASH_DIR" "$ZSH_DIR" "$FISH_DIR"

for p in frpc frps; do
    "$BIN/$p" completion bash > "$BASH_DIR/$p"
    "$BIN/$p" completion zsh  > "$ZSH_DIR/_$p"
    "$BIN/$p" completion fish > "$FISH_DIR/$p.fish"

    # Fail loudly if the output is empty or not what the shells expect.
    grep -q "__start_$p $p\$" "$BASH_DIR/$p"
    grep -q "^#compdef $p\$" "$ZSH_DIR/_$p"
    grep -q "^complete -c $p " "$FISH_DIR/$p.fish"

    chmod 644 "$BASH_DIR/$p" "$ZSH_DIR/_$p" "$FISH_DIR/$p.fish"
done
