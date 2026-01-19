local small_ruins = {
  require("ruins/Blue-Chip-S"),
  require("ruins/Con-Bot-S"),
  require("ruins/Green-Chip-S"),
  require("ruins/Red-Chip-S"),
  require("ruins/Filter-Inserter-S"),
  require("ruins/Power-S"),
}
local small_ruins_RPGsystem = {
  require("ruins/Craft-Potion-S"),
  require("ruins/Exp-Potion-S"),
  require("ruins/Heal-Potion-S"),
  require("ruins/Speed-Potion-S"),
  require("ruins/Forget-Potion-S"),
}
local small_ruins_angelsrefining = {
  require("ruins/Sludge-S"),
  require("ruins/Sulfuric-Acid-S"),
}
local small_ruins_robotarmy = {
  require("ruins/BattleBot-S"),
  require("ruins/Clockwork-S"),
  require("ruins/FlameBot-S"),
  require("ruins/RocketBot-S"),
  require("ruins/Terminator-S"),
}
local medium_ruins = {
  require("ruins/AProvider-Box-M"),
  require("ruins/Blue-Red-Chips-M"),
  require("ruins/Buffer-Box-M"),
  require("ruins/Con-Bot-M"),
  require("ruins/Logi-Bot-M"),
  require("ruins/Lube-M"),
  require("ruins/Nuke-Rods-M"),
  require("ruins/Provider-Box-M"),
  require("ruins/Red-Green-Chips-M"),
  require("ruins/Req-Box-M"),
  require("ruins/Storage-Box-M"),
  require("ruins/Inv-Bat-M"),
  require("ruins/Inv-Solar-M"),
  require("ruins/Inv-Modular-M"),
  require("ruins/Inv-Lpd-M"),
  require("ruins/Inv-Shield-M"),
  require("ruins/Landfill-M"),
  require("ruins/Flame-Science-M"),
}
local medium_ruins_RPGsystem = {
  require("ruins/RPG-M"),
}
local medium_ruins_angelspetrochem = {
  require("ruins/Air-Filter-M"),
  require("ruins/Electrolyser-M"),
  require("ruins/Gas-Refinery-M"),
}
local medium_ruins_angelsrefining = {
  require("ruins/Barrels-M"),
  require("ruins/Hydro-plant-M"),
  require("ruins/Sulfuric-Acid-M"),
  require("ruins/Washing-M"),
}
local medium_ruins_robotarmy = {
  require("ruins/Droids-M"),
}
local medium_ruins_Aircraft = {
  require("ruins/Cargo-Plane-M"),
}
local large_ruins = {
  require("ruins/Blue-L"),
  require("ruins/Mil-Tech-L"),
  require("ruins/Reactor-L"),
  require("ruins/Roboport-L"),
  require("ruins/Inv-L"),
  require("ruins/Ammo-Dump-L"),
  require("ruins/Builder-Station-L"),
}
local large_ruins_RPGsystem = {
  require("ruins/RPG-L"),
}
local large_ruins_angelspetrochem = {
  require("ruins/Electric-Steam-L"),
}
local large_ruins_angelsrefining = {
  require("ruins/Ore-Crush-Sort-L"),
  require("ruins/Filtration-Unit-L"),
}
local large_ruins_angelssmelting = {
  require("ruins/Casting-L"),
}
local large_ruins_angelsrefining_angelspetrochem = {
  require("ruins/Crystalize4-L"),
  require("ruins/Electrolyser-L"),
}
local large_ruins_RPGsystem_angelspetrochem = {
  require("ruins/Lazors-L"),
}

local ruins_attached_to = {}
local max_tick_attach_retry = nil

local function add_ruins_to_set(base_ruins)
  -- Add the silly ruins to the existing ruins.
  for _, ruin in pairs(small_ruins) do
    table.insert(base_ruins.small, ruin)
  end
  for _, ruin in pairs(medium_ruins) do
    table.insert(base_ruins.medium, ruin)
  end
  for _, ruin in pairs(large_ruins) do
    table.insert(base_ruins.large, ruin)
  end
  if storage.RPGsystem then
    for _, ruin in pairs(small_ruins_RPGsystem) do
      table.insert(base_ruins.small, ruin)
    end
    for _, ruin in pairs(medium_ruins_RPGsystem) do
      table.insert(base_ruins.medium, ruin)
    end
    for _, ruin in pairs(large_ruins_RPGsystem) do
      table.insert(base_ruins.large, ruin)
    end
  end
  if storage.angelspetrochem then
    for _, ruin in pairs(medium_ruins_angelspetrochem) do
      table.insert(base_ruins.medium, ruin)
    end
    for _, ruin in pairs(large_ruins_angelspetrochem) do
      table.insert(base_ruins.large, ruin)
    end
  end
  if storage.angelsrefining then
    for _, ruin in pairs(small_ruins_angelsrefining) do
      table.insert(base_ruins.small, ruin)
    end
    for _, ruin in pairs(medium_ruins_angelsrefining) do
      table.insert(base_ruins.medium, ruin)
    end
    for _, ruin in pairs(large_ruins_angelsrefining) do
      table.insert(base_ruins.large, ruin)
    end
  end
  if storage.robotarmy then
    for _, ruin in pairs(small_ruins_robotarmy) do
      table.insert(base_ruins.small, ruin)
    end
    for _, ruin in pairs(medium_ruins_robotarmy) do
      table.insert(base_ruins.medium, ruin)
    end
  end
  if storage.Aircraft then
    for _, ruin in pairs(medium_ruins_Aircraft) do
      table.insert(base_ruins.medium, ruin)
    end
  end
  if storage.angelssmelting then
    for _, ruin in pairs(large_ruins_angelssmelting) do
      table.insert(base_ruins.large, ruin)
    end
  end
  if storage.angelsrefining and storage.angelspetrochem then
    for _, ruin in pairs(large_ruins_angelsrefining_angelspetrochem) do
      table.insert(base_ruins.large, ruin)
    end
  end
  if storage.RPGsystem and storage.angelspetrochem then
    for _, ruin in pairs(large_ruins_RPGsystem_angelspetrochem) do
      table.insert(base_ruins.large, ruin)
    end
  end

  replace_entity_name_in_all_ruins(base_ruins, "sand-rock-big", "big-sand-rock")
  replace_entity_name_in_all_ruins(base_ruins, "rock-huge", "huge-rock")
  replace_entity_name_in_all_ruins(base_ruins, "rock-big", "big-rock")
  if storage.angelsrefining then
    -- Replace rocks with trees, otherwise Angel replaces them with larger rocks- blocking chest placement.
    replace_entity_name_in_all_ruins(base_ruins, "big-rock", "tree-04")
  end
end

local function make_ruin_set()
  -- Get the base ruin set of the AbandonedRuins mod. This creates a copy of that ruin set.
  local base_ruins = remote.call("AbandonedRuins", "get_ruin_set", "base") or {["small"] = {}, ["medium"] = {}, ["large"] = {}}

  add_ruins_to_set(base_ruins)

  -- Provide the extended and modified ruin set as the "silly" set.
  remote.call("AbandonedRuins", "add_ruin_sets", "silly", base_ruins)
end

local function ruinset_contains_self(current_ruins)
  local startswith = "silly-"
  for _, ruin in pairs(current_ruins["large"]) do
    if ruin.name and ruin.name:sub(1,#startswith) == startswith then
      return true
    end
  end
  return false
end

local function try_attach_ruins_to_set(current_ruins)
  if not ruinset_contains_self(current_ruins) then
    add_ruins_to_set(current_ruins)
    return true
  end
  return false
end

-- Delayed attachment for mods later in mod order
local function handle_on_tick(event)
  if not max_tick_attach_retry then
    max_tick_attach_retry = event.tick + 1
  elseif event.tick > max_tick_attach_retry then
    max_tick_attach_retry = nil
    script.on_event(defines.events.on_tick, nil)
    return
  end

  local current_set = settings.global["current-ruin-set"].value
  if current_set == "base" or current_set == "silly" or ruins_attached_to[current_set] or (not settings.global["SillyRuins-attach-to-current-set"].value) then
    max_tick_attach_retry = nil
    script.on_event(defines.events.on_tick, nil)
    return
  end

  -- Get the current ruin set of the AbandonedRuins mod. This creates a copy of that ruin set.
  local current_ruins = remote.call("AbandonedRuins", "get_ruin_set", current_set) or {["small"] = {}, ["medium"] = {}, ["large"] = {}}
  if (not next(current_ruins["small"])) and (not next(current_ruins["medium"])) and (not next(current_ruins["large"])) then
    return
  end

  if not try_attach_ruins_to_set(current_ruins) then return end

  -- Override the current ruin set.
  remote.call("AbandonedRuins", "add_ruin_sets", current_set, current_ruins)
  ruins_attached_to[current_set] = true
  max_tick_attach_retry = nil
  script.on_event(defines.events.on_tick, nil)
end

local function attach_ruin_set(should_delay)
  local current_set = settings.global["current-ruin-set"].value
  if current_set == "base" or current_set == "silly" or ruins_attached_to[current_set] then
    return
  end

  -- Get the current ruin set of the AbandonedRuins mod. This creates a copy of that ruin set.
  local current_ruins = remote.call("AbandonedRuins", "get_ruin_set", current_set) or {["small"] = {}, ["medium"] = {}, ["large"] = {}}
  if (
      ((not next(current_ruins["small"])) and (not next(current_ruins["medium"])) and (not next(current_ruins["large"])))
      or should_delay
    ) then
    max_tick_attach_retry = nil
    script.on_event(defines.events.on_tick, handle_on_tick)
    return
  end

  if not try_attach_ruins_to_set(current_ruins) then return end

  -- Override the current ruin set.
  remote.call("AbandonedRuins", "add_ruin_sets", current_set, current_ruins)
  ruins_attached_to[current_set] = true
end

local function detach_from_all()
  for ruin_set in pairs(ruins_attached_to) do
    local ruins = remote.call("AbandonedRuins", "get_ruin_set", ruin_set)
    for _, size in pairs({"small", "medium", "large"}) do
      for key, ruin in pairs(ruins[size]) do
        if ruin.name and ruin.name:sub(1,#"silly-") == "silly-" then
          ruins[size][key] = nil
        end
      end
    end
    remote.call("AbandonedRuins", "add_ruin_sets", ruin_set, ruins)
    ruins_attached_to[ruin_set] = nil
  end
end

local function handle_on_mod_setting_changed(event)
  if event.setting == "SillyRuins-attach-to-current-set" or event.setting == "current-ruin-set" then
    max_tick_attach_retry = nil
    script.on_event(defines.events.on_tick, nil)
    if (not settings.global["SillyRuins-attach-to-current-set"].value) or (not ruins_attached_to[settings.global["current-ruin-set"].value]) then
      detach_from_all()
    end
    if settings.global["SillyRuins-attach-to-current-set"].value then
      attach_ruin_set()
    end
  end
end

local function make_optional_modlist()
  storage.RPGsystem = script.active_mods["RPGsystem"]
  storage.angelspetrochem = script.active_mods["angelspetrochem"]
  storage.angelsrefining = script.active_mods["angelsrefining"]
  storage.robotarmy = script.active_mods["robotarmy"]
  storage.Aircraft = script.active_mods["Aircraft-space-age"]
  storage.angelssmelting = script.active_mods["angelssmelting"]
end

local function handle_on_init()
  make_optional_modlist()
  make_ruin_set()
  if settings.global["SillyRuins-attach-to-current-set"].value then
    local should_delay = true
    attach_ruin_set(should_delay)
  end
end

local function handle_on_load()
  make_ruin_set()
  if settings.global["SillyRuins-attach-to-current-set"].value then
    local should_delay = true
    attach_ruin_set(should_delay)
  end
end

-- The ruin set is created always when the game is loaded, since the ruin sets are not save/loaded by AbandonedRuins.
--  Since this is using on_load, we must be sure that it always produces the same result for everyone.
--   Luckily, it's okay to do ruin changes based on a startup setting here since those cannot change during the game.
script.on_init(handle_on_init)
script.on_load(handle_on_load)
script.on_configuration_changed(handle_on_init)
script.on_event(defines.events.on_runtime_mod_setting_changed, handle_on_mod_setting_changed)

function replace_entity_name_in_all_ruins(ruin_set, value, replacement)
  for _, ruin in pairs(ruin_set.small) do
    replace_entity_name(ruin, value, replacement)
  end
  for _, ruin in pairs(ruin_set.medium) do
    replace_entity_name(ruin, value, replacement)
  end
  for _, ruin in pairs(ruin_set.large) do
    replace_entity_name(ruin, value, replacement)
  end
end

function replace_entity_name(ruin, name, replacement)
  if not (ruin.entities and next(ruin.entities) ~= nil) then return end
  for _, entity in pairs(ruin.entities) do
    if entity[1] and entity[1] == name then
      entity[1] = replacement
    end
  end
end