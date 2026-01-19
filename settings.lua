table.insert(data.raw["string-setting"]["current-ruin-set"].allowed_values, "silly") -- allow this mod's own set to be selected
data.raw["string-setting"]["current-ruin-set"].default_value = "silly" -- and select it by default

data:extend({
  {
    type = "bool-setting",
    name = "SillyRuins-attach-to-current-set",
    setting_type = "runtime-global",
    default_value = false,
    order = "a",
  }
})