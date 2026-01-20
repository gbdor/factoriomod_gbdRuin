local gbd_ruins = require("ruins/ruins-index")
local ruins_attached_to = {}
local max_tick_attach_retry = nil



-------------------------------
--  HELPER FUNCTION: PrettyPrint
-------------------------------

local function compact_single_element_tables(text)
    local out = {}
    local i = 1
    local lines = {}

    for line in text:gmatch("[^\n]+") do
        table.insert(lines, line)
    end

    while i <= #lines do
        local l1 = lines[i]
        local l2 = lines[i+1]
        local l3 = lines[i+2]

        if l1 and l2 and l3
           and l1:match("{%s*$")
           and not l2:match("{")
           and not l2:match("}")
           and l3:match("^%s*}") then

            -- Merge block into one line
            local prefix = l1:match("^(.*){")
            local inner = l2:match("^%s*(.-)%s*$")
            local merged = prefix .. "{      " .. inner .. "    }"

            table.insert(out, merged)
            i = i + 3
        else
            table.insert(out, l1)
            i = i + 1
        end
    end

    return table.concat(out, "\n")
end


local function pretty_print(tbl, maxDepth, maxLines)
    local MAX_DEPTH = 6
    local MAX_LINES = 30

    if maxDepth == nil then maxDepth=MAX_DEPTH end
    if maxLines == nil then maxLines=MAX_LINES end


    local visited = {}
    local lines = {}
    local line_count = 0

    local function append(line, force)
        if not force then
            line_count = line_count + 1
        end

        if force or line_count <= maxLines then
            table.insert(lines, line)
        elseif line_count == maxLines + 1 then
            table.insert(lines, "...")
        end
    end

    local function contains_name(t, seen)
        if type(t) ~= "table" then return false end
        if seen[t] then return false end
        seen[t] = true

        if rawget(t, "name") ~= nil then
            return true
        end

        for _, v in pairs(t) do
            if contains_name(v, seen) then
                return true
            end
        end
        return false
    end

    local function recurse(t, depth, key_prefix)
        if type(t) ~= "table" then
            append(key_prefix .. tostring(t))
            return
        end

        if visited[t] then
            append(key_prefix .. "<circular reference>")
            return
        end
        visited[t] = true

        local indent = string.rep("  ", depth)
        local child_indent = string.rep("  ", depth + 1)

        local has_name = contains_name(t, {})

        append(key_prefix .. "{", has_name)

        -- Print name first if present
        if rawget(t, "name") ~= nil then
            append(child_indent .. "name = " .. tostring(t.name), true)
        end

        if depth < maxDepth then
            for k, v in pairs(t) do
                if k ~= "name" then
                    local subkey_prefix = child_indent .. tostring(k) .. " = "
                    recurse(v, depth + 1, subkey_prefix)
                end
            end
        else
            append(child_indent .. "...", has_name)
        end

        append(indent .. "}", has_name)
    end

    recurse(tbl, 0, "")
    log(compact_single_element_tables(table.concat(lines, "\n")))
end


local function pretty_print_names_only(tbl)
    local visited = {}
    local lines = {}

    local function append(line)
        table.insert(lines, line)
    end

    -- Detect if subtree contains a "name"
    local function contains_name(t, seen)
        if type(t) ~= "table" then return false end
        if seen[t] then return false end
        seen[t] = true

        if rawget(t, "name") ~= nil then
            return true
        end

        for _, v in pairs(t) do
            if contains_name(v, seen) then
                return true
            end
        end
        return false
    end

    local function recurse(t, depth, key_prefix)
        if type(t) ~= "table" then return end

        if visited[t] then
            append(key_prefix .. "<circular reference>")
            return
        end
        visited[t] = true

        local indent = string.rep("  ", depth)
        local child_indent = string.rep("  ", depth + 1)

        local has_name = contains_name(t, {})
        if not has_name then
            return
        end

        append(key_prefix .. "{")

        -- Print name if present
        if rawget(t, "name") ~= nil then
            append(child_indent .. "name = " .. tostring(t.name))
        end

        for k, v in pairs(t) do
            if k ~= "name" then
                local subkey_prefix = child_indent .. tostring(k) .. " = "
                recurse(v, depth + 1, subkey_prefix)
            end
        end

        append(indent .. "}")
    end

    recurse(tbl, 0, "")

    local outputString = table.concat(lines, "\n")
    log(compact_single_element_tables(outputString))
end

local function find_first_name(t, path, visited)
    if type(t) ~= "table" then return nil end

    visited = visited or {}
    path = path or ""

    if visited[t] then return nil end
    visited[t] = true

    -- Check current table first
    if t.name ~= nil then
        return path .. ".name = " .. tostring(t.name)
    end
    if t.nini ~= nil then
        return path .. ".ruinpack_name = " .. tostring(t.ruinpack_name)
    end

    -- Recurse
    for k, v in pairs(t) do
        local subpath
        if type(k) == "number" then
            subpath = path .. "[" .. k .. "]"
        else
            subpath = path .. "." .. k
        end

        local r = find_first_name(v, subpath, visited)
        if r then return r end
    end

    return nil
end


-----------------------------------


local function add_ruins_to_set(base_ruins)

  log("entering add_ruins_to_set")

  log("")
  log("ruins table from require")
  pretty_print(gbd_ruins,2,10)


  
  for _, ruin in pairs(gbd_ruins["small"]) do
    table.insert(base_ruins.small, {ruin.entities})
  end
  for _, ruin in pairs(gbd_ruins["medium"]) do
    table.insert(base_ruins.medium, {ruin.entities})
  end
  for _, ruin in pairs(gbd_ruins["large"]) do
    table.insert(base_ruins.large, {ruin.entities})
  end

  log("")
  log("dump ruins_table")
  pretty_print(base_ruins,3,40)



  replace_entity_name_in_all_ruins(base_ruins, "sand-rock-big", "big-sand-rock")
  replace_entity_name_in_all_ruins(base_ruins, "rock-huge", "huge-rock")
  replace_entity_name_in_all_ruins(base_ruins, "rock-big", "big-rock")
  if storage.angelsrefining then
    -- Replace rocks with trees, otherwise Angel replaces them with larger rocks- blocking chest placement.
    replace_entity_name_in_all_ruins(base_ruins, "big-rock", "tree-04")
  end
end

local function make_ruin_set()

  log("entering make ruin set")
  -- Get the base ruin set of the AbandonedRuins mod. This creates a copy of that ruin set.
  local base_ruins = remote.call("AbandonedRuins", "get_ruin_set", "base") or {["small"] = {}, ["medium"] = {}, ["large"] = {}}

  log ("base ruins = ")
  pretty_print(base_ruins,2,10)
  log("")

  add_ruins_to_set(base_ruins)

  -- Provide the extended and modified ruin set as the "gbd" set.
  remote.call("AbandonedRuins", "add_ruin_sets", "gbd", base_ruins)
end

local function ruinset_contains_self(current_ruins)
  local startswith = "gbdruins-"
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

  log("entering handle on tick")

  if not max_tick_attach_retry then
    max_tick_attach_retry = event.tick + 1
  elseif event.tick > max_tick_attach_retry then
    max_tick_attach_retry = nil
    script.on_event(defines.events.on_tick, nil)
    return
  end

  local current_set = settings.global["current-ruin-set"].value
  if current_set == "base" or current_set == "gbd" or ruins_attached_to[current_set] or (not settings.global["gbdruins-attach-to-current-set"].value) then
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
  if current_set == "base" or current_set == "gbd" or ruins_attached_to[current_set] then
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
        if ruin.name and ruin.name:sub(1,#"gbdruins-") == "gbdruins-" then
          ruins[size][key] = nil
        end
      end
    end
    remote.call("AbandonedRuins", "add_ruin_sets", ruin_set, ruins)
    ruins_attached_to[ruin_set] = nil
  end
end

local function handle_on_mod_setting_changed(event)
  if event.setting == "gbdruins-attach-to-current-set" or event.setting == "current-ruin-set" then
    max_tick_attach_retry = nil
    script.on_event(defines.events.on_tick, nil)
    if (not settings.global["gbdruins-attach-to-current-set"].value) or (not ruins_attached_to[settings.global["current-ruin-set"].value]) then
      detach_from_all()
    end
    if settings.global["gbdruins-attach-to-current-set"].value then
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
  if settings.global["gbdruins-attach-to-current-set"].value then
    local should_delay = true
    attach_ruin_set(should_delay)
  end
end

local function handle_on_load()
  make_ruin_set()
  if settings.global["gbdruins-attach-to-current-set"].value then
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