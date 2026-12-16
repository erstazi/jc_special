-- mobs/santa.lua
local S = core.get_translator(core.get_current_modname())
local monster_sounds_storage = core.get_mod_storage()
--
-- Santa Claus for JustCraft.
-- Passive NPC; does not spawn naturally.

monsterDefinitions.santa = {
  name = "jc_special:santa",
  aliases = {"santa:santa", "mobs:santa"},
  description = S("Santa Claus"),

  type = "npc",
  passive = true,
  attack_type = "dogfight",
  attack_players = false,
  attack_npcs = false,
  attack_animals = false,
  attack_monsters = false,
  can_group_attack = false,

  hp_min = 30,
  hp_max = 30,
  armor = 100,

  visual_size = {x = 1, y = 1},
  collisionbox = {-0.3, -1.0, -0.3, 0.3, 0.8, 0.3},

  mesh = "santa.x",
  texture = "santa.png",
  egg_texture = "santa.png",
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

  sounds = {
    hit = {
      "jc_special_santa_hurt",
    },
    hit_gain = 1.0,
  },

  on_spawn = function(self)
    self.jc_santa_sound_timer = math.random(45, 90)
  end,

  on_step = function(self, dtime)
    self.jc_santa_sound_timer =
      (self.jc_santa_sound_timer or math.random(45, 90)) - dtime

    if self.jc_santa_sound_timer <= 0 then
      Monster:play_random_sound(
        self,
        {"jc_special_santa_hohoho"},
        0.8,
        40
      )

      self.jc_santa_sound_timer = math.random(45, 90)
    end
  end,

  mob_properties = {
    walk_chance = 50,
    group_attack = false,
  },
}
