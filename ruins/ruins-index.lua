local large = {
  require("ruins/large/large_solar"),
}

local medium = {
  require("ruins/medium/cooling_circle"),
  require("ruins/medium/depolluter"),
  require("ruins/medium/display"),
  require("ruins/medium/energy_lab"),
  require("ruins/medium/heat_exchange"),
  require("ruins/medium/multi_incineraor"),
  require("ruins/medium/nuke_lab"),
}

local small = {
  require("ruins/small/circle_pipe"),
  require("ruins/small/space_trash"),
  require("ruins/small/weird_inserters"),
}

return {
  ruinpack_name="gbdruins",  
  small=_small,
  medium=_medium,
  large=_large,
}

