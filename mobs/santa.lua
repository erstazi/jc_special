-- mobs/santa.lua
local S = core.get_translator(core.get_current_modname())
local monster_sounds_storage = core.get_mod_storage()
--
-- Santa Claus for JustCraft.
-- Passive NPC; does not spawn naturally.

local name_for_santa_claus = S("Santa Claus")

monsterDefinitions.santa = {
  name = "jc_special:santa",
  aliases = {"santa:santa", "mobs:santa"},
  description = "Santa Claus",

  type = "npc",
  passive = true,
  attack_type = "dogfight",
  attack_players = false,
  attack_npcs = false,
  attack_animals = false,
  attack_monsters = false,
  can_group_attack = false,

  hp_min = 300,
  hp_max = 300,
  armor = 100,

  visual_size = {x = 1, y = 1},
  collisionbox = {-0.3, -1.0, -0.3, 0.3, 0.8, 0.3},

  mesh = "santa.x",
  texture = "santa.png",
  egg_texture = "santa_spawnegg.png",
  is_egg = false,

  makes_footstep_sound = true,
  walk_velocity = 1.5,
  run_velocity = 1.5,
  jump_height = 5,
  view_range = 0,
  lava_damage = 8,

  animation = {
    speed_normal = 30,
    speed_run = 30,
    stand_start = 0,
    stand_end = 79,
    walk_start = 168,
    walk_end = 187,
    run_start = 168,
    run_end = 187,
    punch_start = 189,
    punch_end = 198,
    sit_start = 81,
    sit_end = 160,
  },

  patrol = {
    enabled = true,
    first_distance = 3,
    stand_time = 4,
    reached_distance = 0.9,
    look_at_players = true,
    detection_radius = 15,
  },

  sounds = {
    hit = {
      "jc_special_santa_hurt",
    },
    hit_gain = 1.0,
  },
  random_sounds = {
    enabled = true,
    sounds = {"jc_special_santa_hohoho"},
    gain = 0.4,
    interval_min = 10,
    interval_max = 20,
  },

  on_spawn = function(self, def)
    self.jc_santa_home = self.object:get_pos()
    self.jc_santa_drop_timer = math.random(30, 60)
    self.jc_santa_hit_players = {}
  end,

  do_punch = function(self, hitter, def)
    if hitter and hitter:is_player() then
      local player_name = hitter:get_player_name()

      self.jc_santa_hit_players = self.jc_santa_hit_players or {}

      if not self.jc_santa_hit_players[player_name] then
        self.jc_santa_hit_players[player_name] = true

        core.chat_send_all("<" .. core.colorize("#FF0000", S("Santa Claus")) .. ">" .. " " .. S("Hmm... @1 is definitely on my naughty list!", core.colorize("#FFFF00", player_name) ) )
      end
    end
  end,

  do_custom = function(self, dtime, def)
    local pos = self.object:get_pos()
    local home = self.jc_santa_home

    if pos and home then
      local dx = pos.x - home.x
      local dz = pos.z - home.z
      local distance = math.sqrt(dx * dx + dz * dz)

      if distance > 8 then
        local direction = vector.direction(pos, home)
        self.object:set_velocity({
          x = direction.x * 2,
          y = self.object:get_velocity().y,
          z = direction.z * 2,
        })
      end
    end

    self.jc_santa_drop_timer = (self.jc_santa_drop_timer or math.random(30, 60)) - dtime

    if self.jc_santa_drop_timer <= 0 then
      local pos = self.object:get_pos()

      if pos then
        local players = core.get_objects_inside_radius(pos, 15)
        local eligible_player = false

        for _, object in ipairs(players) do
          if object:is_player() then
            local player_name = object:get_player_name()

            if not self.jc_santa_hit_players[player_name] then
              eligible_player = true
              break
            end
          end
        end

        local item

        if eligible_player then
          item = "default:gold_ingot"
        else
          item = "default:coal_lump"
        end

        local drop_pos = {
          x = pos.x,
          y = pos.y - 0.5,
          z = pos.z,
        }

        local dropped_item = core.add_item(drop_pos, item)

        if dropped_item then
          dropped_item:set_velocity({x = math.random(-2, 2), y = 2, z = math.random(-2, 2), })
        end
      end

      self.jc_santa_drop_timer = math.random(30, 60)
    end
  end,

  mob_properties = {
    walk_chance = 10,
    group_attack = false,
  },
}
