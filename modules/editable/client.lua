
local res = GetCurrentResourceName()

IsPlayerBusy = function()
    return (LocalPlayer.state.isDead or IsPedCuffed(PlayerPedId())) and true or false
end

IsPlayerRestrained = function(serverId)
    local playerIndex = GetPlayerFromServerId(serverId)
    local ped = playerIndex ~= -1 and GetPlayerPed(playerIndex) or 0
    return (Player(serverId).state.isDead or (ped ~= 0 and IsPedCuffed(ped))) and true or false
end

RegisterVehicleInteraction = function(name, icon, label, action, canInteract, distance)
    Bridge.Target.addVehicle({
        {
            name = ("%s:%s"):format(res, name),
            icon = icon,
            label = label,
            distance = distance or 2.5,
            canInteract = function(entity)
                if not entity or not DoesEntityExist(entity) then return false end
                if not NetworkGetEntityIsNetworked(entity) then return false end
                return canInteract(entity)
            end,
            onSelect = function(data)
                action(data.entity)
            end
        }
    })
end

RegisterPedInteraction = function(name, icon, label, action, canInteract, distance)
    Bridge.Target.addPlayer({
        {
            name = ("%s:%s"):format(res, name),
            icon = icon,
            label = label,
            distance = distance or 2.0,
            canInteract = function(entity)
                if not entity or not DoesEntityExist(entity) then return false end
                return canInteract(entity)
            end,
            onSelect = function(data)
                action(data.entity)
            end
        }
    })
end

ProgressBar = function(label, duration, canCancel)
    if not Config.UseProgressBar then return true end

    return Bridge.Progress.Start({
        duration = duration,
        label = label,
        canCancel = canCancel,
        disable = {
            move = true,
            car = true,
            combat = true
        }
    }) and true or false
end

IsVehicleNpc = function(vehicle)
    for i = -1, (GetVehicleMaxNumberOfPassengers(vehicle) - 1) do
        if not IsVehicleSeatFree(vehicle, i) then
            local ped = GetPedInVehicleSeat(vehicle, i)
            if DoesEntityExist(ped) then
                if not IsPedAPlayer(ped) then
                    return true
                end
            end
        end
    end

    return false
end

IsVehicleOpen = function(vehicle)
    return GetVehicleDoorLockStatus(vehicle) <= 1
end

IsTrunkOpen = function(vehicle)
    return GetVehicleDoorAngleRatio(vehicle, 5) > 0.1
end

CheckVehicleSpeed = function(vehicle)
    return (GetEntitySpeed(vehicle) * 2.236936) < 15.0
end

CanEnterVehicleTrunk = function(vehicle)
    if InTrunk then return false end
    if IsPlayerBusy() then return false end
    if not Offsets[GetEntityModel(vehicle)] then return false end

    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    if not NetworkDoesNetworkIdExist(netId) then return false end

    local state = Entity(vehicle).state
    if not state or state.Trunk ~= nil then return false end

    return IsVehicleOpen(vehicle) and IsTrunkOpen(vehicle)
end

CanExitVehicleTrunk = function(vehicle)
    return InTrunk and not IsPlayerBusy() and IsTrunkOpen(vehicle) and true or false
end

HudAddNotification = function(message, type)
    Bridge.Notify.showNotify(message, type or "info")
end

SetPedProofInTrunk = function(ped, state)
    SetEntityProofs(ped, false, false, state, false, false, state, false, false)
end

CanPutPedInTrunk = function(targetPed)
    if not DoesEntityExist(targetPed) then return false end
    if IsPlayerBusy() then return false end

    local playerIndex = NetworkGetPlayerIndexFromPed(targetPed)
    if playerIndex == -1 then return false end

    local targetServerId = GetPlayerServerId(playerIndex)
    if Player(targetServerId).state.InTrunk ~= nil then return false end
    if not IsPlayerRestrained(targetServerId) then return false end

    return GetClosestVehicle_T(true, 3.0) ~= nil
end

CanPullPedFromTrunk = function(vehicle)
    if InTrunk then return false end
    if IsPlayerBusy() then return false end

    local trunk = Entity(vehicle).state.Trunk
    if trunk == nil then return false end

    if not IsPlayerRestrained(trunk) then return false end

    return IsVehicleOpen(vehicle)
end

DisableAllControlActions2 = function()
    DisableAllControlActions(0)
end

AddEventHandler("npk-trunks:isUsingCamera", function(state)

end)

AddEventHandler("npk-trunks:inEditor", function(state)

end)

RegisterNetEvent("npk-trunks:forceExit", function()
    if not InTrunk or not DoesEntityExist(TrunkVehicle) then return end
    GetOutTrunk(TrunkVehicle, NetworkGetNetworkIdFromEntity(TrunkVehicle))
end)

Citizen.CreateThread(function()
    RegisterVehicleInteraction("enter_trunk", "fas fa-truck-loading", locale('target.enter'), function(vehicle)
        TriggerEvent("npk-trunks:enterTrunk", vehicle)
    end, CanEnterVehicleTrunk)

    RegisterVehicleInteraction("exit_trunk", "fas fa-truck-loading", locale('target.exit'), function(vehicle)
        TriggerEvent("npk-trunks:exitTrunk", vehicle)
    end, CanExitVehicleTrunk)

    RegisterPedInteraction("put_player_in_trunk", "fas fa-box", locale('target.put_in'), function(targetPed)
        TriggerEvent("npk-trunks:putInClosest", targetPed)
    end, CanPutPedInTrunk)

    RegisterVehicleInteraction("pull_player_from_trunk", "fas fa-box-open", locale('target.pull_out'), function(vehicle)
        TriggerEvent("npk-trunks:takeOutPlayer", vehicle)
    end, CanPullPedFromTrunk)
end)
