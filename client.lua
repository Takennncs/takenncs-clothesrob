-- created by takenncs
local QBCore = exports['qb-core']:GetCoreObject()
local cooldowns = {}
local doorHashes = {
    {hash = -1148826190, coords = vector3(72.3, -1399.1, 28.4)},      -- Discount Store
    {hash = -1148826190, coords = vector3(78.5406, -1400.4276, 29.3762)}, 
{hash = -1148826190, coords = vector3(81.3938, -1398.2516, 29.3762)}, 
    {hash = 1780022985, coords = vector3(-709.4, -153.8, 36.4)},      -- Ponsonbys
    {hash = -1922281023, coords = vector3(-163.3, -303.0, 38.7)},     -- Binco
    {hash = -1922281023, coords = vector3(427.1, -800.6, 28.5)},      -- Binco
    {hash = -1922281023, coords = vector3(-822.4, -1073.7, 10.3)},    -- Binco
    {hash = -1148826190, coords = vector3(-1193.8, -768.1, 16.3)},    -- Suburban
    {hash = 1780022985, coords = vector3(-1450.7, -238.3, 48.8)},     -- Ponsonbys
    {hash = -1148826190, coords = vector3(4.5, 6512.4, 30.9)},        -- Suburban
    {hash = -1148826190, coords = vector3(615.2, 2762.5, 41.1)},      -- Discount Store
    {hash = -1148826190, coords = vector3(1693.3, 4822.7, 41.1)},     -- Discount Store
    {hash = -1148826190, coords = vector3(1196.6, 2710.2, 37.2)},     -- Suburban
    {hash = -1148826190, coords = vector3(-3171.9, 1043.6, 19.9)},    -- Suburban
    {hash = -1148826190, coords = vector3(-1108.4, 2708.9, 18.1)}     -- Discount Store
}

local robLocations = {
    {coords = vector3(72.3, -1399.1, 28.4)},     
    {coords = vector3(78.5406, -1400.4276, 29.3762)}, -- Discount Store
    {coords = vector3(81.3938, -1398.2516, 29.3762)}, 
    {coords = vector3(81.3803, -1393.5721, 29.3762)}, 
    {coords = vector3(-706.5170, -160.9087, 37.4151)},      -- Ponsonbys
    {coords = vector3(-711.6667, -147.6994, 37.6406)},     
    {coords = vector3(-166.9330, -309.2851, 39.9588)},     -- Binco
    {coords = vector3(-157.9595, -295.6917, 39.9128)},     
    {coords = vector3(-828.4420, -1077.8198, 11.3282)},    -- Binco
    {coords = vector3(-824.4383, -1081.5792, 11.3282)},   
    {coords = vector3(-1195.9072, -771.4931, 17.3206)},    -- Suburban
    {coords = vector3(-1191.2194, -771.8986, 17.3265)},    
    {coords = vector3(-1458.3529, -242.0610, 50.0834)},     -- Ponsonbys
    {coords = vector3(-1446.0095, -234.1436, 50.0350)},    
    {coords = vector3(9.7887, 6517.9546, 31.8779)},        -- Suburban
    {coords = vector3(5.1289, 6520.8599, 31.8779)},        
    {coords = vector3(614.9911, 2758.5479, 42.0881)},      -- Discount Store
    {coords = vector3(622.4673, 2758.2524, 42.0881)},     
    {coords = vector3(1693.1152, 4830.1357, 42.0632)},     -- Discount Store
    {coords = vector3(1687.1935, 4828.2139, 42.0631)},     
    {coords = vector3(1189.2113, 2709.4866, 38.2227)},     -- Suburban
    {coords = vector3(1191.1600, 2704.2993, 38.2226)},     
    {coords = vector3(-3174.5940, 1044.8567, 20.8632)},    -- Suburban
    {coords = vector3(-3169.6685, 1048.0476, 20.8632)},   
    {coords = vector3(-1107.3047, 2706.0579, 19.1079)}     -- Discount Store
}

local function LockDoors(coords)
    local hasNearbyDoor = false

    for _, door in pairs(doorHashes) do
        if #(coords - door.coords) < 5.0 then
            hasNearbyDoor = true
            break
        end
    end

    if not hasNearbyDoor then
        return
    end

    local alarmId = GetSoundId()
    PlaySoundFromCoord(alarmId, "VEHICLES_HORNS_AMBULANCE_WARNING", coords.x, coords.y, coords.z, 0, 0, 0)

    for _, door in pairs(doorHashes) do
        if #(coords - door.coords) < 2.0 then
            local doorObject = GetClosestObjectOfType(door.coords.x, door.coords.y, door.coords.z, 5.0, door.hash, false, false, false)
            if doorObject ~= 0 then
                FreezeEntityPosition(doorObject, true)
            end
        end
    end

    SetTimeout(60000, function()
        StopSound(alarmId)
        ReleaseSoundId(alarmId)

        for _, door in pairs(doorHashes) do
            if #(coords - door.coords) < 2.0 then
                local doorObject = GetClosestObjectOfType(door.coords.x, door.coords.y, door.coords.z, 5.0, door.hash, false, false, false)
                if doorObject ~= 0 then
                    FreezeEntityPosition(doorObject, false)
                end
            end
        end
    end)
end

local function IsLocationOnCooldown(coords)
    local locationKey = tostring(coords)
    if cooldowns[locationKey] and cooldowns[locationKey] > GetGameTimer() then
        return true
    end
    return false
end

local function SetLocationCooldown(coords)
    local locationKey = tostring(coords)
    cooldowns[locationKey] = GetGameTimer() + (120 * 1000)
end
local QBCore = exports['qb-core']:GetCoreObject()

local function RobClothing(coords)
    if IsLocationOnCooldown(coords) then
        QBCore.Functions.Notify('Kõik kohad on tühjad :(', 'error')
        return
    end

    local success = lib.progressBar({
        duration = 25000,
        label = 'Lased riideid turki...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            car = true,
            move = true,
        },
        anim = {
            dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@",
            clip = "machinic_loop_mechandplayer",
        },
    })

    if success then
        if math.random(1, 100) <= 30 then
            QBCore.Functions.Notify('Poe turvamees märkas teid!', 'error')
            LockDoors(coords)
            TriggerServerEvent('police:server:policeAlert', 'Poe röövimine on käimas')
            return
        end

        SetLocationCooldown(coords)
        TriggerServerEvent('takenncs-clothesrob:server:GiveItems')
    end
end


CreateThread(function()
    for _, location in pairs(robLocations) do
        exports.ox_target:addSphereZone({
            coords = location.coords,
            radius = 1.5,
            options = {
                {
                    name = 'rob_clothing',
                    icon = 'fas fa-mask',
                    label = 'Röövi riideid',
                    onSelect = function()
                        RobClothing(location.coords)
                    end
                }
            }
        })
    end
end)

CreateThread(function()
    while true do
        Wait(1000)
        local playerCoords = GetEntityCoords(PlayerPedId())
        for _, door in pairs(doorHashes) do
            local distance = #(playerCoords - door.coords)
            if distance < 50.0 then
                local doorObject = GetClosestObjectOfType(door.coords.x, door.coords.y, door.coords.z, 5.0, door.hash, false, false, false)
                if doorObject ~= 0 then
                    local locked = IsLocationOnCooldown(door.coords) or cooldowns[tostring(door.coords)] ~= nil
                    FreezeEntityPosition(doorObject, locked)
                end
            end
        end
    end
end)
