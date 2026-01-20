-- allow this mod's own set to be selected
table.insert(data.raw["string-setting"]["current-ruin-set"].allowed_values, "gbd") 

-- and select it by default
data.raw["string-setting"]["current-ruin-set"].default_value = "gbd" 


data:extend({
  {
    type = "bool-setting",
    name = "gbdruins-attach-to-current-set",
    setting_type = "runtime-global",
    default_value = false,
    order = "a",
  }
})