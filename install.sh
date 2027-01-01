#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Installs Bezel for the current user. No root, no questions. Options are passed on to `bezel install`:
#   --dark | --light   switch to Bezel right away instead of letting you pick it in System Settings
#   --accent=COLOUR    orange lavender sage pink gray green red
#   --no-follow        do not react when a theme is picked in System Settings
# Everything is inside main(), so a download that breaks off half way runs nothing.
set -eu

main() {
    repo=SyedMustafaAhmad/kde-bezel
    ref=${BEZEL_REF:-main}                     # a branch, tag or commit
    here=$(CDPATH='' cd -- "$(dirname -- "$0")" 2>/dev/null && pwd || echo /)
    if [ -f "$here/bin/bezel" ] && [ -d "$here/dist/share" ]; then
        exec sh "$here/bin/bezel" install "$@"
    fi
    tmp=$(mktemp -d)
    trap 'rm -rf "${tmp:?}"' EXIT
    url=https://codeload.github.com/$repo/tar.gz/$ref
    echo "Downloading Bezel ($ref)..."
    if command -v curl >/dev/null 2>&1; then curl -fsSL "$url" -o "$tmp/bezel.tar.gz"
    elif command -v wget >/dev/null 2>&1; then wget -qO "$tmp/bezel.tar.gz" "$url"
    else echo "curl or wget is needed." >&2; exit 1; fi
    mkdir "$tmp/src"
    tar -xzf "$tmp/bezel.tar.gz" -C "$tmp/src" --strip-components=1
    sh "$tmp/src/bin/bezel" install "$@"
}
main "$@"
