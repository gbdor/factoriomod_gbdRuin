#!/usr/bin/env bash
set -u
set -o pipefail

shopt -s nullglob

BASE_DIR="./ruins/"
OUTPUT_FILE="ruins-index.lua"
MV_COMMAND=(mv --verbose)

# --------------------------------------------------
# Normalize strings (letters, digits, underscores only)
# --------------------------------------------------
normalize() {
    sed 's/[^A-Za-z0-9_]/_/g' <<< "$1"
}


# --------------------------------------------------
# Safe mv wrapper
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
# Ensure "name" property inside Lua table (after first "{")
# --------------------------------------------------
ensure_name_property() {
    local file="$1"
    local expected_name="$2"

    # Use sed to insert or replace name property after first "{"
    sed -i.bak -e "
        0,/{/{
            /{/{
                N
                /\n\s*name\s*=/{
                    # Replace existing name line
                    s/\(\n\s*\)name\s*=.*$/\1name = \"$expected_name\",/
                }
                t done
                # If no name line, insert it
                s/{/{\n  name = \"$expected_name\",/
                :done
            }
        }
    " "$file"

    rm -f "$file.bak"
}

# --------------------------------------------------
# Canonicalize Lua require paths
# --------------------------------------------------
canonical_path() {
    local path="$1"
    # Remove leading ./ if present
    path="${path#./}"
    # Collapse multiple slashes
    path="$(echo "$path" | sed 's|//\+|/|g')"
    echo "$path"
}

# --------------------------------------------------
# START SCRIPT OUTPUT TO FILE
# --------------------------------------------------
# Empty output file first
: > "$OUTPUT_FILE"


# --------------------------------------------------
# Process directories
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
    printf 'local %s = {\n' "$norm_dir" >> "$OUTPUT_FILE"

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

        # Ensure name property matches normalized file basename
        ensure_name_property "$target" "$norm"

        # Construct relative path and normalize it
        rel_path="$BASE_DIR/$norm_dir/$norm"
        rel_path="$(canonical_path "$rel_path")"

        # Output Lua require line
        printf '  require("%s"),\n' "$rel_path" >> "$OUTPUT_FILE"
    done

    # Close Lua table
    printf '}\n\n' >> "$OUTPUT_FILE"
done


# Footer
printf 'return {
  ruinpack_name="gbdruins",  
  small=_small,
  medium=_medium,
  large=_large,
}\n\n'  >> "$OUTPUT_FILE"

