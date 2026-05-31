#!/usr/bin/env bash

set -euo pipefail

TEMPLATE_KVC='./.Eldritch-@@VARIANT@@.kvconfig'
TEMPLATE_SVG='./.Eldritch-@@VARIANT@@.svg'

for f in "$TEMPLATE_KVC" "$TEMPLATE_SVG"; do
    [[ -f "$f" ]] || {
        printf 'Error: template file not found: %s\n' "$f" >&2
        exit 1
    }
done

command -v scour &>/dev/null || {
    printf 'Error: scour is not installed or not in PATH\n' >&2
    exit 1
}

generate() {
    local variant=$1
    local sed_file=$2
    local dir="Eldritch-$variant"

    [[ -f "$sed_file" ]] || {
        printf 'Error: sed file not found: %s\n' "$sed_file" >&2
        exit 1
    }

    mkdir -p "$dir"

    sed -f "$sed_file" "$TEMPLATE_KVC" \
        > "$dir/Eldritch-$variant.kvconfig"

    local tmp
    tmp=$(mktemp)

    sed -f "$sed_file" "$TEMPLATE_SVG" |
    scour \
        --enable-comment-stripping \
        --protect-ids-noninkscape \
        --indent=none \
        -i /dev/stdin \
        -o "$tmp"

    mv "$tmp" "$dir/Eldritch-$variant.svg"

    printf 'Generated %s\n' "$variant"
}

generate "Cthulhu" "Cthulhu.sed"
generate "Abyss"   "Abyss.sed"
generate "Dusk"    "Dusk.sed"
