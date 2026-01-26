
-- A "list" of ruins, including their names
--- @type Ruin[]
local ruins = {}

for _, name in pairs({
  "bus_inut_merger",
  "chemical_chunk",
  "cooling_circle",
  "defense_line",
  "depolluter",
  "display",
  "energy_lab",
  "heat_exchange",
  "logistic_recycler",
  "multi_incineraor",
  "nuke_lab",
  "pollution_shooter",
  "pollution_storage",
  "recycling_cross",
  "robot_mall",
  "sandboxed_factory",
  "spag_missing_loaders",
  "tanks_by_refinery",
}) do
    if debug_log then log(string.format("Loading name=%s ...", name)) end

    ---@type Ruin Individual ruin, file name becomes ruins name
    local ruin = require(name)
    ruin.name = name
    ruins[#ruins + 1] = ruin
end

return ruins

