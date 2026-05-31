Package.Require("Sh_Funcs.lua")
Package.Require("Config.lua")

Package.Require("sv_Shovel.lua")

local _MAP_SPAWNS = Server.GetMapSpawnPoints()

if table_count(_MAP_SPAWNS) == 0 then
    error("[Shovel Nightmare] : Can't find map spawns (Map.toml)")
end

local _MAP_SPAWNS_FOR_ROUNDS = {}
for i, v in ipairs(_MAP_SPAWNS) do
    table.insert(_MAP_SPAWNS_FOR_ROUNDS, {Vector(v.location.X, v.location.Y, v.location.Z), Rotator(v.rotation.Pitch, v.rotation.Yaw, v.rotation.Roll)})
end

INIT_ROUNDS({
    ROUND_TYPE = "BASIC",
    ROUND_START_CONDITION = {"PLAYERS_NB", 1},
    ROUND_END_CONDITION = {"REMAINING_PLAYERS", 0},
    SPAWN_POSSESS = {"CHARACTER"},
    SPAWNING = {"SPAWNS", _MAP_SPAWNS_FOR_ROUNDS, "ROUNDSTART_SPAWN"},
    WAITING_ACTION = {"FREECAM"},
    PLAYER_OUT_CONDITION = {"DEATH", Player_Respawn_Time_ms},
    PLAYER_OUT_ACTION = {"RESPAWN"},
    ROUNDS_INTERVAL_ms = 10000,
    CAN_JOIN_DURING_ROUND = true,
    ROUNDS_DEBUG = true,
})





Max_Game_Time_Timeout = nil

Game_Time_Remaining = 0

Events.Subscribe("RoundPlayerSpawned", function(ply)
    local char = ply:GetControlledCharacter()
    if char then
        char:SetFallDamageTaken(0)
        char:SetCanPunch(false)
        char:SetCanAim(false)
        char:SetHighFallingTime(-1)

        local character_color = ply:GetValue("CharacterColor")
        if not character_color then
            character_color = Color.Random()
            ply:SetValue("CharacterColor", character_color, false)
        end

        char:SetMaterialColorParameter("Tint", character_color)

        char:SetCanPickupPickables(false)

        char:SetCapsuleSize(Character_Capsule_Size, 96)
        char:SetCameraMode(CameraMode.FPSOnly)

        CreateShovelAttackTrigger(char)
    end
end)

Events.Subscribe("RoundStart", function()
    for k, v in pairs(Player.GetPairs()) do
        SetPlayerKills(v, 0)
    end
    Max_Game_Time_Timeout = Timer.SetTimeout(function()
        Max_Game_Time_Timeout = nil
        RoundEnd()
    end, Max_Round_Time_ms)
    Game_Time_Remaining = Max_Round_Time_ms / 1000
    Events.BroadcastRemote("ClientRoundStart")
end)

Events.Subscribe("RoundEnding", function()
    if Max_Game_Time_Timeout then
        Timer.ClearTimeout(Max_Game_Time_Timeout)
    end
    Max_Game_Time_Timeout = nil

    local win_player
    for k, v in pairs(Player.GetPairs()) do
        local kills = v:GetValue("Kills")
        if kills then
            if (not win_player or win_player:GetValue("Kills") < kills) then
                win_player = v
            end
        end
    end

    if win_player then
        Chat.BroadcastMessage(win_player:GetAccountName() .. " Won the round !")
    end
end)

Server.Subscribe("Tick", function(ds)
    if Max_Game_Time_Timeout then
        if Game_Time_Remaining > 0 then
            Game_Time_Remaining = Game_Time_Remaining - ds
        end
    end
end)

Events.Subscribe("RoundPlayerJoined", function(ply)
    Events.CallRemote("SetTimeRemaining", ply, Game_Time_Remaining)
    SetPlayerKills(ply, 0)
    Chat.BroadcastMessage(ply:GetAccountName() .. " Joined")
end)

Player.Subscribe("Destroy", function(ply)
    Chat.BroadcastMessage(ply:GetAccountName() .. " Left")
end)

Events.Subscribe("RoundPlayerOutDeath", function(char, last_damage_taken, last_bone_damaged, damage_type_reason, hit_from_direction, instigator, causer)
    local ply = char:GetPlayer()
    if ply and ply:IsValid() then
        if instigator and instigator:IsValid() then
            if damage_type_reason == DamageType.Punch then
                local instig_char = instigator:GetControlledCharacter()
                if instig_char then
                    if instig_char ~= char then
                        SetPlayerKills(instigator, instigator:GetValue("Kills") + 1)

                        if Show_Kills then
                            Chat.BroadcastMessage(instigator:GetAccountName() .. " killed " .. ply:GetAccountName())
                        end
                    end
                end
            end
        end
    end
end)

function SortTableByKills(sent_tbl)
    table.sort(sent_tbl, function(a, b)
        return a[2] > b[2]
    end)
    return sent_tbl
end

Events.SubscribeRemote("RequestScoreboardData", function(ply)
    local sent_tbl = {}
    for k, v in pairs(Player.GetPairs()) do
        if v:GetValue("Kills") then
            table.insert(sent_tbl, {v:GetAccountName(), v:GetValue("Kills"), v:GetPing()})
        end
    end
    sent_tbl = SortTableByKills(sent_tbl)
    Events.CallRemote("ReceiveScoreboardData", ply, sent_tbl)
end)

Events.SubscribeRemote("SuicideServer", function(ply)
    if ply:IsValid() then
        local char = ply:GetControlledCharacter()
        if char then
            if char:GetHealth() > 0 then
                local kills = ply:GetValue("Kills")
                if kills then
                    if kills > 0 then
                        SetPlayerKills(ply, kills - 1)
                    end
                    char:SetHealth(0)
                end
            end
        end
    end
end)

Character.Subscribe("AttemptEnterVehicle", function(char, vehicle, seat_index)
    return false
end)

function SetPlayerKills(ply, kills)
    ply:SetValue("Kills", kills, false)
    Events.CallRemote("ClientSetPlayerKills", ply, kills)
end





print("Shovel Nightmare " .. Package.GetVersion() .. " Loaded")