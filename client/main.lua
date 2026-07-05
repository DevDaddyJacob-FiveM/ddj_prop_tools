Props = nil
local LoadedModels = {}

function unloadModel(model)
    -- Get the hash for the model
    local modelHash = type(model) == "string" and getHash(model) or model

    -- Release the model
    SetModelAsNoLongerNeeded(modelHash)
    logger:debug("Releasing model for hash '%s'", modelHash)

    -- Update the script loaded model storage
    LoadedModels[modelHash] = nil
end

function loadModel(model, timeout)
    if timeout or timeout == nil then
        if type(timeout) ~= "number" then
            timeout = 2500
        end
    end

    -- Get the hash for the model
    local modelHash = type(model) == "string" and getHash(model) or model
    
    -- Check if the model is valid
    if not isModelHashValid(modelHash) then
        return false, modelHash
    end

    -- Check if the model is loaded
    if HasModelLoaded(modelHash) then
        return true, modelHash
    end

    -- Try to requets the model
    RequestModel(modelHash)

    -- Wait for it to load
    local start = GetGameTimer()
    local hasLoaded = HasModelLoaded(modelHash)

    while not hasLoaded do
        Citizen.Wait(0)

        local elapsed = GetGameTimer() - start

        if (GetGameTimer() - start) > timeout then
            return false, modelHash
        end

        hasLoaded = HasModelLoaded(modelHash)
    end

    -- Store the script loaded model
    if hasLoaded == 1 then
        LoadedModels[modelHash] = true
    end

    return hasLoaded == 1, modelHash
end

function updatePropListAsync()
    local awaitable = promise.new()

    logger:info("Fetching the prop list from the server")
    rpc.invoke("DevJacob:PropTools:Server:GetProps", function(props)
        awaitable:resolve(props)
    end, vehNetId)

    local serverProps = Citizen.Await(awaitable)
    if nil == serverProps then
        logger:warning("Failed to fetch props from server!")
        return
    end

    Props = serverProps
    logger:info("Fetched x%d props from the server", #Props)
end

AddEventHandler("onResourceStop", function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end

    if Gizmo.activeGizmo ~= nil then
        Gizmo.from(Gizmo.activeGizmo):destroy()
    end

    for hash, _ in pairs(LoadedModels) do
        unloadModel(hash)
    end
end)

-- Initialization
Citizen.CreateThread(function()
    -- Fetch the prop list
    updatePropListAsync()
end)


RegisterCommand("proptools", function()
    MenuController:toggle()
end)