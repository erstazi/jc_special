-- init.lua
local S = core.get_translator(core.get_current_modname())
local modpath = core.get_modpath(core.get_current_modname())
local http = core.request_http_api and core.request_http_api()

if http then
    core.log("action", "[jc_special] HTTP API access ENABLED")
else
    core.log("error", "[jc_special] HTTP API access DISABLED")
end

jc_special = {}

function jc_special.get_ranked_name(name)
  local rank = ranks.get_rank(name) or "basic"
  local def = ranks.get_def(rank)

  if def and def.prefix then
    local colour = def.colour or "#ffffff"

    return name .. " " .. core.colorize(colour, "(" .. def.prefix .. ")")
  end

  return name
end

dofile(modpath .. "/minimap.lua")
dofile(modpath .. "/prison.lua")
dofile(modpath .. "/daybutton.lua")
dofile(modpath .. "/welcomeplayers.lua")
dofile(modpath .. "/afk.lua")
-- dofile(modpath .. "/player_lookup.lua")
dofile(modpath .. "/infotext.lua")
dofile(modpath .. "/sneakjump.lua")
dofile(modpath .. "/findnode.lua")
dofile(modpath .. "/cans.lua")
dofile(modpath .. "/paste2chat.lua")
dofile(modpath .. "/dice.lua")
dofile(modpath .. "/snowball.lua")
dofile(modpath .. "/farming_overrides.lua")
dofile(modpath .. "/homedecor_overrides.lua")
dofile(modpath .. "/mailbox.lua")
dofile(modpath .. "/unified_inventory_overrides.lua")
dofile(modpath .. "/animalworld_cleanup.lua")
dofile(modpath .. "/mobs_animal_cleanup.lua")
dofile(modpath .. "/misc_overrides.lua")
dofile(modpath .. "/moreblocks.lua")
dofile(modpath .. "/mobs_monsters.lua")
dofile(modpath .. "/direct_mob_spawner.lua")
dofile(modpath .. "/dumpnodes.lua")
dofile(modpath .. "/sounds.lua")
dofile(modpath .. "/bones_override.lua")
dofile(modpath .. "/stadium_seats.lua")
dofile(modpath .. "/geode_armor.lua")
dofile(modpath .. "/craftable_lava.lua")
dofile(modpath .. "/website.lua")
