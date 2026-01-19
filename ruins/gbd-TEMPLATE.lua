

return
{
    name = "gbd-TEMPLATE",

  entities =
  {
    {"gun-turret", {x = 3, y = 0}, {force = "enemy", items = {["firearm-magazine"] = 1}, }},
    {"gun-turret", {x = 5, y = 0}, {force = "enemy", items = {["firearm-magazine"] = 1}, destructible=false}},
    {"radar", {x = -3.5, y = -0.5}, {}},
    {"artillery-turret", {x = -0.5, y = -0.5}, {dmg = {dmg = 1978}, }},
    {"fast-underground-belt", {x = -2.5, y = 1.5}, {}},
    {"fast-underground-belt", {x = -0.5, y = 1.5}, {dir = "south", }},
    {"stone-wall", {x = -4.5, y = 2.5}, {}},
    {"stone-wall", {x = -2.5, y = 2.5}, {}},
    {"stone-wall", {x = -3.5, y = 2.5}, {destructible = false}},
    {"stone-wall", {x = -0.5, y = 2.5}, {}},
    {"stone-wall", {x = -1.5, y = 2.5}, {}},
    {"stone-wall", {x = 0.5, y = 2.5}, {}},
  },
}
