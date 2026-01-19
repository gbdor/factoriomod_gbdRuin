#!/usr/bin/env bash
set -u
set -o pipefail

BASE_DIR="./"

shopt -s nullglob

for dir in ./*/; do
    # Remove ./ and trailing /
    dir_name="${dir#./}"
    dir_name="${dir_name%/}"

    lua_files=("$dir"*.lua)

    # Skip directories without lua files
    if [ ${#lua_files[@]} -eq 0 ]; then
        continue
    fi

    printf 'local %s = {\n' "$dir_name"

    for file in "${lua_files[@]}"; do
        if [ ! -r "$file" ]; then
            echo "  -- warning: cannot read $file" >&2
            continue
        fi

        base="$(basename "$file" .lua)"

        printf '  require("%s/%s/%s"),\n' "$BASE_DIR" "$dir_name" "$base"
    done

    printf '}\n\n'
done
