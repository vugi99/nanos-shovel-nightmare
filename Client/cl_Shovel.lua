
local Anchor_Location
local Anchor_Rotation
local Anchor_Distance
local Anchor_To_Player_Vector
local Anchor_To_Player_Distance

local Shovel_Prop

local Shovels_Spawned = {}

function GetLocalCharacter()
    if Client.GetLocalPlayer() then
        return Client.GetLocalPlayer():GetControlledCharacter()
    end
end


Input.Subscribe("MouseDown", function(key_name, mouse_x, mouse_y)
    local char = Client.GetLocalPlayer():GetControlledCharacter()
    if (char and char:IsValid() and char:GetHealth() > 0) then
        if not char:GetValue("ShovelCooldown") then
            if key_name == "LeftMouseButton" then
                if not Anchor_Location then
                    Events.CallRemote("ShovelAttack", char)
                end
            elseif key_name == "RightMouseButton" then
                local cam_loc = Client.GetLocalPlayer():GetCameraLocation()
                local cam_rot = Client.GetLocalPlayer():GetCameraRotation()
                local cam_rot_to_ground = cam_rot + Added_Rotator_For_Anchor
                local forward_cam = cam_rot_to_ground:GetForwardVector()

                local trace_mode = TraceMode.ReturnEntity
                if DEBUG_MODE then
                    trace_mode = trace_mode | TraceMode.DrawDebug
                end

                local trace_distance
                if char:GetViewMode() == ViewMode.FPS then
                    trace_distance = Anchor_Max_Distance_From_Cam_1st_Person
                else
                    trace_distance = Anchor_Max_Distance_From_Cam_3rd_Person
                end

                local trace = Trace.LineSingle(cam_loc, cam_loc + forward_cam * trace_distance, CollisionChannel.WorldStatic | CollisionChannel.WorldDynamic | CollisionChannel.PhysicsBody | CollisionChannel.Vehicle | CollisionChannel.Pawn, trace_mode, {char, Shovel_Prop})
                if trace.Success then
                    if trace.Entity then
                        if trace.Entity:IsA(Character) then
                            --Events.CallRemote("ShovelAttack", char)
                            return true
                        else
                            for i, v in ipairs(Shovels_Spawned) do
                                if v == trace.Entity then
                                    --Events.CallRemote("ShovelAttack", char)
                                    return true
                                end
                            end
                        end
                    end

                    Anchor_Location = trace.Location
                    Anchor_Rotation = cam_rot
                    Anchor_Distance = trace.Location:Distance(char:GetLocation())

                    local a_rotator = Rotator(Anchor_Rotation.Pitch, Anchor_Rotation.Yaw, 0)
                    local new_r_forward = a_rotator:GetForwardVector()
                    local target_loc = Anchor_Location + Vector(new_r_forward.X * -1 * Anchor_Distance, new_r_forward.Y * -1 * Anchor_Distance, new_r_forward.Z * -1 * Anchor_Distance)

                    local look_at_char_from_a = FindLookAtLocation(target_loc, char:GetLocation())
                    Anchor_To_Player_Vector = look_at_char_from_a:GetForwardVector()
                    Anchor_To_Player_Distance = target_loc:Distance(char:GetLocation())

                    Shovel_Prop:Detach()
                    Shovel_Prop:SetLocation(Anchor_Location + Shovel_Prop_Anchor_Location_Offset)

                    local dig_sound = Sound(Anchor_Location, RandomSound(Shovel_Dig_Sound), false, true, SoundType.SFX, Shovel_Dig_Sound.volume, 1, Shovel_Dig_Sound.radius, Shovel_Dig_Sound.falloff_distance, AttenuationFunction.NaturalSound)
                end
            end
        end
    end
end)

function AttachShovel(char, prop, lifespan)
    if char then
        if (prop and prop:IsValid()) then
            prop:AttachTo(char, AttachmentRule.SnapToTarget, "hand_r", lifespan, false)
            prop:SetRelativeLocation(Vector(-83, 17, 49))
            prop:SetRelativeRotation(Rotator(180, 80, 282))
        end
    end
end

function LeaveAnchorMode(death)
    if Anchor_Location then
        local remove_sound = Sound(Anchor_Location, RandomSound(Shovel_Remove_Sound), false, true, SoundType.SFX, Shovel_Remove_Sound.volume, 1, Shovel_Remove_Sound.radius, Shovel_Remove_Sound.falloff_distance, AttenuationFunction.NaturalSound)
    end
    Anchor_Location = nil
    Anchor_Rotation = nil
    Anchor_Distance = nil
    Anchor_To_Player_Vector = nil
    Anchor_To_Player_Distance = nil
    if not death then
        if Shovel_Prop then
            AttachShovel(Client.GetLocalPlayer():GetControlledCharacter(), Shovel_Prop, -1)
        end
    end
end

Input.Subscribe("MouseUp", function(key_name, mouse_x, mouse_y)
    if key_name == "RightMouseButton" then
        if Anchor_Location then
            LeaveAnchorMode()
        end
    end
end)

function StopShovel()
    LeaveAnchorMode(true)
    if (Shovel_Prop and Shovel_Prop:IsValid()) then
        Shovel_Prop:Destroy()
    end
    Shovel_Prop = nil
end

Character.Subscribe("Death", function(char, last_damage_taken, last_bone_damaged, damage_type_reason, hit_from_direction, instigator, causer)
    if char == GetLocalCharacter() then
        StopShovel()

        if (instigator and instigator ~= Client.GetLocalPlayer()) then
            SetKilledByUI(instigator:GetAccountName())
        end
    end
end)

Character.Subscribe("Destroy", function(char)
    if char == GetLocalCharacter() then
        StopShovel()
    end
end)

function SpawnShovel()
    local sp = Prop(
        Vector(0, 0, 0),
        Rotator(),
        "nanos-world::SM_Shovel",
        CollisionType.NoCollision,
        false,
        GrabMode.Disabled,
        CCDMode.Disabled
    )
    table.insert(Shovels_Spawned, sp)
    sp:Subscribe("Destroy", function(self)
        for i, v in ipairs(Shovels_Spawned) do
            if v == self then
                table.remove(Shovels_Spawned, i)
                break
            end
        end
    end)
    return sp
end

Player.Subscribe("Possess", function(ply, char)
    if ply == Client.GetLocalPlayer() then
        Shovel_Prop = SpawnShovel()
        AttachShovel(char, Shovel_Prop, -1)
    else
        local sp = SpawnShovel()
        AttachShovel(char, sp, 0)
        if Character_Outline_Enabled then
            char:SetOutlineEnabled(true, 1)
        end
    end
end)

Package.Subscribe("Load", function()
    if Client.GetLocalPlayer() then
        if Client.GetLocalPlayer():GetControlledCharacter() then
            Shovel_Prop = SpawnShovel()
            AttachShovel(Client.GetLocalPlayer():GetControlledCharacter(), Shovel_Prop, -1)
        end
    end

    for k, v in pairs(Character.GetPairs()) do
        if v:GetPlayer() ~= Client.GetLocalPlayer() then
            local sp = SpawnShovel()
            AttachShovel(v, sp, 0)
            if Character_Outline_Enabled then
                v:SetOutlineEnabled(true, 1)
            end
        end
    end
end)

function ShovelPhysicsProcess(char, ds, force)
    local cam_rot = Client.GetLocalPlayer():GetCameraRotation()
    local RRot = Rotator(RelRot1(cam_rot.Pitch, Anchor_Rotation.Pitch), RelRot1(cam_rot.Yaw, Anchor_Rotation.Yaw), 0)

    local loc = char:GetLocation()

    local a_rotator = Rotator(Anchor_Rotation.Pitch, Anchor_Rotation.Yaw, 0)
    local new_r = a_rotator - RRot
    local new_r_forward = new_r:GetForwardVector()
    local target_loc = Anchor_Location + Vector(new_r_forward.X * -1 * Anchor_Distance, new_r_forward.Y * -1 * Anchor_Distance, new_r_forward.Z * -1 * Anchor_Distance)
    local real_target_loc = target_loc + Anchor_To_Player_Vector * Anchor_To_Player_Distance

    local to_target_rot = FindLookAtLocation(loc, real_target_loc)
    local to_target_forward = to_target_rot:GetForwardVector()

    local to_target_distance = loc:Distance(real_target_loc)

    char:AddImpulse(to_target_forward * ds * force * to_target_distance^Shovel_Distance_Power, false)

    Shovel_Prop:SetRotation(Rotator(0, cam_rot.Yaw, cam_rot.Pitch) + Shovel_Prop_Rotation_Offset_From_Cam_Rot)

    if DEBUG_MODE then
        Client.DrawDebugPoint(Anchor_Location, Color.GREEN, ds * 4, 30)
        Client.DrawDebugPoint(real_target_loc, Color.YELLOW, ds * 4, 30)
        Client.DrawDebugLine(loc, loc + to_target_forward * 200, Color.GREEN, ds * 4, 1)
    end
end

Client.Subscribe("Tick", function(ds)
    local char = GetLocalCharacter()
    if char then
        if Anchor_Location then
            ShovelPhysicsProcess(char, ds, Shovel_Anchor_Force)
        end
    end
end)

Events.Subscribe("ShovelDamagePlayerSound", function(loc)
    local damage_sound = Sound(loc, RandomSound(Shovel_Kill_Sound), false, true, SoundType.SFX, Shovel_Kill_Sound.volume, 1, Shovel_Kill_Sound.radius, Shovel_Kill_Sound.falloff_distance, AttenuationFunction.NaturalSound)
end)