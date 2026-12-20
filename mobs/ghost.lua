-- mobs/ghost.lua
--
-- Ghost adapted from the standalone "mobs_ghost_redo" mod for jc_special.
-- Uses the shared Monster registration framework.
--
-- Original mesh/texture/sound attribution and licenses are preserved in
-- licenses/ghost-license.txt.
--
-- Optional minetest.conf settings (all default to false):
--   jc_special_ghost_daytime_check  remove ghosts in daytime instead of light damage
--   jc_special_ghost_bones_only     ghosts only spawn on bones
--   jc_special_ghost_difficulty     only swords hurt ghosts

local daytime_check = core.settings:get_bool("jc_special_ghost_daytime_check", false)
local bones_only = core.settings:get_bool("jc_special_ghost_bones_only", false)
local difficulty = core.settings:get_bool("jc_special_ghost_difficulty", false)

local function is_daytime()
  local time = core.get_timeofday()
  return time > 0.19 and time < 0.8
end

local ghost_drops = {
  {name = "default:stick", chance = 1, min = 1, max = 5},
  {name = "default:coal_lump", chance = 1, min = 1, max = 15},
  {name = "default:coalblock", chance = 20, min = 1, max = 5},
  {name = "default:obsidian", chance = 25, min = 1, max = 5},
  {name = "default:gold_lump", chance = 50, min = 1, max = 5},
}

local ghost_spawn = {
  nodes = {
    "bones:bones",
    "default:mossycobble",
    -- "default:stonebrick",
    "default:obsidian",
    "default:obsidianbrick",
    "steles:stone_stele",
    "steles:sandstone_stele",
    "steles:desert_stone_stele",
  },
  neighbors = {"air"},
  max_light = 7,
  min_light = 0,
  interval = 60,
  chance = 75,
  active_object_count = 5,
  day_toggle = false,
}

if bones_only then
  ghost_spawn.nodes = {"bones:bones"}
  ghost_spawn.chance = 7
  ghost_spawn.active_object_count = 1
end

local ghost_sounds = {
  attack = {"jc_ghost_2"},
  hit = {"jc_ghost_hit"},
}

local ghost_random_sounds = {
  enabled = true,
  sounds = {"jc_ghost_1"},
  gain = 0.5,
  interval_min = 10,
  interval_max = 25,
}

----------------------------------------------------------------
-- GHOST
----------------------------------------------------------------
monsterDefinitions.ghost = {
  name = "jc_special:ghost",
  aliases = {"mobs_ghost_redo:ghost", "mobs:ghost"},
  description = "Ghost",

  type = "monster",
  passive = false,
  attack_type = "dogfight",
  damage = 2,
  hp_min = 10,
  hp_max = 20,
  armor = 100,
  reach = 4,
  nametag = false,

  attack_players = true,
  attack_npcs = true,
  attack_animals = true,
  attack_monsters = false,
  can_group_attack = true,

  collisionbox = {-0.3, -0.5, -0.3, 0.3, 1.5, 0.3},
  mesh = "jc_ghost_1.b3d",
  textures = {
    {"jc_ghost.png"},
    {"jc_ghost2.png"},
    {"jc_ghost.png^[opacity:140"},
    {"jc_ghost2.png^[opacity:140"},
  },
  texture = "jc_ghost.png",
  egg_texture = "jc_ghost_egg.png",

  makes_footstep_sound = false,
  walk_velocity = 1,
  run_velocity = 4,
  view_range = 15,
  lava_damage = 0,

  animation = {
    stand_start = 0, stand_end = 80, stand_speed = 15,
    walk_start = 102, walk_end = 122, walk_speed = 12,
    run_start = 102, run_end = 122, run_speed = 10,
    fly_start = 102, fly_end = 122, fly_speed = 12,
    punch_start = 102, punch_end = 122, punch_speed = 25,
    die_start = 81, die_end = 101, die_speed = 28, die_loop = false,
  },

  sounds = ghost_sounds,
  random_sounds = ghost_random_sounds,
  drops = ghost_drops,
  spawn = ghost_spawn,

  mob_properties = {
    fly = true,
    glow = 5,
    use_texture_alpha = true,
    walk_chance = 25,
    group_attack = true,
    water_damage = 0,
    fire_damage = 0,
    light_damage = 2,
    suffocation = false,
    blood_amount = 0,
  },

  on_spawn = function(self, def)
    if difficulty then
      self.immune_to = {
        {"default:sword_steel", 6},
        {"default:sword_bronze", 6},
        {"default:sword_mese", 7},
        {"mobs_others:sword_obsidian", 7},
        {"default:sword_diamond", 8},
        {"moreores:sword_silver", 12},
        {"moreores:sword_mithril", 9},
        {"pigiron:sword_iron", 6},
        {"all"},
      }
    end

    self.mesh = "jc_ghost_" .. math.random(2) .. ".b3d"
    self.light_damage = daytime_check and 0 or 2

    self.object:set_properties({
      immune_to = self.immune_to,
      mesh = self.mesh,
      physical = false,
      collide_with_objects = false,
    })
  end,

  --[[
  do_custom = function(self, dtime, def)
    -- 5 second counter
    self.jc_ghost_daytime_timer = (self.jc_ghost_daytime_timer or 0) + dtime

    if self.jc_ghost_daytime_timer < 5 then
      return
    end

    self.jc_ghost_daytime_timer = 0

    -- when enabled, remove ghosts during the day
    if daytime_check and is_daytime() then
      self.object:remove()
      return false
    end
  end,
  ]]

  do_custom = function(self, dtime, def)
    -- every 5 seconds: daytime check + make sure noclip is on
    -- (it is lost when a ghost unloads and reloads)
    self.jc_ghost_daytime_timer = (self.jc_ghost_daytime_timer or 0) + dtime

    if self.jc_ghost_daytime_timer >= 5 then
      self.jc_ghost_daytime_timer = 0

      if daytime_check and is_daytime() then
        self.object:remove()
        return false
      end

      if self.object:get_properties().physical then
        self.object:set_properties({
          physical = false,
          collide_with_objects = false,
        })
      end
    end

    -- sense players through walls (twice a second)
    self.jc_ghost_sense_timer = (self.jc_ghost_sense_timer or 0) - dtime

    if not self.attack and self.jc_ghost_sense_timer <= 0 then
      self.jc_ghost_sense_timer = 0.5

      local player = Monster:find_visible_player(self, def.view_range or 15, true)

      if player and player:get_hp() > 0 then
        self.attack = player
        self.state = "attack"
        self.timer = 0
      end
    end

    -- fly straight at the target, through walls, until it is in reach
    local target = self.attack

    if target and target.get_pos then
      local pos = self.object:get_pos()
      local tpos = target:get_pos()

      if pos and tpos then
        local dx, dy, dz = tpos.x - pos.x, tpos.y - pos.y, tpos.z - pos.z
        local dist = math.sqrt(dx * dx + dy * dy + dz * dz)

        if dist > (def.reach or 4) then
          local speed = def.run_velocity or 4

          self.object:set_velocity({
            x = dx / dist * speed,
            y = dy / dist * speed,
            z = dz / dist * speed,
          })

          self:set_animation("run")

          return false
        end
      end
    end
  end,

  on_die = function(self, pos, def)
    Monster:play_random_sound(self, {"jc_ghost_death"}, 1.0)
  end,
}
