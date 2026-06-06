local QBCore = exports['qb-core']:GetCoreObject()
local Ox = require '@ox_lib.init'

local PlayerData = {}
local CurrentRoute = nil
local CurrentDeliveryIndex = 1
local IsMenuOpen = false
local NpcSpawned = false
local DeliveryBlip = nil

local function Debug(message)
    if Config.Debug then
        print('^2[jv_delivery - CLIENT]^7 ' .. message)
    end
end

local function Notify(title, description, type)
    TriggerEvent('ox_lib:notify', {
        title = title,
        description = description,
        type = type or 'info',
        position = Config.NotifyPosition,
        duration = Config.NotifyDuration
    })
end

local function GetDistance(coords1, coords2)
    return #(coords1 - coords2)
end

local function LoadModel(model)
    if type(model) == 'string' then
        model = GetHashKey(model)
    end
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end
    return model
end

local function CreateDeliveryNpc()
    if NpcSpawned then return end
    local model = LoadModel(Config.NPC.model)
    local npc = CreatePed(4, model, Config.NPC.coords.x, Config.NPC.coords.y, Config.NPC.coords.z - 1, Config.NPC.heading, true, false)
    if npc then
        SetEntityAsMissionEntity(npc, true, true)
        TaskStartScenarioInPlace(npc, Config.NPC.scenario, 0, true)
        FreezeEntityPosition(npc, true)
        NpcSpawned = true
        Debug('NPC created successfully')
    end
end

local function CreateWaypoint(coords, label)
    if DoesBlipExist(DeliveryBlip) then
        RemoveBlip(DeliveryBlip)
    end
    SetNewWaypoint(coords.x, coords.y)
    DeliveryBlip = GetFirstBlipInfoId(8)
    if DoesBlipExist(DeliveryBlip) then
        SetBlipRoute(DeliveryBlip, true)
        SetBlipLabel(DeliveryBlip, label)
    end
    Notify('GPS Updated', 'Heading to: ' .. label, 'info')
end

local function DrawDeliveryMarker(coords)
    local distance = GetDistance(GetEntityCoords(PlayerPedId()), coords)
    if distance < 100.0 then
        DrawMarker(Config.Marker.type, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, Config.Marker.scale.x, Config.Marker.scale.y, Config.Marker.scale.z, Config.Marker.color.r, Config.Marker.color.g, Config.Marker.color.b, Config.Marker.color.a, false, true, 2, false, nil, nil, false)
        if distance < 2.5 then
            Ox.showTextUI({position = 'left-center', icon = 'fas fa-box', text = '[E] Deliver Package'})
        end
    end
end

local function DeliverPackage()
    if not CurrentRoute then
        Notify('Error', 'No active route', 'error')
        return
    end
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local currentLocation = CurrentRoute.locations[CurrentDeliveryIndex]
    if not currentLocation then
        Notify('Error', 'Invalid delivery location', 'error')
        return
    end
    local distance = GetDistance(coords, currentLocation.coords)
    if distance > 5.0 then
        Notify('Error', 'You must be at the delivery location', 'error')
        return
    end
    TriggerServerEvent('jv_delivery:deliverPackage', CurrentRoute.id, CurrentDeliveryIndex)
end

local function UpdateDeliveryProgress(remainingDeliveries)
    CurrentDeliveryIndex = CurrentDeliveryIndex + 1
    if CurrentDeliveryIndex > #CurrentRoute.locations then
        Notify('Success', 'Route completed! You earned $' .. CurrentRoute.payment, 'success')
        CurrentRoute = nil
        CurrentDeliveryIndex = 1
        if DoesBlipExist(DeliveryBlip) then
            RemoveBlip(DeliveryBlip)
        end
    else
        local nextLocation = CurrentRoute.locations[CurrentDeliveryIndex]
        CreateWaypoint(nextLocation.coords, nextLocation.label)
        Notify('Delivery', 'Package delivered! ' .. remainingDeliveries .. ' remaining', 'success')
    end
end

local function CancelRoute()
    if not CurrentRoute then
        Notify('Error', 'No active route to cancel', 'error')
        return
    end
    local alert = Ox.inputDialog({{{type = 'select', label = 'Confirm Cancellation', options = {{label = 'Yes, cancel', value = 'yes'}, {label = 'No, keep going', value = 'no'}}, required = true}}}, {allowCancel = true})
    if alert and alert[1] == 'yes' then
        TriggerServerEvent('jv_delivery:cancelRoute', CurrentRoute.id)
        CurrentRoute = nil
        CurrentDeliveryIndex = 1
        if DoesBlipExist(DeliveryBlip) then
            RemoveBlip(DeliveryBlip)
        end
        Notify('Info', 'Route cancelled', 'info')
    end
end

local function CloseMenu()
    SendNUIMessage({action = 'close'})
    IsMenuOpen = false
end

local function OpenMenu()
    if IsMenuOpen then return end
    IsMenuOpen = true
    local availableRoutes = {}
    for _, route in ipairs(Config.Routes) do
        table.insert(availableRoutes, {id = route.id, name = route.name, payment = route.payment, packages = route.requiredPackages})
    end
    SendNUIMessage({action = 'open', routes = availableRoutes, currentRoute = CurrentRoute, deliveryIndex = CurrentDeliveryIndex})
    SetNuiFocus(true, true)
end

RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    IsMenuOpen = false
    cb('ok')
end)

RegisterNUICallback('startRoute', function(data, cb)
    local routeId = data.routeId
    if CurrentRoute then
        Notify('Error', 'You are already on a delivery route!', 'error')
        cb('already_on_route')
        return
    end
    local selectedRoute = nil
    for _, route in ipairs(Config.Routes) do
        if route.id == routeId then
            selectedRoute = route
            break
        end
    end
    if not selectedRoute then
        Notify('Error', 'Route not found', 'error')
        cb('not_found')
        return
    end
    TriggerServerEvent('jv_delivery:startRoute', routeId)
    cb('ok')
end)

RegisterNUICallback('cancelRoute', function(data, cb)
    CancelRoute()
    cb('ok')
end)

RegisterNetEvent('jv_delivery:routeStarted')
AddEventHandler('jv_delivery:routeStarted', function(route)
    CurrentRoute = route
    CurrentDeliveryIndex = 1
    if route and route.locations and route.locations[1] then
        CreateWaypoint(route.locations[1].coords, route.locations[1].label)
    end
    Notify('Success', 'Route started! Deliver ' .. route.requiredPackages .. ' packages', 'success')
    Debug('Route started: ' .. route.name)
    SetNuiFocus(false, false)
    IsMenuOpen = false
end)

RegisterNetEvent('jv_delivery:routeStartFailed')
AddEventHandler('jv_delivery:routeStartFailed', function(reason)
    local message = reason or 'Failed to start route'
    Notify('Error', message, 'error')
end)

RegisterNetEvent('jv_delivery:packageDelivered')
AddEventHandler('jv_delivery:packageDelivered', function(data)
    UpdateDeliveryProgress(data.remaining)
end)

RegisterNetEvent('jv_delivery:routeCancelled')
AddEventHandler('jv_delivery:routeCancelled', function()
    CurrentRoute = nil
    CurrentDeliveryIndex = 1
    if DoesBlipExist(DeliveryBlip) then
        RemoveBlip(DeliveryBlip)
    end
end)

RegisterCommand('delivery', function(source, args, rawCommand)
    OpenMenu()
end, false)

RegisterCommand('deliverycancel', function(source, args, rawCommand)
    CancelRoute()
end, false)

Citizen.CreateThread(function()
    while true do
        Wait(0)
        if not NpcSpawned then
            CreateDeliveryNpc()
        end
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local distance = GetDistance(coords, Config.NPC.coords)
        if distance < Config.NPC.interactionDistance then
            Ox.showTextUI({position = 'left-center', icon = 'fas fa-clipboard', text = '[E] Open Delivery Menu'})
            if IsControlJustPressed(0, 38) then
                OpenMenu()
            end
        elseif distance < 50.0 then
        else
            Wait(500)
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Wait(0)
        if CurrentRoute then
            local currentLocation = CurrentRoute.locations[CurrentDeliveryIndex]
            if currentLocation then
                DrawDeliveryMarker(currentLocation.coords)
                local ped = PlayerPedId()
                local coords = GetEntityCoords(ped)
                local distance = GetDistance(coords, currentLocation.coords)
                if distance < 2.5 then
                    if IsControlJustPressed(0, 38) then
                        DeliverPackage()
                    end
                end
            end
        else
            if Ox.getTextUI() then
                Ox.hideTextUI()
            end
            Wait(500)
        end
    end
end)

AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
    Debug('Player data loaded')
end)

AddEventHandler('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerData.job = JobInfo
    Debug('Job updated: ' .. JobInfo.name)
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    PlayerData = QBCore.Functions.GetPlayerData()
    CreateDeliveryNpc()
    Debug('Resource started')
end)

AddEventHandler('onClientResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    if IsMenuOpen then
        SetNuiFocus(false, false)
    end
    if DoesBlipExist(DeliveryBlip) then
        RemoveBlip(DeliveryBlip)
    end
    Debug('Resource stopped')
end)

function GetPlayerRoute()
    return CurrentRoute
end

function IsPlayerOnDelivery()
    return CurrentRoute ~= nil
end

exports('GetPlayerRoute', GetPlayerRoute)
exports('IsPlayerOnDelivery', IsPlayerOnDelivery)