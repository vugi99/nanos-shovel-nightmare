

local In_Attack_Trigger = {}

function DoShovelDamage(char, o_char)
    if (char and char:IsValid() and char:GetHealth() > 0) then
        local damaged = char:GetValue("Damaged")
        if damaged then
            if not damaged[o_char:GetID()] then
                damaged[o_char:GetID()] = true
                char:SetValue("Damaged", damaged, false)
                local blood_p = Particle(
                    o_char:GetLocation(),
                    Rotator(math.random(360) - 180, math.random(360) - 180, math.random(360) - 180),
                    "nanos-world::PS_Blood_Impact",
                    true,
                    true
                )
                Events.BroadcastRemote("ShovelDamagePlayerSound", o_char:GetLocation())
                o_char:ApplyDamage(Shovel_Damage, "", DamageType.Punch, FindLookAtLocation(char:GetLocation(), o_char:GetLocation()):GetForwardVector(), char:GetPlayer())
            end
        end
    end
end

function CreateShovelAttackTrigger(char)
    In_Attack_Trigger[char:GetID()] = {}

    local Attack_Trigger = Trigger(char:GetLocation(), Rotator(), Shovel_Trigger_Size, TriggerType.Sphere, DEBUG_MODE, Color.RED, {"Character"})
    Attack_Trigger:AttachTo(char, AttachmentRule.SnapToTarget, "", 0, false)
    Attack_Trigger:SetRelativeLocation(Shovel_Trigger_Offset)
    Attack_Trigger:Subscribe("BeginOverlap", function(trigger, o_char)
        if o_char and o_char:IsValid() then
            if char and char:IsValid() then
                if o_char ~= char then
                    In_Attack_Trigger[char:GetID()][o_char:GetID()] = true
                    if char:GetValue("ShovelAttacking") then
                        DoShovelDamage(char, o_char)
                    end
                end
            end
        end
    end)
    Attack_Trigger:Subscribe("EndOverlap", function(trigger, o_char)
        if o_char and o_char:IsValid() then
            if char and char:IsValid() then
                if o_char ~= char then
                    In_Attack_Trigger[char:GetID()][o_char:GetID()] = nil
                end
            end
        end
    end)
end

Character.Subscribe("Destroy", function(char)
    if In_Attack_Trigger[char:GetID()] then
        In_Attack_Trigger[char:GetID()] = nil
    end
end)

Events.SubscribeRemote("ShovelAttack", function(ply, char)
    if char:IsValid() then
        char:SetValue("ShovelCooldown", true, true)
        char:PlayAnimation("nanos-world::AM_Mannequin_Melee_Slash_Attack", AnimationSlotType.UpperBody, false, 0.25, 0.25, 1.0, false)

        char:SetValue("Damaged", {}, false)

        Timer.SetTimeout(function()
            if char:IsValid() then
                char:SetValue("ShovelAttacking", true, false)
                for k, v in pairs(In_Attack_Trigger[char:GetID()]) do
                    if v then
                        for k2, v2 in pairs(Character.GetAll()) do
                            if k == v2:GetID() then
                                DoShovelDamage(char, v2)
                            end
                        end
                    end
                end
                --char:SetLocation(char:GetLocation() + Vector(0, 0, 100))
            end
        end, Shovel_Start_Attack_Time)

        Timer.SetTimeout(function()
            if char:IsValid() then
                char:SetValue("ShovelAttacking", nil, false)
                char:SetValue("Damaged", nil, false)
                --char:SetLocation(char:GetLocation() + Vector(0, 0, 100))
            end
        end, Shovel_End_Attack_Time)

        Timer.SetTimeout(function()
            if char:IsValid() then
                char:SetValue("ShovelCooldown", false, true)
                --char:SetLocation(char:GetLocation() + Vector(0, 0, 100))
            end
        end, Shovel_Cooldown_ms)
    end
end)