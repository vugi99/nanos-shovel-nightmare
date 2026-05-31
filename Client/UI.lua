
--Package.RequirePackage("egui")

Input.Register("Scoreboard", "Tab")

Client.SetOutlineColor(Character_Outline_Color, 1, Character_Outline_Thickness)


Game_Time_Remaining = 0

local Self_Kills = 0

local killed_by


local Dynamic_Canvas = Canvas(
    true,
    Color.TRANSPARENT,
    0,
    true,
    true
)
Dynamic_Canvas:Subscribe("Update", function(self, width, height)
    local time_seconds = math.floor(Game_Time_Remaining)
    local minutes = math.floor(time_seconds/60)
    local seconds = time_seconds - (minutes * 60)

    local minutes_text = tostring(minutes)
    if minutes < 10 then
        minutes_text = "0" .. minutes_text
    end
    local seconds_text = tostring(seconds)
    if seconds < 10 then
        seconds_text = "0" .. seconds_text
    end
    self:DrawText(minutes_text .. ":" .. seconds_text, Vector2D(Viewport.GetViewportSize().X * 0.5, 20), FontType.OpenSans, 15, Color.WHITE, 0, true, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)

    self:DrawText("Respawn : " .. Input.GetMappedKeys("Suicide")[1], Vector2D(1, Viewport.GetViewportSize().Y * 0.3), FontType.OpenSans, 12, Color.WHITE, 0, false, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)
    self:DrawText("Attack : LeftMouse", Vector2D(1, Viewport.GetViewportSize().Y * 0.32), FontType.OpenSans, 12, Color.WHITE, 0, false, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)
    self:DrawText("Plant Shovel : RightMouse", Vector2D(1, Viewport.GetViewportSize().Y * 0.34), FontType.OpenSans, 12, Color.WHITE, 0, false, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)

    self:DrawText("Kills : " .. tostring(Self_Kills), Vector2D(1, Viewport.GetViewportSize().Y * 0.38), FontType.OpenSans, 15, Color.WHITE, 0, false, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)

    if killed_by then
        self:DrawText("Killed by : " .. tostring(killed_by), Vector2D(Viewport.GetViewportSize().X * 0.5, Viewport.GetViewportSize().Y * 0.15), FontType.OpenSans, 30, Color.WHITE, 0, true, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)
    end
end)

local Tab_Window = EGUI.Window(Viewport.GetViewportSize().X * 0.3, Viewport.GetViewportSize().Y * 0.1, Viewport.GetViewportSize().X * 0.4, Viewport.GetViewportSize().Y * 0.8, "TAB", true, false)
Tab_Window:SetVisible(false)

local Tab_Open = false

local Tab_Labels = {}



Events.SubscribeRemote("ClientRoundStart", function()
    Game_Time_Remaining = Max_Round_Time_ms / 1000
end)

Events.SubscribeRemote("SetTimeRemaining", function(time)
    Game_Time_Remaining = time
end)

Client.Subscribe("Tick", function(ds)
    if Game_Time_Remaining > 0 then
        Game_Time_Remaining = Game_Time_Remaining - ds
    end
end)

Input.Bind("Scoreboard", InputEvent.Pressed, function()
    Tab_Open = true
    Events.CallRemote("RequestScoreboardData")
end)

Input.Bind("Scoreboard", InputEvent.Released, function()
    Tab_Open = false
    Tab_Window:SetVisible(false)
    for k, v in pairs(Tab_Labels) do
        v:Delete()
    end
    Tab_Labels = {}
end)

function GetGoodPositionForTAB(division)
    return math.floor(((Viewport.GetViewportSize().X * 0.4) / division) + 0.5)
end

Events.SubscribeRemote("ReceiveScoreboardData", function(tbl)
    if Tab_Open then
        local Name_Label = EGUI.Label(10, 10, GetGoodPositionForTAB(3), 30, "Name", Tab_Window)
        local Kills_Label = EGUI.Label(10 + GetGoodPositionForTAB(3), 10, GetGoodPositionForTAB(3), 30, "Kills", Tab_Window)
        local Pings_Label = EGUI.Label(10 + GetGoodPositionForTAB(3) * 2, 10, GetGoodPositionForTAB(3), 30, "Ping", Tab_Window)
        table.insert(Tab_Labels, Name_Label)
        table.insert(Tab_Labels, Kills_Label)
        table.insert(Tab_Labels, Pings_Label)
        for i, v in ipairs(tbl) do
            local Name = EGUI.Label(10, 10 + 30 * i, GetGoodPositionForTAB(3), 30, v[1], Tab_Window)
            local Kills = EGUI.Label(10 + GetGoodPositionForTAB(3), 10 + 30 * i, GetGoodPositionForTAB(3), 30, tostring(v[2]), Tab_Window)
            local Ping = EGUI.Label(10 + GetGoodPositionForTAB(3) * 2, 10 + 30 * i, GetGoodPositionForTAB(3), 30, tostring(v[3]), Tab_Window)
            table.insert(Tab_Labels, Name)
            table.insert(Tab_Labels, Kills)
            table.insert(Tab_Labels, Ping)
        end
        Tab_Window:SetVisible(true)
    end
end)

Events.SubscribeRemote("ClientSetPlayerKills", function(kills)
    Self_Kills = kills
end)

function SetKilledByUI(name)
    killed_by = name
    Timer.SetTimeout(function()
        killed_by = nil
    end, Player_Respawn_Time_ms)
end