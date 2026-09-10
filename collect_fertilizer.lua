local RSGCore = exports['rsg-core']:GetCoreObject()
lib.locale()

---------------------------------------------
-- Target for gathering excrements poops
---------------------------------------------
CreateThread(function()
    exports['rsg-target']:AddTargetModel(Config.ExcrementProps, {
        options = {
            {
                type = 'client',
                event = 'rsg-farming:client:collectexcrement',
                icon = 'far fa-poop',
                label = locale('gathering_excrement_target'),
                distance = 2,
                canInteract = function(entity)
                    return IsEntityVisible(entity) and not LocalPlayer.state.inv_busy
                end
            }
        }
    })
end)

---------------------------------------------
-- gathering excrement
---------------------------------------------
RegisterNetEvent('rsg-farming:client:collectexcrement', function(data)
    local ped = PlayerPedId()
    local excrement = data.entity               -- Get the specific prop from the target

    -- Check for Shovel
    local hasShovel = RSGCore.Functions.HasItem(Config.Items.Shovel, 1)
    if not hasShovel then
        TriggerEvent('rsg-farming:Notify', locale('error'), locale('need_shovel_collect_excrement'), 2500)
        return
    end

    TriggerEvent('rsg-farming:Notify', locale('success'), locale('collecting_excrement'), 3000)
    ClearPedTasks(ped)

    -- Shovel Preparation
    local shovelModel = `p_shovel02x`
    RequestModel(shovelModel)
    while not HasModelLoaded(shovelModel) do
        Wait(1)
    end

    local boneIndex = GetEntityBoneIndexByName(ped, "SKEL_R_Hand")
    local shovelObject = CreateObject(shovelModel, GetEntityCoords(ped), true, true, true)
    AttachEntityToEntity(shovelObject, ped, boneIndex, 0.0, -0.19, -0.089, 274.1899, 483.89, 378.40, true, true, false, true, 1, true)

    -- Animation
    local animDict = "amb_work@world_human_gravedig@working@male_b@base"
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Wait(100)
    end
    
    TaskPlayAnim(ped, animDict, "base", 3.0, 3.0, -1, 1, 0, false, false, false)

    -- Progress Bar
    LocalPlayer.state:set('inv_busy', true, true)
    local finished = lib.progressBar({
        duration = Config.CollectPooTime or 3000,
        label = locale('gathering_excrement'),
        useWhileDead = false,
        canCancel = false,
        disable = {
            move = true,
            mouse = true,
            combat = true
        }
    })

    -- Completion & Cleanup
    ClearPedTasks(ped)
    DeleteObject(shovelObject)
    SetModelAsNoLongerNeeded(shovelModel)
    LocalPlayer.state:set('inv_busy', false, true)

    if finished and excrement and DoesEntityExist(excrement) then

        -- Temporary Disappearance 
        SetEntityVisible(excrement, false, false)
        SetEntityCollision(excrement, false, false)

        -- Server Reward
        TriggerServerEvent('rsg-farming:server:collectExcrement')
        TriggerEvent('rsg-farming:Notify', locale('finished'), locale('collected_excrement_done'), 3500)

        -- Respawn Timer
        CreateThread(function()
            local respawnTime = Config.RespawnTime or 600000 -- 10 minutes default
            Wait(respawnTime)
            if DoesEntityExist(excrement) then
                SetEntityVisible(excrement, true, false)
                SetEntityCollision(excrement, true, false)
            end
        end)
    end
end)
