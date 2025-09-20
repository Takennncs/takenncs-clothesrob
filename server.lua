local QBCore = exports['qb-core']:GetCoreObject()

local stolenItems = {
    {name = 'yellow_dress', amount = 1, chance = 2},
    {name = 'yellow_shirt', amount = 1, chance = 2},
    {name = 'orange_shirt', amount = 1, chance = 2},
    {name = 'orange_shirt', amount = 1, chance = 2},
    {name = 'orange_shirt', amount = 1, chance = 2},
    {name = 'orange_shirt', amount = 1, chance = 2},
    {name = 'orange_shirt', amount = 1, chance = 2}
}

RegisterNetEvent('takenncs-clothesrob:server:GiveItems', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local itemsGiven = false
    for _, item in pairs(stolenItems) do
        if math.random(1, 100) <= item.chance then
            if exports.ox_inventory:CanCarryItem(src, item.name, item.amount) then
                exports.ox_inventory:AddItem(src, item.name, item.amount)
                TriggerClientEvent('QBCore:Notify', src, 'Said ' .. item.name, 'success')
                itemsGiven = true
                Wait(100)
            else
                TriggerClientEvent('QBCore:Notify', src, 'Sul on taskud täis!', 'error')
                break
            end
        end
    end

    if not itemsGiven then
        TriggerClientEvent('QBCore:Notify', src, 'Sa ei saanud midagi', 'error')
    end
end)
