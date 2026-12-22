
-- afk.lua
local S = core.get_translator(core.get_current_modname())
local storage = core.get_mod_storage()

local COOLDOWN = 60
local afk_players = core.deserialize(storage:get_string("afk_players"))
if type(afk_players) ~= "table" then afk_players = {} end
local mention_cooldowns = {}

local function save_players()
  storage:set_string("afk_players", core.serialize(afk_players))
end

local function is_afk(name)
  return afk_players[name] ~= nil
end

local function get_afk_message(name)
  return afk_players[name] or ""
end

local function contains_player_name(message, player_name)
  local lower_message = message:lower()
  local lower_name = player_name:lower()
  local start_pos = 1

  while true do
    local first, last = lower_message:find(lower_name, start_pos, true)

    if not first then
      return false
    end

    local before = first > 1 and lower_message:sub(first - 1, first - 1) or ""
    local after = lower_message:sub(last + 1, last + 1)

    if not before:match("[%w_]") and not after:match("[%w_]") then
      return true
    end

    start_pos = last + 1
  end
end

core.register_chatcommand("afk", {
  params = "on [message] | off",
  description = S("Enable or disable AFK status."),
  func = function(name, param)
    param = (param or ""):trim()

    local command, message = param:match("^(%S+)%s*(.*)$")

    if command == "on" then
      message = (message or ""):trim()
      afk_players[name] = message
      save_players()
      mention_cooldowns[name] = nil

      return true, S("Your AFK status is now enabled.")

    elseif command == "off" and (message or ""):trim() == "" then
      afk_players[name] = nil
      mention_cooldowns[name] = nil
      save_players()

      return true, S("Your AFK status is now disabled.")
    end

    return false, S("Usage: /afk on [message] | /afk off")
  end,
})

-- Notify newly joined players about everyone currently AFK.
core.register_on_joinplayer(function(player)
  local joining_name = player:get_player_name()

  core.after(1, function()
    if not core.get_player_by_name(joining_name) then
      return
    end

    for afk_name, message in pairs(afk_players) do
      if afk_name ~= joining_name then
        local greeting = S("Hello, @1! @2 is away from the keyboard right now. This is an automated message.", joining_name, afk_name )

        if message ~= "" then
          greeting = greeting .. " " .. message
        end

        core.chat_send_player(joining_name, greeting)
      end
    end
  end)
end)

-- Automatically reply when someone mentions an AFK player.
core.register_on_chat_message(function(name, message)
  core.log("action", "[AFK DEBUG] Chat callback reached: " .. name .. " | " .. message)
  local now = core.get_gametime()

  for afk_name, afk_message in pairs(afk_players) do
    core.log("action", "[AFK DEBUG] Checking player: " .. afk_name .. " | Message: " .. tostring(afk_message))
    if afk_name ~= name and contains_player_name(message, afk_name) then
      core.log("action", "[AFK DEBUG] Username mention detected: " .. afk_name)
      local last_reply = mention_cooldowns[afk_name]

      if last_reply == nil or now - last_reply >= COOLDOWN then
        mention_cooldowns[afk_name] = now

        local reply = S("I am away from the keyboard right now. This is an automated message.")

        if afk_message ~= "" then
          reply = reply .. " " .. afk_message
        end

        core.chat_send_all(core.colorize("#FFFF00", afk_name .. ": ") .. reply)
      end
    end
  end
end)
