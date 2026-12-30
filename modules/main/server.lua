local playersToVehicles = {}
local vehiclesToPlayers = {}

local function isRestrained(serverId)
    serverId = tonumber(serverId)
    if not serverId or GetPlayerName(serverId) == nil then return false end

    local ped = GetPlayerPed(serverId)
    return (Player(serverId).state.isDead or (ped ~= 0 and IsPedHandcuffed(ped))) and true or false
end

Bridge.Callback.register("npk-trunks:getOffsets", function()
    return Offsets
end)

Bridge.Callback.register("npk-trunks:isAdmin", function(source)
    return IsPlayerAceAllowed(source, "command.trunk_leave")
end)

lib.addCommand("trunk_leave", {
    help = locale('command.trunk_leave'),
    restricted = Config.AdminGroups,
}, function(source)
    if source > 0 then TriggerClientEvent("npk-trunks:forceExit", source) end
end)

RegisterNetEvent("npk-trunks:inTrunk", function(netId, state)
    local _source = source
    local playerState = Player(_source).state
    local vehicle = NetworkGetEntityFromNetworkId(netId)

    if DoesEntityExist(vehicle) then
        local vehicleState = Entity(vehicle).state
        if state then
            if playerState then
                if playerState.InTrunkNet ~= nil then
                    TriggerClientEvent("npk-trunks:getOut", _source, netId)
                    return
                end
            end
            playerState.InTrunkNet = netId
            playersToVehicles[tostring(_source)] = vehicle
            vehiclesToPlayers[tostring(vehicle)] = _source
            vehicleState.Trunk = tonumber(_source)
        else
            if playerState then
                playerState.InTrunkNet = nil
            end
            playersToVehicles[tostring(_source)] = nil
            vehiclesToPlayers[tostring(vehicle)] = nil
            vehicleState.Trunk = nil
        end
    end
end)

RegisterNetEvent("npk-trunks:putInClosest", function(targetServerId, netId)
    local _source = source
    local vehicle = NetworkGetEntityFromNetworkId(netId)

    if DoesEntityExist(vehicle) then
        local vehicleState = Entity(vehicle).state
        if vehicleState.Trunk == nil then
            if not isRestrained(_source) and isRestrained(targetServerId) then
                local sourcePed = GetPlayerPed(_source)
                local targetPed = GetPlayerPed(targetServerId)
                if DoesEntityExist(sourcePed) and DoesEntityExist(targetPed) then
                    if #(GetEntityCoords(sourcePed) - GetEntityCoords(targetPed)) < 15.0 and #(GetEntityCoords(sourcePed) - GetEntityCoords(vehicle)) < 15.0 then
                        TriggerClientEvent("npk-trunks:getIn", targetServerId, netId)
                    end
                end
            end
        end
    end
end)

RegisterNetEvent("npk-trunks:takeOutPlayer", function(netId)
    local _source = source
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        local vehicleState = Entity(vehicle).state
        if vehicleState and vehicleState.Trunk ~= nil then
            local targetServerId = vehicleState.Trunk
            if not isRestrained(_source) and isRestrained(targetServerId) then
                local sourcePed = GetPlayerPed(_source)
                local targetPed = GetPlayerPed(targetServerId)
                if DoesEntityExist(sourcePed) and DoesEntityExist(targetPed) then
                    if #(GetEntityCoords(sourcePed) - GetEntityCoords(targetPed)) < 15.0 then
                        TriggerClientEvent("npk-trunks:getOut", targetServerId, netId)
                    end
                end
            end
        end
    end
end)

AddEventHandler("playerDropped", function()
	local _source = tostring(source)
	local vehicle = playersToVehicles[_source]
    if vehicle ~= nil then
        if DoesEntityExist(vehicle) then
            local vehicleState = Entity(vehicle).state
            if vehicleState ~= nil then
                playersToVehicles[_source] = nil
                vehiclesToPlayers[tostring(vehicle)] = nil
                vehicleState.Trunk = nil
            end
        end
    end
end)

AddEventHandler("entityRemoved", function(vehicle)
    local _source = vehiclesToPlayers[tostring(vehicle)]
    if _source ~= nil then
        playersToVehicles[tostring(_source)] = nil
        vehiclesToPlayers[tostring(vehicle)] = nil

        local playerState = Player(_source).state
        if playerState then
            playerState.InTrunkNet = nil
        end
    end
end)

if Config.DevMode then
    RegisterNetEvent("npk-trunks:saveConfig", function(model, offset, rot, models)
        if not IsPlayerAceAllowed(source, "command.trunk_leave") then return end
        local hashToModel = {}
        for i=1, #models do
            hashToModel[joaat(models[i])] = models[i]
        end
        Offsets[model] = {
            o = offset,
            r = rot
        }
        TriggerClientEvent("npk-trunks:setNewOffset", -1, model, offset, rot)
        BuildNewOffsetsFile(hashToModel)
    end)
end

function Round(value, numDecimalPlaces)
	if numDecimalPlaces then
		local power = 10^numDecimalPlaces
		return math.floor((value * power) + 0.5) / (power)
	else
		return math.floor(value + 0.5)
	end
end

function BuildNewOffsetsFile(hashToModel)
    local str = "Offsets = {\n"
    for k, v in pairs(Offsets) do
        str = str .. ("    [`%s`] = {\n        o = vec3(%s, %s, %s),\n        r = vec3(%s, %s, %s)\n    },\n"):format(
            hashToModel[k],
            Round(v.o.x, 2),
            Round(v.o.y, 2), 
            Round(v.o.z, 2), 
            Round(v.r.x, 2), 
            Round(v.r.y, 2),
            Round(v.r.z, 2)
        )
    end
    str = str .. "}"
    local file = io.open(GetResourcePath(GetCurrentResourceName()) .. "/modules/offsets/server.lua", "w")
    if file ~= nil then
        file:write(str)
        file:close()
    end
end