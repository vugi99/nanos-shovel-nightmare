

DEBUG_MODE = false

Sky_Time = {3, 0}

Max_Round_Time_ms = 600000
Player_Respawn_Time_ms = 5000

Show_Kills = true

Added_Rotator_For_Anchor = Rotator(-20, 0, 0)
Anchor_Max_Distance_From_Cam_3rd_Person = 450
Anchor_Max_Distance_From_Cam_1st_Person = 350
Shovel_Anchor_Force = 4000
Shovel_Distance_Power = 0.9

Shovel_Prop_Anchor_Location_Offset = Vector(0, 0, -10)
Shovel_Prop_Rotation_Offset_From_Cam_Rot = Rotator(0, 90, 40)

Shovel_Damage = 100
Shovel_Trigger_Offset = Vector(100, 0, 20)
Shovel_Trigger_Size = Vector(120)
Shovel_Start_Attack_Time = 500
Shovel_End_Attack_Time = 700
Shovel_Cooldown_ms = 1200

Character_Outline_Color = Color.RED
Character_Outline_Thickness = 1
Character_Outline_Enabled = true

Character_Capsule_Size = 32


Player_Names_On_Heads = true
Player_Name_Text3D_Head_Offset = Vector(0, 0, 105)
Player_Name_Text3D_Scale = Vector(0.5, 0.5, 0.5)



Shovel_Dig_Sound = {
    base_ref = "package://" .. Package.GetName() .. "/Client/Sounds/Metal/metal_",
    ext = ".ogg",
    random_start = 1,
    random_to = 12,
    volume = 0.6,
    radius = 400,
    falloff_distance = 2500,
}
Shovel_Kill_Sound = {
    base_ref = "package://" .. Package.GetName() .. "/Client/Sounds/Kill/kill_",
    ext = ".ogg",
    random_start = 1,
    random_to = 2,
    volume = 0.6,
    radius = 400,
    falloff_distance = 2500,
}
Shovel_Remove_Sound = {
    base_ref = "package://" .. Package.GetName() .. "/Client/Sounds/Remove/remove_",
    ext = ".ogg",
    random_start = 1,
    random_to = 5,
    volume = 0.6,
    radius = 400,
    falloff_distance = 2500,
}