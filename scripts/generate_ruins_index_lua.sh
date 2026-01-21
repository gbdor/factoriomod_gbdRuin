#!/usr/bin/env bash
set -u
set -o pipefail
shopt -s nullglob

normalize() {
    sed 's/ /_/g' <<< "$1"
}


# ----------------------------------------
# configuration
# ----------------------------------------
BASE_DIR="../ruins/"


# ----------------------------------------
# static parts
# ----------------------------------------

HEADER='-- A "list" of ruins, including their names
--- @type Ruin[]
local ruins = {}

for _, name in pairs({
'

FOOTER='}) do
    if debug_log then log(string.format("Loading name='%s' ...", name)) end

    ---@type Ruin Individual ruin, file name becomes ruins name
    local ruin = require(name)
    ruin.name = name
    ruins[#ruins + 1] = ruin
end

return ruins
'

# ----------------------------------------
# Process directories (small, medium, large)
# ----------------------------------------

for dir in ${BASE_DIR}/*/; do
    dir="${dir%/}"

    lua_files=("$dir"/*.lua)

    [ ${#lua_files[@]} -gt 0 ] || continue

    # ----------------------------------------
    # Rename files if needed
    # ----------------------------------------
    for file in "${lua_files[@]}"; do
        fname="${file##*/}"

        # skip __init__.lua
        [ "$fname" = "__init__.lua" ] && continue

        norm="$(normalize "$fname")"

        if [ "$fname" != "$norm" ]; then
            echo "Renaming: $file -> $dir/$norm" >&2
            mv --verbose "$file" "$dir/$norm"
        fi
    done

    # Refresh file list after rename
    lua_files=("$dir"/*.lua)

    # ----------------------------------------
    # Generate __init__.lua
    # ----------------------------------------
    init_file="$dir/__init__.lua"

    echo "Creating $init_file" >&2

    {
        printf "\n%s" "$HEADER"

        for file in "${lua_files[@]}"; do
            fname="${file##*/}"

            [ "$fname" = "__init__.lua" ] && continue

            base="${fname%.lua}"
            echo "  \"$base\","
        done

        
        printf "%s\n" "$FOOTER"
    } > "$init_file"

done
