InTrunk = nil
TrunkVehicle = 0
MyServerId = GetPlayerServerId(PlayerId())
CameraTrunkId = -99
Offsets = {}

Citizen.CreateThread(function()
  while not NetworkIsSessionStarted() do
    Citizen.Wait(500)
  end

  Offsets = Bridge.Callback.await("npk-trunks:getOffsets") or {}
end)

AddEventHandler("npk-trunks:enterTrunk", function(vehicle)
  if DoesEntityExist(vehicle) then
    if not IsVehicleNpc(vehicle) then
      if IsVehicleOpen(vehicle) then
        local netId = NetworkGetNetworkIdFromEntity(vehicle)
        if NetworkDoesNetworkIdExist(netId) then
          local ok = ProgressBar(locale('progress.enter'), Config.GetIntoTrunkProgressBar.duration, Config.GetIntoTrunkProgressBar.canCancel)
          if ok then
            GetInTrunk(vehicle, netId)
          end
        end
      end
    end
  else
    HudAddNotification(locale('notify.cannot_enter'), "error")
  end
end)

AddEventHandler("npk-trunks:exitTrunk", function(vehicle)
  if vehicle ~= nil then
    if DoesEntityExist(vehicle) then
      if IsVehicleOpen(vehicle) then
        local netId = NetworkGetNetworkIdFromEntity(vehicle)
        if NetworkDoesNetworkIdExist(netId) then
          if CheckVehicleSpeed(vehicle) then
            if CanExitVehicleTrunk(vehicle) then
              local ok = ProgressBar(locale('progress.exit'), Config.ExitTrunkProgressBar.duration, Config.ExitTrunkProgressBar.canCancel)
              if ok then
                GetOutTrunk(vehicle, netId)
              end
            end
          else
            HudAddNotification(locale('notify.too_fast'), "error")
          end
        end
      end
    end
  end
end)

AddEventHandler("npk-trunks:putInClosest", function(target)
  local ttype = GetEntityType(target)
  if ttype == 2 then
    local ped = PlayerPedId()
    local serverId, pedEntity = GetClosestPlayer()
    if pedEntity then
      if DoesEntityExist(pedEntity) and pedEntity ~= ped then
        target = pedEntity
      end
    else
      return
    end
  end

  local playerIndex = NetworkGetPlayerIndexFromPed(target)
  if playerIndex ~= -1 then
    local serverId = GetPlayerServerId(playerIndex)
    local playerState = Player(serverId).state
    if playerState then
      if playerState.Cuffed or playerState.Dead then
        local vehicle = GetClosestVehicle_T()
        if vehicle ~= nil and DoesEntityExist(vehicle) then
          if not IsVehicleOpen(vehicle) then
            HudAddNotification(locale('notify.locked'), "error")
            return
          end
          if not IsVehicleNpc(vehicle) then
            if IsVehicleOpen(vehicle) then
              local ok = ProgressBar(locale('progress.put_in'), Config.PutPlayerIntoTrunkProgressBar.duration, Config.PutPlayerIntoTrunkProgressBar.canCancel)
              if ok then
                local vehNetId = NetworkGetNetworkIdFromEntity(vehicle)
                if NetworkDoesNetworkIdExist(vehNetId) then
                  TriggerServerEvent("npk-trunks:putInClosest", serverId, vehNetId)
                end
              end
            end
          else
            HudAddNotification(locale('notify.cannot_put_in'), "error")
          end
        end
      end
    end
  end
end)

AddEventHandler("npk-trunks:takeOutPlayer", function(vehicle)
  if not IsVehicleOpen(vehicle) then
    HudAddNotification(locale('notify.locked'), "error")
    return
  end
  local ent = Entity(vehicle).state
  if ent and ent.Trunk ~= nil then
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    local ok = ProgressBar(locale('progress.pull_out'), Config.GetPlayerOutOfTrunkProgressBar.duration, Config.GetPlayerOutOfTrunkProgressBar.canCancel)
    if ok then
      if NetworkDoesNetworkIdExist(netId) then
        if IsVehicleOpen(vehicle) then
          TriggerServerEvent("npk-trunks:takeOutPlayer", netId)
        end
      end
    end
  end
end)

RegisterNetEvent("npk-trunks:getIn")
AddEventHandler("npk-trunks:getIn", function(netId)
  local entity = NetworkGetEntityFromNetworkId(netId)
  if DoesEntityExist(entity) then
    GetInTrunk(entity, netId)
  end
end)

RegisterNetEvent("npk-trunks:getOut")
AddEventHandler("npk-trunks:getOut", function(netId)
  local entity = NetworkGetEntityFromNetworkId(netId)
  if DoesEntityExist(entity) then
    GetOutTrunk(entity, netId)
  end
end)

RegisterNetEvent("npk-trunks:setNewOffset")
AddEventHandler("npk-trunks:setNewOffset", function(model, offsetVec, rotVec)
  Offsets[model] = { o = offsetVec, r = rotVec }
end)

function GetClosestVehicle_T(requireOffset, minDistance)
  local playerForward = GetOffsetFromEntityInWorldCoords(PlayerPedId(), 0.0, 1.0, 0.0)
  local bestDist = nil
  local bestVehicle = nil
  local modelHasOffset = nil
  local vehicles = GetGamePool("CVehicle")
  local defaultMin = 5
  for i = 1, #vehicles do
    local model = GetEntityModel(vehicles[i])
    local offset = Offsets[model]
    if offset ~= nil or requireOffset == false then
      local vcoords = GetEntityCoords(vehicles[i])
      local diff = playerForward - vcoords
      local dist = #diff
      if minDistance == nil then
        local threshold = bestDist or defaultMin
        if dist < threshold then
          bestDist = dist
          bestVehicle = vehicles[i]
        end
      else
        if minDistance > dist then
          bestDist = dist
          bestVehicle = vehicles[i]
        end
      end
    end
  end
  return bestVehicle
end

function GetClosestPlayer()
  local ped = PlayerPedId()
  local players = GetActivePlayers()
  local playerForward = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.0, 0.0)
  local bestDist = nil
  local bestPlayer = nil
  local bestPlayerPed = nil
  local myId = PlayerId()
  for i = 1, #players do
    local pid = players[i]
    if pid ~= myId then
      local pped = GetPlayerPed(pid)
      local pcoords = GetEntityCoords(pped)
      local diff = playerForward - pcoords
      local dist = #diff
      local threshold = bestDist or 2
      if dist < threshold then
        if not IsPedInAnyVehicle(pped, true) then
          bestDist = dist
          bestPlayer = pid
          bestPlayerPed = pped
        end
      end
    end
  end
  local serverId = GetPlayerServerId(bestPlayer)
  return serverId, bestPlayerPed
end

function GetInTrunk(entity, netId)
  if DoesEntityExist(entity) then
    if NetworkDoesNetworkIdExist(netId) then
      if Entity(entity).state and Entity(entity).state.Trunk == nil then
        SetStateInTrunk(netId, true, entity)
      end
    end
  end
end

function GetOutTrunk(entity, netId)
  if DoesEntityExist(entity) then
    if NetworkDoesNetworkIdExist(netId) then
      SetStateInTrunk(netId, nil, entity)
    end
  end
end

function SetStateInTrunk(serverNetId, inTrunkState, vehicleEntity)
  local camExists = CameraTrunkId ~= nil and DoesCamExist(CameraTrunkId)
  if not camExists then
    CameraTrunkId = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    TriggerEvent("npk-trunks:isUsingCamera", true)
    SetCamActive(CameraTrunkId, true)
    RenderScriptCams(true, true, 1000, true, true)
  end

  local playerPed = PlayerPedId()
  TriggerServerEvent("npk-trunks:inTrunk", serverNetId, inTrunkState)
  InTrunk = inTrunkState
  TrunkVehicle = vehicleEntity

  if inTrunkState then
    LocalPlayer.state:set("InTrunk", serverNetId, true)
  else
    LocalPlayer.state:set("InTrunk", nil, true)
  end

  local offsetEntry = Offsets[GetEntityModel(vehicleEntity)]
  if inTrunkState then
    if offsetEntry then
      SetPedProofInTrunk(playerPed, true)
      SetPedCanRagdoll(playerPed, false)
      SetupCameraTrunk(playerPed, vehicleEntity)
      AttachEntityToEntity(playerPed, vehicleEntity, 0,
        offsetEntry.o.x, offsetEntry.o.y, offsetEntry.o.z,
        offsetEntry.r.x, offsetEntry.r.y, offsetEntry.r.z,
        true, true, false, true, 1, true)
      PlayTrunkAnim()
    end
  else
    DetachPed()
    if DoesEntityExist(vehicleEntity) then
      SetPedProofInTrunk(playerPed, false)
      SetPedCanRagdoll(playerPed, true)
      local minDim, maxDim = GetModelDimensions(GetEntityModel(vehicleEntity))
      local offsetCoords = GetOffsetFromEntityInWorldCoords(vehicleEntity, 0.0, minDim.y - 1.0, 0.1)
      SetEntityCoords(playerPed, offsetCoords.x, offsetCoords.y, offsetCoords.z, false, false, false, false)
      PlaceObjectOnGroundProperly(playerPed)
    end
    DisableCameraTrunk()
    TrunkVehicle = 0
  end
end

local function NormalizeAngle(angle)
  angle = angle % 360.0
  if angle >= 180.0 then angle = angle - 360.0 end
  return angle
end

local function GetYawBehindVehicle(vehicle)
  return NormalizeAngle(180.0 - GetEntityHeading(vehicle))
end

local function GetCameraCollision(from, to, vehicle)
  local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 1, vehicle, 4)
  local _, hit, hitCoords = GetShapeTestResult(ray)
  if hit ~= 1 and hit ~= true then return to end

  local diff = hitCoords - from
  local dist = #diff
  if dist < 0.01 then return to end
  return from + diff / dist * math.max(dist - 0.2, 0.1)
end

function SetupCameraTrunk(pedEntity, optionalVehicle)
  if CameraTrunkId == nil or not DoesCamExist(CameraTrunkId) then
    CameraTrunkId = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    TriggerEvent("npk-trunks:isUsingCamera", true)
    SetCamActive(CameraTrunkId, true)
    RenderScriptCams(true, true, 1000, true, true)
  end

  local vehicle = optionalVehicle or TrunkVehicle
  local playerPed = PlayerPedId()
  local camDistance = Config.Camera.DistanceFromCar
  if pedEntity == playerPed then
    camDistance = 2.0
  end
  local freeSpeed = Config.Camera.FreeCameraSpeed
  local stationary = Config.Camera.Stationary
  local minDim, maxDim = GetModelDimensions(GetEntityModel(vehicle))
  if not stationary then
    camDistance = camDistance + maxDim.y
  end

  Citizen.CreateThreadNow(function()
    local curPitch = Config.Camera.StartPitch or 0.0
    local curYaw = GetYawBehindVehicle(vehicle)
    local lastVehHeading = GetEntityHeading(vehicle)

    while true do
      if CameraTrunkId == nil then break end
      local targetCoords = GetEntityCoords(pedEntity)
      if stationary then
        local pos = GetOffsetFromEntityInWorldCoords(vehicle, 0.0, minDim.y - camDistance, maxDim.z + Config.Camera.StationaryHeight)
        SetCamCoord(CameraTrunkId, pos.x, pos.y, pos.z)
        PointCamAtCoord(CameraTrunkId, targetCoords.x, targetCoords.y, targetCoords.z)
      else
        local lookX = GetDisabledControlNormal(0, 1)
        local lookY = GetDisabledControlNormal(0, 2)
        local rotation = GetEntityRotation(vehicle, 2)
        local frameMulLocal = freeSpeed * GetFrameTime()

        if DoesEntityExist(vehicle) then
          local vehHeading = GetEntityHeading(vehicle)
          local headingDelta = NormalizeAngle(vehHeading - lastVehHeading)
          curYaw = curYaw - headingDelta
          lastVehHeading = vehHeading
        end

        if not IsNuiFocused() then
          curYaw = curYaw + (lookX * frameMulLocal)
          curPitch = curPitch + (lookY * frameMulLocal)
        end
        curPitch = math.max(-10.0, math.min(35.0, curPitch))
        curYaw = NormalizeAngle(curYaw)
        if rotation.x < 0 then
          curPitch = math.max(math.abs(rotation.x) + 5.0, math.min(35.0, curPitch))
        end

        local xPos = targetCoords.x + math.sin(math.rad(curYaw)) * camDistance
        local yPos = targetCoords.y + math.cos(math.rad(curYaw)) * camDistance
        local zPos = targetCoords.z + math.sin(math.rad(curPitch)) * camDistance
        local camCoords = GetCameraCollision(targetCoords, vec3(xPos, yPos, zPos), vehicle)
        SetCamCoord(CameraTrunkId, camCoords.x, camCoords.y, camCoords.z)
        PointCamAtCoord(CameraTrunkId, targetCoords.x, targetCoords.y, targetCoords.z)
      end
      Citizen.Wait(0)
    end
  end)
end

function DisableCameraTrunk()
  RenderScriptCams(false, true, 1000, true, false)
  DestroyCam(CameraTrunkId, false)
  CameraTrunkId = nil
  TriggerEvent("npk-trunks:isUsingCamera", false)
end

function DetachPed()
  local ped = PlayerPedId()
  ClearPedTasks(ped)
  DetachEntity(ped, false, false)
end

function RequestAnimDict2(dict)
  if not HasAnimDictLoaded(dict) then
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
      Citizen.Wait(0)
    end
  end
end

function SendNUIAppAction(action, payload)
  SendNUIMessage({
    event = "sendAppEvent",
    app = "os",
    action = action,
    payload = payload
  })
end

function PlayTrunkAnim()
  local ped = PlayerPedId()
  ClearPedTasks(ped)
  RequestAnimDict2("fin_ext_p1-7")
  Bridge.Anim.Play({ ped = ped, dict = "fin_ext_p1-7", name = "cs_devin_dual-7", blendOut = 8.0, flag = 2, playbackRate = 999.0 })
end

local runningStateHandler = false
AddStateBagChangeHandler("InTrunk", string.format("player:%s", MyServerId), function(bagName, keyName, value, _old, replicated)
  if value ~= nil then
    if not runningStateHandler then
      runningStateHandler = true
      Citizen.CreateThreadNow(function()
        local ped = PlayerPedId()
        local counter = 0
        while true do
          if not InTrunk then break end
          counter = counter + 1
          if not IsEntityPlayingAnim(ped, "fin_ext_p1-7", "cs_devin_dual-7", 3) then
            PlayTrunkAnim()
            Citizen.Wait(100)
          end
          DisableAllControlActions2()
          for i = 1, #Config.EnabledKeysWhileInTrunk do
            EnableControlAction(0, Config.EnabledKeysWhileInTrunk[i], true)
          end
          if counter > 120 then
            counter = 0
            if DoesEntityExist(TrunkVehicle) then
              local pcoords = GetEntityCoords(ped)
              local vcoords = GetEntityCoords(TrunkVehicle)
              local diff = pcoords - vcoords
              if #diff > 30.0 then
                SetStateInTrunk(LocalPlayer.state.InTrunk, nil, TrunkVehicle)
                break
              end
              if IsEntityDead(TrunkVehicle) then
                SetStateInTrunk(LocalPlayer.state.InTrunk, nil, TrunkVehicle)
                break
              end
              if GetEntitySubmergedLevel(TrunkVehicle) > 0.9 then
                SetStateInTrunk(LocalPlayer.state.InTrunk, nil, TrunkVehicle)
                break
              end
            else
              SetStateInTrunk(LocalPlayer.state.InTrunk, nil, TrunkVehicle)
            end
          end
          Citizen.Wait(0)
        end
        runningStateHandler = false
      end)
    end
  end
end)

AddEventHandler("onResourceStop", function(resource)
  if resource ~= GetCurrentResourceName() then return end
  if not InTrunk then return end

  local ped = PlayerPedId()
  InTrunk = nil
  LocalPlayer.state:set("InTrunk", nil, true)
  DetachPed()
  SetPedProofInTrunk(ped, false)
  SetPedCanRagdoll(ped, true)
  if CameraTrunkId ~= nil and DoesCamExist(CameraTrunkId) then
    DisableCameraTrunk()
  end
  PlaceObjectOnGroundProperly(ped)
end)

if Config.DevMode then
  RegisterCommand("trunk_create", function()
      if not Bridge.Callback.await("npk-trunks:isAdmin") then return end
    local ped = PlayerPedId()
    local vehicle = GetClosestVehicle_T(false)
    TriggerEvent("npk-trunks:inEditor", true)
    SendNUIAppAction("setKeysVisible", true)

    local keysList = {}
    local keysPos = {}
    keysPos[1] = Config.OffsetEditorKeys.Position.Forward[2]
    keysPos[2] = Config.OffsetEditorKeys.Position.Backward[2]
    keysPos[3] = Config.OffsetEditorKeys.Position.Left[2]
    keysPos[4] = Config.OffsetEditorKeys.Position.Right[2]
    keysPos[5] = Config.OffsetEditorKeys.Position.Up[2]
    keysPos[6] = Config.OffsetEditorKeys.Position.Down[2]
    keysList[1] = { keys = keysPos, label = locale('editor.position') }

    local keysRot = {}
    keysRot[1] = Config.OffsetEditorKeys.Rotation.XAxis.Plus[2]
    keysRot[2] = Config.OffsetEditorKeys.Rotation.XAxis.Minus[2]
    keysRot[3] = Config.OffsetEditorKeys.Rotation.YAxis.Plus[2]
    keysRot[4] = Config.OffsetEditorKeys.Rotation.YAxis.Minus[2]
    keysRot[5] = Config.OffsetEditorKeys.Rotation.ZAxis.Plus[2]
    keysRot[6] = Config.OffsetEditorKeys.Rotation.ZAxis.Minus[2]
    keysList[2] = { keys = keysRot, label = locale('editor.rotation') }

    local keysOpen = {}
    keysOpen[1] = Config.OffsetEditorKeys.OpenAllVehicleDoors[2]
    keysList[3] = { keys = keysOpen, label = locale('editor.doors') }

    local keysConfirm = {}
    keysConfirm[1] = Config.OffsetEditorKeys.Confirm[2]
    keysList[4] = { keys = keysConfirm, label = locale('editor.confirm') }

    local keysCancel = {}
    keysCancel[1] = Config.OffsetEditorKeys.Cancel[2]
    keysList[5] = { keys = keysCancel, label = locale('editor.cancel') }

    SendNUIAppAction("setKeys", keysList)

    SetupCameraTrunk(ped, vehicle)
    RequestAnimDict2("fin_ext_p1-7")
    Bridge.Anim.Play({ ped = ped, dict = "fin_ext_p1-7", name = "cs_devin_dual-7", blendOut = 8.0, flag = 2, playbackRate = 999.0 })

    local minDim, maxDim = GetModelDimensions(GetEntityModel(vehicle))
    AttachEntityToEntity(ped, vehicle, 0, 0.0, maxDim.y - 0.3, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)

    local changed = false
    local save = false
    local posX = 0.0
    local posY = maxDim.y - 0.3
    local posZ = 0.0
    local rotX = 0.0
    local rotY = 0.0
    local rotZ = 0.0
    local doorsOpen = false
    DisableIdleCamera(false)

    while true do
      changed = false
      DisableAllControlActions2()
      EnableControlAction(1, 270, true)
      EnableControlAction(1, 271, true)
      EnableControlAction(1, 272, true)
      EnableControlAction(1, 273, true)
      EnableControlAction(1, 1, true)
      EnableControlAction(1, 2, true)
      EnableControlAction(1, 3, true)
      EnableControlAction(1, 4, true)
      EnableControlAction(1, 5, true)
      EnableControlAction(1, 6, true)

      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Position.Right[1]) then posY = posY + 0.005; changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Position.Left[1]) then posY = posY - 0.005; changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Position.Forward[1]) then posX = posX + 0.005; changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Position.Backward[1]) then posX = posX - 0.005; changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Position.Up[1]) then rotX = rotX + 0.005; changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Position.Down[1]) then rotX = rotX - 0.005; changed = true end

      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Rotation.XAxis.Plus[1]) then rotY = rotY + 0.5; if rotY > 180.0 then rotY = 0.0 end changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Rotation.XAxis.Minus[1]) then rotY = rotY - 0.5; if rotY < -180.0 then rotY = 0.0 end changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Rotation.YAxis.Plus[1]) then rotZ = rotZ + 0.5; if rotZ > 180.0 then rotZ = 0.0 end changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Rotation.YAxis.Minus[1]) then rotZ = rotZ - 0.5; if rotZ < -180.0 then rotZ = 0.0 end changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Rotation.ZAxis.Plus[1]) then rotX = rotX + 0.5; if rotX > 180.0 then rotX = 0.0 end changed = true end
      if IsDisabledControlPressed(0, Config.OffsetEditorKeys.Rotation.ZAxis.Minus[1]) then rotX = rotX - 0.5; if rotX < -180.0 then rotX = 0.0 end changed = true end

      if IsDisabledControlJustPressed(0, Config.OffsetEditorKeys.Confirm[1]) then
        save = true
        break
      end
      if IsDisabledControlJustPressed(0, Config.OffsetEditorKeys.Cancel[1]) then
        save = false
        break
      end
      if IsDisabledControlJustPressed(0, Config.OffsetEditorKeys.OpenAllVehicleDoors[1]) then
        if not doorsOpen then
          doorsOpen = true
          for i = 0, 5 do SetVehicleDoorOpen(vehicle, i, false, false) end
        else
          doorsOpen = false
          for i = 0, 5 do SetVehicleDoorShut(vehicle, i, false) end
        end
      end

      if changed then
        AttachEntityToEntity(ped, vehicle, 0, posY, posX, rotX, rotY, rotZ, rotX, true, true, false, true, 1, true)
        Bridge.Anim.Play({ ped = ped, dict = "fin_ext_p1-7", name = "cs_devin_dual-7", blendOut = 8.0, flag = 2, playbackRate = 999.0 })
      end

      Citizen.Wait(0)
    end

    if doorsOpen then
      for i = 0, 5 do SetVehicleDoorShut(vehicle, i, false) end
    end

    Citizen.CreateThreadNow(function()
      for i = 1, 40 do
        DisableControlAction(0, 177, true)
        DisableControlAction(0, 200, true)
        DisableControlAction(0, 202, true)
        DisableControlAction(0, 322, true)
        Citizen.Wait(0)
      end
    end)

    if save then
      TriggerServerEvent("npk-trunks:saveConfig",
        GetEntityModel(vehicle),
        vec3(posY, posX, rotX),
        vec3(rotY, rotZ, rotX),
        GetAllVehicleModels())
    end

    DisableCameraTrunk()
    DetachEntity(ped, false, false)
    ClearPedTasks(ped)
    local finalCoords = GetOffsetFromEntityInWorldCoords(vehicle, 0.0, maxDim.y - 1.0, 0.1)
    SetEntityCoords(ped, finalCoords.x, finalCoords.y, finalCoords.z, false, false, false, false)
    PlaceObjectOnGroundProperly(ped)
    SendNUIAppAction("setKeysVisible", false)
    TriggerEvent("npk-trunks:inEditor", false)
  end, false)
end
