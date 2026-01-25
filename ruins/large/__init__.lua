
-- A "list" of ruins, including their names
--- @type Ruin[]
local ruins = {}

for _, name in pairs({
  "Quality_Prod_modules",
  "bus_line",
  "large_solar",
  "logistics_hub",
  "modules-factory",
  "rocket_silo_array",
  "solar_chunk_array",
  "spaghetti_hub",
  "wood_chests",
}) do
    if debug_log then log(string.format("Loading name=%s ...", name)) end

    ---@type Ruin Individual ruin, file name becomes ruins name
    local ruin = require(name)
    ruin.name = name
    ruins[#ruins + 1] = ruin
end

return ruins

