local _large = {
  require("./large/large_solar"),
}

local _medium = {
  require("./medium/cooling_circle"),
  require("./medium/depolluter"),
  require("./medium/display"),
  require("./medium/energy_lab"),
  require("./medium/heat_exchange"),
  require("./medium/multi_incineraor"),
  require("./medium/nuke_lab"),
}

local _small = {
  require("./small/circle_pipe"),
  require("./small/space_trash"),
  require("./small/weird_inserters"),
}

return {
  small=_small,
  medium=_medium,
  large=_large,
}