
function table_count(ta)
    local count = 0
    for k, v in pairs(ta) do count = count + 1 end
    return count
end

function RelRot1(r, r2)
    local val = r2 - r
    if val > 180 then
       val = -180 + (val - 180)
    elseif val < -180 then
       val = 180 + (val + 180)
    end
    return val
end

function FindLookAtLocation(loc, loc2)
    -- Returns a rotation that makes the first location look at the second location
    local dir = loc2 - loc
    local rot = Rotator()
    local size = dir:Size()
    if size ~= 0 then
        rot.Pitch = math.deg(math.asin(dir.Z / size))
    end
    rot.Yaw = math.deg(math.atan(dir.Y, dir.X))
    return rot
end

function RandomSound(random_sound_tbl)
    if random_sound_tbl.base_ref then
        local random_s_id = math.random(random_sound_tbl.random_start, random_sound_tbl.random_to)
        local random_s_id_str = tostring(random_s_id)
        return random_sound_tbl.base_ref .. random_s_id_str .. random_sound_tbl.ext
    end
end