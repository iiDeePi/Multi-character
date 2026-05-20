local previewCam         = nil
local selectionActive    = false
local activeSelection    = nil
local activeCharSlot     = nil
local activeCharSlotIdx  = 1
local sceneProps         = {}
local slotPeds           = {}

local scenePropsData = {
    { model = `prop_beach_fire`,      coords = vec3(-678.00,  -398.82,  62.65),  heading = 0.0 },
    { model = `prop_skid_sleepbag_1`, coords = vec3(-676.956, -397.703, 62.65),  heading = 310.032 },
    { model = `prop_hobo_seat_01`,    coords = vec3(-678.90, -400.20, 62.65), heading = 330.0 },
    { model = `prop_ld_jerrycan_01`, coords = vec3(-676.10, -399.20, 63.0),  heading = 170.0 },
    { model = `prop_oilcan_02a`, coords = vec3(-676.50, -397.10, 62.60),  heading = 80.0 },
}


local function spawnSceneProps()
    CreateThread(function()
        RequestCollisionAtCoord(scenePropsData[1].coords.x, scenePropsData[1].coords.y, scenePropsData[1].coords.z)
        local timeout = 0
        while not HasCollisionLoadedAroundEntity(cache.ped) and timeout < 50 do
            Wait(100); timeout = timeout + 1
        end
        for _, p in ipairs(scenePropsData) do
            lib.requestModel(p.model, 10000)
            local obj = CreateObject(p.model, p.coords.x, p.coords.y, p.coords.z, false, false, false)
            if DoesEntityExist(obj) then
                SetEntityCoords(obj, p.coords.x, p.coords.y, p.coords.z, false, false, false, false)
                SetEntityHeading(obj, p.heading)
                FreezeEntityPosition(obj, true)
                sceneProps[#sceneProps + 1] = obj
            end
            SetModelAsNoLongerNeeded(p.model)
        end
    end)
end

local function deleteSceneProps()
    for _, obj in ipairs(sceneProps) do
        if DoesEntityExist(obj) then DeleteObject(obj) end
    end
    sceneProps = {}
end

local ghostPedModels = {
    `a_m_m_bevhills_01`,
    `a_m_m_bevhills_02`,
    `a_m_m_farmer_01`,
    `a_m_m_hillbilly_01`,
    `a_m_m_skater_01`,
    `a_m_m_soucent_01`,
    `a_m_m_tourist_01`,
    `a_m_y_beach_01`,
    `a_m_y_beachvesp_01`,
    `a_m_y_busker_01`,
    `a_m_y_hipster_01`,
    `a_m_y_hipster_02`,
    `a_m_y_runner_01`,
    `a_m_y_skater_01`,
    `a_m_y_soucent_01`,
    `a_m_y_soucent_02`,
    `a_m_y_tourist_01`,
    `a_m_m_mexcntry_01`,
    `a_m_m_skidrow_01`,
    `a_m_y_genstreet_01`,
    `a_m_y_genstreet_02`,
}

local function isFilledCharacter(c)
    return c and c.citizenid and c.charinfo
end

local function normalizeMugshotBase64(b64)
    if type(b64) ~= 'string' or #b64 < 32 then return nil end
    if b64:find('^data:') then return b64 end
    return 'data:image/png;base64,' .. b64
end

local function mugshotFromCharacter(c)
    if not c or type(c.metadata) ~= 'table' then return nil end
    local meta = c.metadata
    local v = meta.MugShotBase64 or meta.mugShotBase64 or meta.mugshot or meta.mugShot
    return normalizeMugshotBase64(v)
end

local function getMugShotFromPed(ped)
    if not Config.UseMugShotBase64 then return nil end
    if GetResourceState('MugShotBase64') ~= 'started' then return nil end
    if not ped or not DoesEntityExist(ped) then return nil end
    local ok, b64 = pcall(function()
        return exports['MugShotBase64']:GetMugShotBase64(ped, true)
    end)
    if not ok or not b64 or b64 == '' then
        ok, b64 = pcall(function()
            return exports['MugShotBase64']:GetMugShotBase64(ped)
        end)
    end
    if ok then return normalizeMugshotBase64(b64) end
    return nil
end

local function applyAppearanceToPed(ped, clothing)
    if not ped or not DoesEntityExist(ped) or not clothing then return end
    local ok, decoded = pcall(json.decode, type(clothing) == 'string' and clothing or '')
    local app = type(clothing) == 'table' and clothing or (ok and decoded or nil)
    if app then
        pcall(function() exports['illenium-appearance']:setPedAppearance(ped, app) end)
    end
end

local function captureMugshotForCitizenId(citizenId)
    if not Config.UseMugShotBase64 or not citizenId then return nil end
    if GetResourceState('MugShotBase64') ~= 'started' then return nil end

    local clothing, model = lib.callback.await('qbx_core:server:getPreviewPedData', false, citizenId)
    if not model then return nil end

    lib.requestModel(model, 30000)
    local ped = CreatePed(4, model, 0.0, 0.0, -200.0, 0.0, false, false)
    if not DoesEntityExist(ped) then
        SetModelAsNoLongerNeeded(model)
        return nil
    end

    SetEntityAlpha(ped, 255, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    applyAppearanceToPed(ped, clothing)
    Wait(250)

    local mug = getMugShotFromPed(ped)
    DeleteEntity(ped)
    SetModelAsNoLongerNeeded(model)
    return mug
end

local function resolveCharacterMugshot(c, slotIndex)
    local stored = mugshotFromCharacter(c)
    if stored then return stored end
    if not c or not c.citizenid then return nil end

    if slotIndex == activeCharSlotIdx and cache.ped and DoesEntityExist(cache.ped) then
        local mug = getMugShotFromPed(cache.ped)
        if mug then return mug end
    end

    return captureMugshotForCitizenId(c.citizenid)
end

local function playSlotAnimationOnPed(ped, anim)
    if not ped or not DoesEntityExist(ped) then return end
    if not anim or not anim.Dictionary or not anim.Anim then return end
    local dict = anim.Dictionary
    lib.requestAnimDict(dict)
    if anim.isAdvanced and anim.Pos and anim.Rot then
        TaskPlayAnimAdvanced(
            ped, dict, anim.Anim,
            anim.Pos.x, anim.Pos.y, anim.Pos.z,
            anim.Rot.x, anim.Rot.y, anim.Rot.z,
            8.0, -8.0, -1,
            anim.Flag or 1,
            0, 0, 0
        )
    else
        TaskPlayAnim(ped, dict, anim.Anim, 8.0, -8.0, -1, anim.Flag or 1, 0, false, false, false)
    end
    RemoveAnimDict(dict)
end

local function spawnCharacterSlotPed(citizenId, slot)
    if not citizenId or not slot then return nil end
    local clothing, model = lib.callback.await("qbx_core:server:getPreviewPedData", false, citizenId)
    if not model then return nil end

    lib.requestModel(model, 30000)
    local loc = slot.Location
    local ped = CreatePed(4, model, loc.x, loc.y, loc.z, loc.w, false, false)
    if not DoesEntityExist(ped) then
        SetModelAsNoLongerNeeded(model)
        return nil
    end

    SetEntityCoords(ped, loc.x, loc.y, loc.z, false, false, false, false)
    SetEntityHeading(ped, loc.w)
    SetModelAsNoLongerNeeded(model)

    if clothing then
        local ok, decoded = pcall(json.decode, type(clothing) == "string" and clothing or "")
        local app = type(clothing) == "table" and clothing or (ok and decoded or nil)
        if app then
            pcall(function() exports["illenium-appearance"]:setPedAppearance(ped, app) end)
        end
    end

    SetEntityAlpha(ped, 255, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    playSlotAnimationOnPed(ped, slot.Animation)
    return ped
end

local function spawnGhostPedAtSlot(slot, model)
    if not slot or not model then return nil end
    lib.requestModel(model, 10000)
    local loc = slot.Location
    local ped = CreatePed(4, model, loc.x, loc.y, loc.z, loc.w, false, false)
    if not DoesEntityExist(ped) then
        SetModelAsNoLongerNeeded(model)
        return nil
    end

    SetEntityCoords(ped, loc.x, loc.y, loc.z, false, false, false, false)
    SetEntityHeading(ped, loc.w)
    SetModelAsNoLongerNeeded(model)
    SetEntityAlpha(ped, 90, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    playSlotAnimationOnPed(ped, slot.Animation)
    return ped
end

local function spawnSlotPeds(characters, amount)
    CreateThread(function()
        local charSlots = activeSelection and activeSelection.Characters
        if not charSlots then return end

        local pool = {}
        for _, m in ipairs(ghostPedModels) do pool[#pool + 1] = m end
        for i = #pool, 2, -1 do
            local j = math.random(1, i)
            pool[i], pool[j] = pool[j], pool[i]
        end

        local poolIdx = 1
        for i = 1, math.min(amount, #charSlots) do
            if i ~= activeCharSlotIdx then
                local slot = charSlots[i]
                local c = characters[i]
                local ped

                if isFilledCharacter(c) then
                    ped = spawnCharacterSlotPed(c.citizenid, slot)
                else
                    local model = pool[poolIdx] or pool[1]
                    poolIdx = poolIdx + 1
                    ped = spawnGhostPedAtSlot(slot, model)
                end

                if ped then slotPeds[#slotPeds + 1] = ped end
            end
        end
    end)
end

local function deleteSlotPeds()
    for _, ped in ipairs(slotPeds) do
        if DoesEntityExist(ped) then DeleteEntity(ped) end
    end
    slotPeds = {}
end

local function refreshSlotPeds(characters, amount)
    deleteSlotPeds()
    spawnSlotPeds(characters, amount)
end

local function nuiMessage(event, payload)
    SendNUIMessage({ event = event, payload = payload })
end

local function isLeap(y)  return (y%4==0 and y%100~=0) or y%400==0 end
local function daysInMonth(y,m)
    if m==2 then return isLeap(y) and 29 or 28 end
    if m==4 or m==6 or m==9 or m==11 then return 30 end
    return 31
end
local function formatUnixUtc(utc)
    if not utc or type(utc)~="number" or utc<0 then return "-" end
    local t=math.floor(utc)
    local sec=t%60; t=(t-sec)/60
    local min=t%60; t=(t-min)/60
    local hr=t%24;  local days=(t-hr)/24
    local y,m,d=1970,1,1
    for _=1,days do
        d=d+1
        if d>daysInMonth(y,m) then d=1; m=m+1
            if m>12 then m=1; y=y+1 end
        end
    end
    return string.format("%04d-%02d-%02d %02d:%02d",y,m,d,hr,min)
end

local function capString(s)
    if not s then return "" end
    return s:gsub("(%w)([%w']*)", function(f,r) return f:upper()..r:lower() end)
end
local function checkField(s)
    if not s or s=="" then return false end
    local n=0; for _ in s:gmatch("%S+") do n=n+1 end
    return n<=5
end

local function setDefaultPed()
    local model=`mp_m_freemode_01`
    lib.requestModel(model, 30000)
    SetPlayerModel(cache.playerId, model)
    SetModelAsNoLongerNeeded(model)
end

local function applyPreviewPed(citizenId)
    if not citizenId then setDefaultPed(); return end
    local clothing, model = lib.callback.await("qbx_core:server:getPreviewPedData", false, citizenId)
    if model and clothing then
        lib.requestModel(model, 30000)
        SetPlayerModel(cache.playerId, model)
        local ok, decoded = pcall(json.decode, type(clothing)=="string" and clothing or "")
        local app = type(clothing)=="table" and clothing or (ok and decoded or nil)
        if app then
            pcall(function() exports["illenium-appearance"]:setPedAppearance(PlayerPedId(), app) end)
        end
        SetModelAsNoLongerNeeded(model)
    else
        setDefaultPed()
    end
end

local function playSlotAnimation(anim)
    playSlotAnimationOnPed(cache.ped, anim)
end

local function setupPreviewCam()
    DoScreenFadeIn(1000)
    FreezeEntityPosition(cache.ped, false)

    local camData = activeSelection.Cameras[1]
    local loc, rot, fov = camData.Location, camData.Rotation, camData.Fov or 50.0

    previewCam = CreateCamWithParams(
        "DEFAULT_SCRIPTED_CAMERA",
        loc.x, loc.y, loc.z,
        rot.x, rot.y, rot.z,
        fov, false, 0
    )
    SetCamActive(previewCam, true)
    RenderScriptCams(true, false, 1, true, true)
end

local function destroyPreviewCam()
    if not previewCam then return end
    SetTimecycleModifier("default")
    SetCamActive(previewCam, false)
    DestroyCam(previewCam, true)
    RenderScriptCams(false, false, 1, true, true)
    FreezeEntityPosition(cache.ped, false)
    DisplayRadar(true)
    previewCam = nil
end

local function doSpawn(loc)
    destroyPreviewCam()
    ClearPedTasks(cache.ped)
    pcall(function()
        exports.spawnmanager:spawnPlayer({ x=loc.x, y=loc.y, z=loc.z, heading=loc.h })
    end)
    TriggerServerEvent("QBCore:Server:OnPlayerLoaded")
    TriggerEvent("QBCore:Client:OnPlayerLoaded")
    TriggerServerEvent("qb-houses:server:SetInsideMeta", 0, false)
    TriggerServerEvent("qb-apartments:server:SetInsideMeta", 0, 0, false)
end

local function spawnNewCharacter()
    DoScreenFadeOut(500)
    while not IsScreenFadedOut() do Wait(0) end
    doSpawn(Config.NewSpawn.location)
    while not IsScreenFadedIn() do Wait(0) end
    TriggerEvent("qb-clothes:client:CreateFirstCharacter")
end

local function spawnLastLocation()
    DoScreenFadeOut(500)
    while not IsScreenFadedOut() do Wait(0) end

    local playerData = nil
    pcall(function() playerData = exports.qbx_core:GetPlayerData() end)

    local pos = (playerData and playerData.position)
             or (QBX and QBX.PlayerData and QBX.PlayerData.position)

    if pos and pos.x and pos.x ~= 0.0 then
        doSpawn({ x = pos.x, y = pos.y, z = pos.z, h = pos.w or 0.0 })
    else
        doSpawn(Config.DefaultSpawns[1].location)
    end

    while not IsScreenFadedIn() do Wait(0) end
end

local function buildRows(characters, amount)
    local rows = {}
    for i = 1, amount do
        local c = characters[i]
        if c and c.citizenid and c.charinfo then
            local ts = c.lastLoggedOut
            rows[i] = {
                id         = c.citizenid,
                firstName  = c.charinfo.firstname,
                lastName   = c.charinfo.lastname,
                lastPlayed = (ts and type(ts)=="number" and ts>0) and formatUnixUtc(ts) or "-",
                empty      = false,
                slot       = i,
                mugshot    = resolveCharacterMugshot(c, i),
            }
        else
            rows[i] = { empty=true, slot=i }
        end
    end
    return rows
end

local cachedNationalities = nil

local function loadNationalities()
    if cachedNationalities then return cachedNationalities end
    local file = LoadResourceFile('qbx_core', 'data/nationalities.lua')
    if file then
        local chunk = load(file, '@qbx_core/data/nationalities.lua')
        if chunk then
            local ok, list = pcall(chunk)
            if ok and type(list) == 'table' then
                cachedNationalities = list
                return list
            end
        end
    end
    cachedNationalities = { 'American', 'British', 'Canadian', 'Mexican', 'German', 'French' }
    return cachedNationalities
end

local function setUi(open)
    SetNuiFocus(open, open)
    SetNuiFocusKeepInput(false)
    if open then
        nuiMessage("ui:open", { nationalities = loadNationalities() })
    else
        nuiMessage("ui:close", nil)
    end
end

local function buildRegistrationFromNui(data, slot)
    local firstName   = data and (data.firstName or data.firstname) or ""
    local lastName    = data and (data.lastName  or data.lastname)  or ""
    local nationality = data and (data.nationality or data.country) or ""
    local genderStr   = data and (data.gender or "") or ""
    local birthdate   = data and (data.birthdate or data.birthDate) or ""

    if firstName == "" or lastName == "" or nationality == "" or genderStr == "" or birthdate == "" then
        return nil
    end
    if not checkField(firstName) or not checkField(lastName) or not checkField(nationality) then
        return nil
    end

    local gender = 0
    if genderStr == "Female" or genderStr == "female" or tonumber(genderStr) == 1 then
        gender = 1
    end

    return {
        firstname   = capString(firstName),
        lastname    = capString(lastName),
        nationality = capString(nationality),
        gender      = gender,
        birthdate   = birthdate,
        cid         = slot,
    }
end

local function pushCharacterList()
    if GetResourceState("qbx_core") ~= "started" then
        nuiMessage("ui:setCharacters", { characters={}, nationalities=loadNationalities() }); return
    end
    lib.callback("qbx_core:server:getCharacters", false, function(chars, amount)
        nuiMessage("ui:setCharacters", {
            characters    = buildRows(chars or {}, amount or 0),
            nationalities = loadNationalities(),
        })
    end)
end

local function runRegistrationDialog(prefillFirst, prefillLast, slot)
    local d = lib.inputDialog("Character registration", {
        { type="input",  required=true, label="First name",  default=prefillFirst or "" },
        { type="input",  required=true, label="Last name",   default=prefillLast  or "" },
        { type="input",  required=true, label="Nationality", default="American" },
        { type="select", required=true, label="Gender",
          options={{ value="Male" },{ value="Female" }} },
        { type="date",   required=true, label="Birth date",
          format="YYYY-MM-DD", returnString=true,
          min="1900-01-01", max="2006-12-31", default="2000-01-01" },
    })
    if not d then return nil end
    for i=1,3 do
        if not checkField(d[i]) then
            lib.notify({ title="Character", description="Invalid input.", type="error" })
            return nil
        end
    end
    return {
        firstname   = capString(d[1]),
        lastname    = capString(d[2]),
        nationality = capString(d[3]),
        gender      = d[4]=="Male" and 0 or 1,
        birthdate   = d[5],
        cid         = slot,
    }
end

local function openCharacterSelection()
    if GetResourceState("qbx_core") ~= "started" then
        lib.print.error("[deep-characters] qbx_core not started."); return
    end
    if selectionActive then return end
    destroyPreviewCam()
    selectionActive = true

    local characters, amount = lib.callback.await("qbx_core:server:getCharacters", false)
    characters = characters or {}
    amount     = amount or 0
    if amount < 1 then
        lib.print.error("[deep-characters] No character slots.")
        selectionActive = false; return
    end

    local sels       = Config.Selections
    activeSelection  = sels[math.random(1, #sels)]
    local charSlots  = activeSelection.Characters

    activeCharSlotIdx = 1
    if not isFilledCharacter(characters[1]) then
        for i = 1, amount do
            if isFilledCharacter(characters[i]) then
                activeCharSlotIdx = i
                break
            end
        end
    end
    activeCharSlot = charSlots[activeCharSlotIdx]
    applyPreviewPed(characters[activeCharSlotIdx] and characters[activeCharSlotIdx].citizenid)

    SetFollowPedCamViewMode(2)
    DisplayRadar(false)
    DoScreenFadeOut(500)
    while not IsScreenFadedOut() do Wait(0) end

    local spawnInit = Config.SpawnInit
    FreezeEntityPosition(cache.ped, true)
    SetEntityCoords(cache.ped, spawnInit.PedCoords.x, spawnInit.PedCoords.y, spawnInit.PedCoords.z, false, false, false, false)
    Wait(500)

    local pedLoc = activeCharSlot.Location
    SetEntityCoords(cache.ped, pedLoc.x, pedLoc.y, pedLoc.z, false, false, false, false)
    SetEntityHeading(cache.ped, pedLoc.w)

    NetworkStartSoloTutorialSession()
    while not NetworkIsInTutorialSession() do Wait(0) end
    Wait(1000)

    playSlotAnimation(activeCharSlot.Animation)
    spawnSceneProps()
    spawnSlotPeds(characters, amount)

    Wait(800)
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
    setupPreviewCam()
    SetTimecycleModifier("default")

    nuiMessage("ui:setCharacters", {
        characters    = buildRows(characters, amount),
        nationalities = loadNationalities(),
    })
    setUi(true)
end

local function closeSelection()
    destroyPreviewCam()
    deleteSceneProps()
    deleteSlotPeds()
    ClearPedTasks(cache.ped)
    selectionActive = false
    setUi(false)
end

CreateThread(function()
    while not NetworkIsSessionStarted() do Wait(0) end
    pcall(function() exports.spawnmanager:setAutoSpawn(false) end)
    Wait(250)
    openCharacterSelection()
end)

CreateThread(function()
    while NetworkIsInTutorialSession() do
        SetEntityInvincible(PlayerPedId(), true)
        Wait(250)
    end
    SetEntityInvincible(PlayerPedId(), false)
end)

RegisterNetEvent("qbx_core:client:playerLoggedOut", function()
    if GetInvokingResource() then return end
    openCharacterSelection()
end)

RegisterCommand("chars", function() openCharacterSelection() end, false)
exports("Open", function() openCharacterSelection() end)

RegisterNUICallback("uiLoaded", function(_, cb) cb({}) end)

RegisterNUICallback("closeUi", function(_, cb)
    cb({})
    lib.notify({ title="Character", description="Choose or create a character to continue.", type="inform" })
end)

RegisterNUICallback("requestCharacters", function(_, cb)
    cb({})
    pushCharacterList()
end)

RegisterNUICallback("createCharacter", function(data, cb)
    local slot = data and data.slot
    if not slot then
        cb({ ok = false, error = "No empty character slot available." })
        return
    end

    local reg = buildRegistrationFromNui(data, slot)
    if not reg then
        cb({ ok = false, error = "Please complete all fields correctly." })
        return
    end
    if not reg.firstname or not reg.lastname or not reg.nationality or reg.birthdate == "" then
        cb({ ok = false, error = "Invalid input. Check your details and try again." })
        return
    end

    setUi(false)
    DoScreenFadeOut(150)

    local newData = lib.callback.await("qbx_core:server:createCharacter", false, reg)
    if not newData then
        DoScreenFadeIn(200)
        setUi(true)
        lib.notify({ title = "Character", description = "Failed to create character.", type = "error" })
        cb({ ok = false, error = "Failed to create character. Try again." })
        return
    end

    cb({ ok = true })
    closeSelection()
    spawnNewCharacter()
end)

RegisterNUICallback("deleteCharacter", function(data, cb)
    local id = data and (data.id or data.citizenid)
    if not id then
        cb({ ok = false, error = "Missing character id." })
        return
    end

    local name = (tostring(data.firstName or "") .. " " .. tostring(data.lastName or "")):match("^%s*(.-)%s*$")
    if name == "" then name = tostring(id) end

    local alert = lib.alertDialog({
        header = "Delete character",
        content = ("Delete %s? This cannot be undone."):format(name),
        centered = true,
        cancel = true,
    })
    if alert ~= "confirm" then
        cb({ ok = false, cancelled = true })
        return
    end

    local ok = lib.callback.await("qbx_core:server:deleteCharacter", false, id)
    lib.notify({
        title = "Character",
        description = ok and "Deleted." or "Failed.",
        type = ok and "success" or "error",
    })

    if ok then
        local chars, amount = lib.callback.await("qbx_core:server:getCharacters", false)
        chars = chars or {}
        amount = amount or 0

        activeCharSlotIdx = 1
        if not isFilledCharacter(chars[1]) then
            for i = 1, amount do
                if isFilledCharacter(chars[i]) then
                    activeCharSlotIdx = i
                    break
                end
            end
        end
        local previewId = chars[activeCharSlotIdx] and chars[activeCharSlotIdx].citizenid
        if activeSelection and activeSelection.Characters[activeCharSlotIdx] then
            activeCharSlot = activeSelection.Characters[activeCharSlotIdx]
            local pedLoc = activeCharSlot.Location
            SetEntityCoords(cache.ped, pedLoc.x, pedLoc.y, pedLoc.z, false, false, false, false)
            SetEntityHeading(cache.ped, pedLoc.w)
            playSlotAnimation(activeCharSlot.Animation)
        end
        applyPreviewPed(previewId)
        refreshSlotPeds(chars, amount)
        Wait(600)

        nuiMessage("ui:setCharacters", {
            characters    = buildRows(chars, amount),
            nationalities = loadNationalities(),
        })
        cb({ ok = true })
    else
        cb({ ok = false, error = "Failed to delete character." })
    end
end)

RegisterNUICallback("selectCharacter", function(data, cb)
    cb({})
    local id = data and (data.id or data.citizenid)
    if not id then return end
    setUi(false)
    DoScreenFadeOut(10)
    lib.callback.await("qbx_core:server:loadCharacter", false, id)
    Wait(200)
    closeSelection()
    spawnLastLocation()
    TriggerEvent("deep-characters:client:selectedCharacter", { citizenid=id })
end)
