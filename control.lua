local base_util = require("__core__/lualib/util")
local utils = require("__AbandonedRuins_updated_fork__/lua/utilities")


local RUINSET_NAME = "gbdRuins"

local ruin_set = require("ruins/ruin_set")


---@type boolean
debug_log = settings.global["ruins-enable-debug-log"].value


local function make_ruin_set()

  -- This ruinset does not depend on others, nor include any externals
  -- It is intended to be played with "all included" meta-ruinset anyway :)
  local gbd_ruinset = ruin_set

  -- Provide an expanded and modified set of ruins as a “base” set. Or choose your ruin-set name here, e.g. "krastorio2"
  if debug_log then log(string.format("[GbdRuins] Registering standalone ruinset '%s'. Contents %s", RUINSET_NAME, utils.dump_ruin_set(gbd_ruinset))) end 
  remote.call("AbandonedRuins", "add_ruin_sets", RUINSET_NAME, gbd_ruinset)

  --re-read registered ruinsets and log the current status
  local reread_ruinset = remote.call("AbandonedRuins", "get_ruin_set", RUINSET_NAME)
  if debug_log then log(string.format("[GbdRuins] Re-read ruinset is %s", utils.dump_ruin_set(reread_ruinset))) end
end



-----------------------------------
-- SCRIPT ENTRY POINT
-----------------------------------
-- A ruin set is always created when loading the game, as ruin sets are not saved/loaded by AbandonedRuins.
-- Since on_load is used here, we need to make sure it always produces the same result for everyone.
-- Fortunately, you can make changes to ruins based on the launch settings here, as they can't change during the game.
script.on_init(make_ruin_set)
script.on_load(make_ruin_set)
