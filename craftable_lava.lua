-- craftable_lava.lua

local S = core.get_translator(core.get_current_modname())

--[[
core.register_node("jc_special:hot_stone", {
  description = "Hot Stone",
  tiles = {"default_stone.png^jc_special_hot_stone.png"},
  groups = {cracky = 2},
  sounds = default.node_sound_stone_defaults(),
  light_source = 4,
})
]]

core.register_node("jc_special:hot_stone", {
  description = S("Hot Stone"),
  tiles = {
    {
      name = "jc_special_hot_stone_animation.png",
      animation = {
        type = "vertical_frames",
        aspect_w = 16,
        aspect_h = 16,
        length = 1.5
      },
    },
  },
  groups = {cracky = 2},
  sounds = default.node_sound_stone_defaults(),
  light_source = 4,
})

core.register_craft({
  type = "cooking",
  output = "jc_special:hot_stone",
  recipe = "default:stone",
  cooktime = 7,
})

core.register_craft({
  output = "bucket:bucket_lava",
  recipe = {
    {"jc_special:hot_stone", "jc_special:hot_stone", "jc_special:hot_stone"},
    {"jc_special:hot_stone", "bucket:bucket_empty", "jc_special:hot_stone"},
    {"jc_special:hot_stone", "jc_special:hot_stone", "jc_special:hot_stone"}
  },
})

core.register_craft({
  output = "default:lava_source",
  recipe = {
    {"jc_special:hot_stone", "jc_special:hot_stone", "jc_special:hot_stone"},
    {"jc_special:hot_stone", "jc_special:hot_stone", "jc_special:hot_stone"},
    {"jc_special:hot_stone", "jc_special:hot_stone", "jc_special:hot_stone"}
  },
})

-- Register Hot Stone with Moreblocks / Stairsplus
if core.get_modpath("moreblocks") and stairsplus then
  stairsplus:register_all("jc_special", "hot_stone", "jc_special:hot_stone", {
    description = S("Hot Stone"),
    tiles = {
      {
        name = "jc_special_hot_stone_animation.png",
        animation = {
          type = "vertical_frames",
          aspect_w = 16,
          aspect_h = 16,
          length = 1.5
        },
      },
    },
    groups = {cracky = 2},
    sounds = default.node_sound_stone_defaults(),
    light_source = 4,
  })
end