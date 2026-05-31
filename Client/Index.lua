Package.Require("Sh_Funcs.lua")
Package.Require("Config.lua")

Package.Require("Sky.lua")
Package.Require("cl_Shovel.lua")
Package.Require("UI.lua")
Package.Require("cl_Names.lua")

Input.Register("Suicide", "B")

Input.Bind("Suicide", InputEvent.Pressed, function()
    local char = Client.GetLocalPlayer():GetControlledCharacter()
    if char then
        if char:GetHealth() > 0 then
            Events.CallRemote("SuicideServer")
        end
    end
end)