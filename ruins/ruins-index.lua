local serpentOptions = {compact=false, maxlevel=2, maxlength=70}


local _large = {
  require("ruins/large/large_solar"),
}



log("GBD ruins index _large is")
log(serpent.block(_large, serpentOptions))


local _medium = {
  require("ruins/medium/cooling_circle"),
  require("ruins/medium/depolluter"),
  require("ruins/medium/display"),
  require("ruins/medium/energy_lab"),
  require("ruins/medium/heat_exchange"),
  require("ruins/medium/multi_incineraor"),
  require("ruins/medium/nuke_lab"),
}

log("GBD ruins index _medium is")
log(serpent.block(_medium, serpentOptions))


local _small = {
  require("ruins/small/circle_pipe"),
  require("ruins/small/space_trash"),
  require("ruins/small/weird_inserters"),
}

log("GBD ruins index _small is")
log(serpent.block(_small, serpentOptions))


return {
  ruinpack_name="gbdruins",  
  small=_small,
  medium=_medium,
  large=_large,
}

