#!/usr/bin/env bash
set -u
set -o pipefail


shopt -s nullglob

BASE_DIR="."
MV_COMMAND=(echo mv --verbose)


normalize() {
    sed 's/[^A-Za-z0-9_]/_/g' <<< "$1"
}


# --------------------------------------------------
# mv wrapper: keeps output on stderr and captures it
# --------------------------------------------------

safe_mv() {
    local src="$1"
    local dst="$2"
    local mv_err

    mv_err="$(
        "${MV_COMMAND[@]}" "$src" "$dst" 2>&1 1>&2
    )"

    if [ $? -ne 0 ]; then
        echo "warning: rename failed: $src -> $dst" >&2
        echo "mv error: $mv_err" >&2
        return 1
    fi

    return 0
}

# --------------------------------------------------

for dir in ./*/; do
    
    # Skip if no lua files
    lua_files=("$dir"*.lua)
    [ ${#lua_files[@]} -gt 0 ] || continue

    # Normalize directory name once
    raw_dir="${dir##./}"
    raw_dir="${raw_dir%/}"
    norm_dir="$(normalize "$raw_dir")"

    # Start Lua table
    printf 'local %s = {\n' "$norm_dir"

    for file in "${lua_files[@]}"; do
        [ -r "$file" ] || { echo "warning: cannot read $file" >&2; continue; }

        dirpath="${file%/*}"
        fname="${file##*/}"

        # Normalize base name once, as late as possible
        norm="$(normalize "${fname%.lua}")"
        target="$dirpath/$norm.lua"

        # Rename if needed
        if [ "$file" != "$target" ]; then
            echo "${MV_COMMAND[*]} \"$file\" \"$target\"" >&2
            if ! safe_mv "$file" "$target"; then
                continue
            fi
        fi

        # Output Lua require line
        printf '  require("%s/%s/%s"),\n' "$BASE_DIR" "$norm_dir" "$norm"
    done

    # Close Lua table
    printf '}\n\n'
done
