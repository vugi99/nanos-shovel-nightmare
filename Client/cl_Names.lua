

-- From VZ

if Player_Names_On_Heads then
    function CheckToAddText3D(char)
        --print(char, char:GetPlayer())
        local local_ply = Client.GetLocalPlayer()
        if local_ply then
            local local_char = local_ply:GetControlledCharacter()
            if local_char == char then
                return
            end
        end
        if (char:GetPlayer() and not char:GetValue("Text3DEnt")) then
            local text_3d = TextRender(
                Vector(),
                Rotator(),
                char:GetPlayer():GetAccountName(),
                Player_Name_Text3D_Scale,
                Color.RED,
                FontType.OpenSans,
                TextRenderAlignCamera.AlignCameraRotation
            )
            text_3d:SetTextSettings(0, 0, 0, TextRenderHorizontalAlignment.Center, TextRenderVerticalAlignment.Center)
            text_3d:AttachTo(char, AttachmentRule.SnapToTarget, "", 0, false)
            text_3d:SetRelativeLocation(Player_Name_Text3D_Head_Offset)
            text_3d:SetMaterialColorParameter("Emissive", Color.RED * 2)

            char:SetValue("Text3DEnt", text_3d)

            --print("Attached")
        end
    end

    Character.Subscribe("Spawn", function(char)
        CheckToAddText3D(char)
    end)

    for k, v in pairs(Character.GetPairs()) do
        if v:GetPlayer() and v:GetPlayer():IsValid() then
            CheckToAddText3D(v)
        end
    end
end