
-- A "list" of ruins, including their names
--- @type Ruin[]
local ruins = {}

for _, name in pairs({
  "beacons",
  "circle_pipe",
  "combinator",
  "copper_mine",
  "pipeline",
  "roboport_with_breaker",
  "solo_furnaces",
  "space_trash",
  "wall_section",
  "weird_inserters",
}) do
    if debug_log then log(string.format("Loading name=%s ...", name)) end

    ---@type Ruin Individual ruin, file name becomes ruins name
    local ruin = require(name)
    ruin.name = name
    ruins[#ruins + 1] = ruin
end

return ruins

