local QBCore = exports['qb-core']:GetCoreObject()
local Ox = require '@ox_lib.init'

local PlayerRoutes = {}
local RouteCache = {}

local function Debug(message)
    if Config.Debug then
        print('^2[jv_delivery - SERVER]^7 ' .. message)
    end
end

local function GetRouteById(routeId)
    if RouteCache[routeId] then
        return RouteCache[routeId]
    end
    for _, route in ipairs(Config.Routes) do
        if route.id == routeId then
            RouteCache[routeId] = route
            return route
        end
    end
    return nil
end

local function GetPlayerJob(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if Player then
        return Player.PlayerData.job.name
    end
    return nil
end

local function AddPlayerMoney(playerId, account, amount)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if Player then
        Player.Functions.AddMoney(account, amount)
        Debug('Added $' .. amount .. ' (' .. account .. ') to player ' .. playerId)
        return true
    end
    return false
end

local function HasItem(playerId, itemName, count)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    local item = exports.ox_inventory:Search(playerId, itemName)
    if item and #item >= (count or 1) then
        return true
    end
    return false
end

local function RemoveItem(playerId, itemName, count)
    exports.ox_inventory:RemoveItem(playerId, itemName, count or 1)
    Debug('Removed ' .. (count or 1) .. 'x ' .. itemName .. ' from player ' .. playerId)
end

local function AddItem(playerId, itemName, count)
    local success = exports.ox_inventory:AddItem(playerId, itemName, count or 1)
    if success then
        Debug('Added ' .. (count or 1) .. 'x ' .. itemName .. ' to player ' .. playerId)
    else
        Debug('Failed to add ' .. itemName .. ' to player ' .. playerId)
    end
    return success
end

local function GetPlayerRoute(playerId)
    return PlayerRoutes[playerId]
end

local function SetPlayerRoute(playerId, route)
    PlayerRoutes[playerId] = route
end

local function ClearPlayerRoute(playerId)
    PlayerRoutes[playerId] = nil
end

local function NotifyPlayer(playerId, title, description, notifyType)
    TriggerClientEvent('ox_lib:notify', playerId, {title = title, description = description, type = notifyType or 'info', position = Config.NotifyPosition, duration = Config.NotifyDuration})
end

RegisterNetEvent('jv_delivery:startRoute')
AddEventHandler('jv_delivery:startRoute', function(routeId)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then
        TriggerClientEvent('jv_delivery:routeStartFailed', source, 'Player data not found')
        return
    end
    if GetPlayerRoute(source) then
        TriggerClientEvent('jv_delivery:routeStartFailed', source, 'Already on a delivery route!')
        return
    end
    local route = GetRouteById(routeId)
    if not route then
        TriggerClientEvent('jv_delivery:routeStartFailed', source, 'Route not found')
        return
    end
    if route.requiredJob then
        local playerJob = GetPlayerJob(source)
        if playerJob ~= route.requiredJob then
            TriggerClientEvent('jv_delivery:routeStartFailed', source, 'You don\'t have permission to access this route')
            NotifyPlayer(source, 'Error', 'You don\'t have permission', 'error')
            Debug('Player ' .. source .. ' tried to access restricted route: ' .. route.name)
            return
        end
    end
    if not HasItem(source, route.packageItem, route.requiredPackages) then
        for i = 1, route.requiredPackages do
            local success = AddItem(source, route.packageItem, 1)
            if not success then
                TriggerClientEvent('jv_delivery:routeStartFailed', source, 'Your inventory is full!')
                NotifyPlayer(source, 'Error', 'Not enough inventory space', 'error')
                return
            end
        end
    end
    SetPlayerRoute(source, route)
    Debug('Player ' .. source .. ' started route: ' .. route.name)
    TriggerClientEvent('jv_delivery:routeStarted', source, route)
    NotifyPlayer(source, 'Success', 'Route started! Deliver ' .. route.requiredPackages .. ' packages', 'success')
end)

RegisterNetEvent('jv_delivery:deliverPackage')
AddEventHandler('jv_delivery:deliverPackage', function(routeId, locationIndex)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then
        TriggerClientEvent('jv_delivery:routeStartFailed', source, 'Player data not found')
        return
    end
    local activeRoute = GetPlayerRoute(source)
    if not activeRoute or activeRoute.id ~= routeId then
        TriggerClientEvent('jv_delivery:routeStartFailed', source, 'No active route')
        return
    end
    if locationIndex < 1 or locationIndex > #activeRoute.locations then
        TriggerClientEvent('jv_delivery:routeStartFailed', source, 'Invalid delivery location')
        return
    end
    if not HasItem(source, activeRoute.packageItem, 1) then
        TriggerClientEvent('jv_delivery:routeStartFailed', source, 'You don\'t have the required package!')
        NotifyPlayer(source, 'Error', 'Missing package', 'error')
        Debug('Player ' .. source .. ' tried to deliver without package')
        return
    end
    RemoveItem(source, activeRoute.packageItem, 1)
    if locationIndex == #activeRoute.locations then
        local paymentAccount = Config.PaymentType
        local paymentAmount = activeRoute.payment
        local success = AddPlayerMoney(source, paymentAccount, paymentAmount)
        if success then
            TriggerClientEvent('ox_lib:notify', source, {title = 'Route Completed!', description = 'You earned $' .. paymentAmount, type = 'success', position = Config.NotifyPosition, duration = Config.NotifyDuration})
            Debug('Player ' .. source .. ' completed route and received $' .. paymentAmount)
        else
            TriggerClientEvent('jv_delivery:routeStartFailed', source, 'Payment processing failed')
            return
        end
        ClearPlayerRoute(source)
        TriggerClientEvent('jv_delivery:routeCancelled', source)
    else
        local remainingDeliveries = (#activeRoute.locations - locationIndex)
        TriggerClientEvent('jv_delivery:packageDelivered', source, {remaining = remainingDeliveries})
        NotifyPlayer(source, 'Delivered', 'Package delivered! ' .. remainingDeliveries .. ' remaining', 'success')
        Debug('Player ' .. source .. ' delivered package. Remaining: ' .. remainingDeliveries)
    end
end)

RegisterNetEvent('jv_delivery:cancelRoute')
AddEventHandler('jv_delivery:cancelRoute', function(routeId)
    local source = source
    local activeRoute = GetPlayerRoute(source)
    if not activeRoute or activeRoute.id ~= routeId then
        TriggerClientEvent('jv_delivery:routeStartFailed', source, 'No active route to cancel')
        return
    end
    if Config.RemovePackagesOnCancel then
        local remainingPackages = exports.ox_inventory:Search(source, activeRoute.packageItem)
        if remainingPackages and #remainingPackages > 0 then
            for i = 1, #remainingPackages do
                RemoveItem(source, activeRoute.packageItem, 1)
            end
            Debug('Removed remaining packages from player ' .. source)
        end
    end
    ClearPlayerRoute(source)
    TriggerClientEvent('jv_delivery:routeCancelled', source)
    NotifyPlayer(source, 'Cancelled', 'Route cancelled', 'info')
    Debug('Player ' .. source .. ' cancelled route: ' .. activeRoute.name)
end)

AddEventHandler('playerDropped', function(reason)
    local playerId = source
    if GetPlayerRoute(playerId) then
        local route = GetPlayerRoute(playerId)
        Debug('Player ' .. playerId .. ' left while on route: ' .. route.name)
        if Config.RemovePackagesOnCancel then
            local remainingPackages = exports.ox_inventory:Search(playerId, route.packageItem)
            if remainingPackages and #remainingPackages > 0 then
                for i = 1, #remainingPackages do
                    RemoveItem(playerId, route.packageItem, 1)
                end
            end
        end
        ClearPlayerRoute(playerId)
    end
end)

RegisterCommand('deliveryinfo', function(source, args, rawCommand)
    if source == 0 then
        print('^2[Delivery Info]^7 Total Routes: ' .. #Config.Routes)
        for _, route in ipairs(Config.Routes) do
            print('  - ' .. route.name .. ' (ID: ' .. route.id .. ') - Payment: $' .. route.payment)
        end
    else
        TriggerClientEvent('chat:addMessage', source, {args = { 'Delivery', 'Total Routes: ' .. #Config.Routes }, color = { 0, 150, 255 }})
    end
end, false)

RegisterCommand('deliveryadmin', function(source, args, rawCommand)
    if source == 0 then
        if args[1] == 'playerroutes' then
            print('^2[Delivery - Active Routes]^7')
            for playerId, route in pairs(PlayerRoutes) do
                print('  Player ' .. playerId .. ' - Route: ' .. route.name)
            end
        elseif args[1] == 'clear' then
            PlayerRoutes = {}
            print('^2[Delivery]^7 All active routes cleared')
        end
    end
end, false)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for _, route in ipairs(Config.Routes) do
        RouteCache[route.id] = route
    end
    Debug('Resource started with ' .. #Config.Routes .. ' routes')
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for playerId, route in pairs(PlayerRoutes) do
        if Config.RemovePackagesOnCancel then
            local remainingPackages = exports.ox_inventory:Search(playerId, route.packageItem)
            if remainingPackages and #remainingPackages > 0 then
                for i = 1, #remainingPackages do
                    RemoveItem(playerId, route.packageItem, 1)
                end
            end
        end
    end
    PlayerRoutes = {}
    Debug('Resource stopped and cleaned up')
end)