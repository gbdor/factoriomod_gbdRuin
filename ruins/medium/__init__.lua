
-- A "list" of ruins, including their names
--- @type Ruin[]
local ruins = {}

for _, name in pairs({
  "cooling_circle",
  "depolluter",
  "display",
  "energy_lab",
  "heat_exchange",
  "multi_incineraor",
  "nuke_lab",
}) do
    if debug_log then log(string.format("Loading name=%s ...", name)) end

    ---@type Ruin Individual ruin, file name becomes ruins name
    local ruin = require(name)
    ruin.name = name
    ruins[#ruins + 1] = ruin
end

return ruins

