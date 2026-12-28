local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    local PlayerWaitDeadline = tick() + 15
    repeat
        task.wait(0.1)
        LocalPlayer = Players.LocalPlayer
    until LocalPlayer or tick() >= PlayerWaitDeadline
end
if not LocalPlayer then
    error("Eternium could not initialize universal features because Roblox did not provide the local player within 15 seconds. Rejoin the game and run Eternium again.", 0)
end

local function getSetting(name, default)
    if eternium and type(eternium.GetUniversalSetting) == "function" then
        return eternium.GetUniversalSetting(name, default)
    end
    return default
end

local function setSetting(name, value)
    if eternium and type(eternium.SetUniversalSetting) == "function" then
        eternium.SetUniversalSetting(name, value)
    end
end

local function getNumberSetting(name, default, minimum, maximum)
    local value = getSetting(name, default)
    if type(value) ~= "number" or value ~= value then value = default end
    return math.clamp(value, minimum, maximum)
end

local VisualTab = eternium.Window:AddTab({ Title = "Visual", Icon = "eye" })
local MovementTab = eternium.Window:AddTab({ Title = "Movement", Icon = "person-standing" })
local ServerTab = eternium.Window:AddTab({ Title = "Server", Icon = "globe" })
eternium.UniversalTabs = { Visual = VisualTab, Movement = MovementTab }

local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local serverActionBusy = false
local serverHopToken = 0
local teleportAttemptToken = 0
local teleportStarted = false

local function notifyServer(title, content, style)
    EterniumUI:Notify({ Title = title, Content = content, Style = style, Duration = 4 })
end

local function beginTeleportAttempt()
    teleportAttemptToken = teleportAttemptToken + 1
    local token = teleportAttemptToken
    teleportStarted = false
    task.delay(20, function()
        if token == teleportAttemptToken and serverActionBusy and not teleportStarted and not eternium.IsClosed() then
            serverActionBusy = false
            notifyServer("Teleport", "The teleport did not start. Please try again.", "Error")
        end
    end)
end

local function failTeleport(message)
    teleportAttemptToken = teleportAttemptToken + 1
    teleportStarted = false
    serverActionBusy = false
    notifyServer("Teleport", tostring(message or "Teleport failed."), "Error")
end

local function getExecutorValue(name)
    if eternium and type(eternium.GetExecutorValue) == "function" then
        return eternium.GetExecutorValue(name)
    end
    local value
    pcall(function() value = _G[name] end)
    return value
end

local function getRequestFunction()
    local request = getExecutorValue("request")
    if type(request) == "function" then return request end

    request = getExecutorValue("http_request")
    if type(request) == "function" then return request end

    local syn = getExecutorValue("syn")
    if type(syn) == "table" and type(syn.request) == "function" then
        return syn.request
    end

    local http = getExecutorValue("http")
    if type(http) == "table" and type(http.request) == "function" then
        return http.request
    end

    return nil
end

local HttpRequest = getRequestFunction()
if type(eternium.RegisterExecutorFeature) == "function" then
    eternium.RegisterExecutorFeature(
        "Universal Server Hop",
        { { "request", "http_request", "syn.request", "http.request" } },
        "Uses an executor HTTP request API to retrieve public server lists."
    )
end

local teleportFailureConnection = TeleportService.TeleportInitFailed:Connect(function(player, result, errorMessage)
    if player == LocalPlayer then failTeleport(errorMessage or result) end
end)
eternium.Track(teleportFailureConnection)

local teleportStateConnection
local teleportSignalOk, teleportSignal = pcall(function()
    return LocalPlayer.OnTeleport
end)
if teleportSignalOk and teleportSignal then
    local connectOk, connection = pcall(function()
        return teleportSignal:Connect(function(state)
            if state == Enum.TeleportState.Started or state == Enum.TeleportState.WaitingForServer or state == Enum.TeleportState.InProgress then
                teleportStarted = true
            elseif state == Enum.TeleportState.Failed then
                failTeleport("Roblox could not start the teleport. Please try again.")
            end
        end)
    end)
    if connectOk then teleportStateConnection = connection end
end
if teleportStateConnection then eternium.Track(teleportStateConnection) end

local function rejoinServer()
    if serverActionBusy then return end
    serverActionBusy = true
    beginTeleportAttempt()
    local ok, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
    if not ok then failTeleport("Rejoin failed: " .. tostring(err)) end
end

local function serverHop()
    if serverActionBusy then return end
    local request = HttpRequest
    if not request then
        notifyServer("Server Hop", "No HTTP request function available in this executor.", "Error")
        return
    end
    serverActionBusy = true
    notifyServer("Server Hop", "Searching public servers...", "Info")
    serverHopToken = serverHopToken + 1
    local token = serverHopToken
    task.spawn(function()
        local ok, failure = pcall(function()
            local candidates = {}
            local seen = {}
            local cursor = ""
            for _ = 1, 10 do
                if token ~= serverHopToken or eternium.IsClosed() then return end
                local url = string.format(
                    "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
                    game.PlaceId,
                    cursor ~= "" and "&cursor=" .. HttpService:UrlEncode(cursor) or ""
                )
                local requestOk, response = pcall(request, {
                    Url = url,
                    Method = "GET",
                    Headers = { ["Accept"] = "application/json" },
                })
                local body = requestOk and type(response) == "table" and response.Body or nil
                local status = requestOk and type(response) == "table" and tonumber(response.StatusCode or response.Status) or nil
                if not body or (status and (status < 200 or status >= 300)) then break end
                local decodeOk, data = pcall(function() return HttpService:JSONDecode(body) end)
                if not decodeOk or type(data) ~= "table" or type(data.data) ~= "table" then break end
                for _, server in ipairs(data.data) do
                    local id = type(server.id) == "string" and server.id or nil
                    local playing = tonumber(server.playing)
                    local maximum = tonumber(server.maxPlayers)
                    if id and id ~= game.JobId and not seen[id]
                        and playing and maximum and playing >= 2 and playing < maximum then
                        seen[id] = true
                        candidates[#candidates + 1] = { id = id, playing = playing }
                    end
                end
                cursor = type(data.nextPageCursor) == "string" and data.nextPageCursor or ""
                if cursor == "" then break end
                task.wait(0.15)
            end
            if token ~= serverHopToken or eternium.IsClosed() then return end
            if #candidates == 0 then
                serverActionBusy = false
                notifyServer("Server Hop", "No other public server with at least 2 players and a free slot was found.", "Warning")
                return
            end
            table.sort(candidates, function(a, b) return a.playing < b.playing end)
            local target = candidates[1]
            beginTeleportAttempt()
            local teleportOk, teleportErr = pcall(function()
                TeleportService:TeleportToPlaceInstance(game.PlaceId, target.id, LocalPlayer)
            end)
            if not teleportOk then failTeleport("Server Hop failed: " .. tostring(teleportErr)) end
        end)
        if not ok and token == serverHopToken then
            serverActionBusy = false
            notifyServer("Server Hop", "Server search failed: " .. tostring(failure), "Error")
        end
    end)
end

local adonisBypassEnabled = getSetting("adonis_bypass", false) == true
local function setAdonisBypass(state)
    adonisBypassEnabled = state == true
    setSetting("adonis_bypass", adonisBypassEnabled)
    local ok, err = eternium.SetAdonisBypass(adonisBypassEnabled)
    if not ok then
        EterniumUI:Notify({ Title = "Adonis Bypass", Content = tostring(err), Style = "Warning", Duration = 5 })
    end
end
ServerTab:AddToggle({ Title = "Adonis Bypass", Description = "Hide admin detection from Adonis anticheat in the background", Flag = "UniversalAdonisBypass", Default = adonisBypassEnabled, Callback = setAdonisBypass })
if adonisBypassEnabled then setAdonisBypass(true) end
ServerTab:AddButton({ Title = "Rejoin Server", Description = "Reconnect to this server", ButtonText = "Rejoin", Callback = rejoinServer })
if HttpRequest then
    ServerTab:AddButton({ Title = "Server Hop", Description = "Join another public server with at least 2 players and a free slot", ButtonText = "Hop", Callback = serverHop })
else
    notifyServer("Server Hop unavailable", "This executor does not provide request, http_request, syn.request, or http.request.", "Warning")
end

local espEnabled = getSetting("player_esp", false) == true
local highlights = {}
local function clearESP()
    for player, highlight in pairs(highlights) do
        if highlight then pcall(function() highlight:Destroy() end) end
        highlights[player] = nil
    end
end

local function updateESP()
    if not espEnabled then clearESP(); return end
    local seen = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local highlight = highlights[player]
                if not highlight or highlight.Parent ~= player.Character then
                    if highlight then pcall(function() highlight:Destroy() end) end
                    highlight = Instance.new("Highlight")
                    highlight.Name = "EterniumUniversalESP"
                    highlight.FillColor = Color3.fromRGB(220, 35, 65)
                    highlight.OutlineColor = Color3.fromRGB(255, 105, 125)
                    highlight.FillTransparency = 0.55
                    highlight.OutlineTransparency = 0.05
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Adornee = player.Character
                    highlight.Parent = player.Character
                    highlights[player] = highlight
                end
                seen[player] = true
            end
        end
    end
    for player, highlight in pairs(highlights) do
        if not seen[player] then
            if highlight then pcall(function() highlight:Destroy() end) end
            highlights[player] = nil
        end
    end
end

local fullbrightEnabled = getSetting("fullbright_enabled", false) == true
local fullbrightOriginal = nil
local fullbrightConnections = {}
local fullbrightValues = {
    Ambient = Color3.new(1, 1, 1),
    Brightness = 3,
    ClockTime = 14,
    ExposureCompensation = 0.25,
    FogEnd = 100000,
    FogStart = 0,
    GlobalShadows = false,
    OutdoorAmbient = Color3.new(1, 1, 1),
}

local function disconnectFullbrightConnections()
    for _, connection in ipairs(fullbrightConnections) do
        if connection then pcall(function() connection:Disconnect() end) end
    end
    table.clear(fullbrightConnections)
end

local function restoreFullbright()
    disconnectFullbrightConnections()
    if not fullbrightOriginal then return end
    for property, value in pairs(fullbrightOriginal) do
        pcall(function() Lighting[property] = value end)
    end
    fullbrightOriginal = nil
end

local function applyFullbright()
    if fullbrightOriginal then return end
    fullbrightOriginal = {}
    for property in pairs(fullbrightValues) do
        local ok, value = pcall(function() return Lighting[property] end)
        if ok then fullbrightOriginal[property] = value end
    end
    for property, value in pairs(fullbrightValues) do
        pcall(function() Lighting[property] = value end)
        local ok, connection = pcall(function()
            return Lighting:GetPropertyChangedSignal(property):Connect(function()
                if not fullbrightEnabled or eternium.IsClosed() then return end
                pcall(function()
                    if Lighting[property] ~= value then Lighting[property] = value end
                end)
            end)
        end)
        if ok and connection then
            fullbrightConnections[#fullbrightConnections + 1] = connection
            eternium.Track(connection)
        end
    end
end

VisualTab:AddSection({ Title = "World Lighting" })
VisualTab:AddToggle({
    Title = "Fullbright",
    Description = "Brightens the map and reduces shadows and fog.",
    Flag = "UniversalFullbright",
    Default = fullbrightEnabled,
    Callback = function(state)
        fullbrightEnabled = state == true
        setSetting("fullbright_enabled", fullbrightEnabled)
        if fullbrightEnabled then
            applyFullbright()
        else
            restoreFullbright()
        end
    end
})

if fullbrightEnabled then applyFullbright() end
eternium.OnClose(function()
    fullbrightEnabled = false
    restoreFullbright()
end)

local thirdPersonEnabled = getSetting("third_person_enabled", false) == true
local thirdPersonOriginal = nil
local thirdPersonConnection = nil
local THIRD_PERSON_MIN_ZOOM = 6
local THIRD_PERSON_MAX_ZOOM = 128

local function applyThirdPersonSettings()
    if not thirdPersonEnabled or not thirdPersonOriginal or eternium.IsClosed() then return end
    pcall(function()
        if LocalPlayer.CameraMode ~= Enum.CameraMode.Classic then
            LocalPlayer.CameraMode = Enum.CameraMode.Classic
        end
        if LocalPlayer.CameraMaxZoomDistance ~= THIRD_PERSON_MAX_ZOOM then
            LocalPlayer.CameraMaxZoomDistance = THIRD_PERSON_MAX_ZOOM
        end
        if LocalPlayer.CameraMinZoomDistance ~= THIRD_PERSON_MIN_ZOOM then
            LocalPlayer.CameraMinZoomDistance = THIRD_PERSON_MIN_ZOOM
        end
    end)
end

local function restoreThirdPersonSettings()
    if thirdPersonConnection then
        thirdPersonConnection:Disconnect()
        thirdPersonConnection = nil
    end
    local originalSettings = thirdPersonOriginal
    thirdPersonOriginal = nil
    if not originalSettings then return end
    pcall(function()
        LocalPlayer.CameraMinZoomDistance = math.min(LocalPlayer.CameraMinZoomDistance, originalSettings.MaxZoomDistance)
        LocalPlayer.CameraMaxZoomDistance = originalSettings.MaxZoomDistance
        LocalPlayer.CameraMinZoomDistance = originalSettings.MinZoomDistance
        LocalPlayer.CameraMode = originalSettings.CameraMode
    end)
end

local function setThirdPerson(state, persist)
    thirdPersonEnabled = state == true
    if persist ~= false then setSetting("third_person_enabled", thirdPersonEnabled) end
    if thirdPersonEnabled then
        if not thirdPersonOriginal then
            thirdPersonOriginal = {
                CameraMode = LocalPlayer.CameraMode,
                MinZoomDistance = LocalPlayer.CameraMinZoomDistance,
                MaxZoomDistance = LocalPlayer.CameraMaxZoomDistance,
            }
        end
        applyThirdPersonSettings()
        if not thirdPersonConnection then
            thirdPersonConnection = RunService.RenderStepped:Connect(applyThirdPersonSettings)
            eternium.Track(thirdPersonConnection)
        end
    else
        restoreThirdPersonSettings()
    end
end

VisualTab:AddSection({ Title = "Camera" })
VisualTab:AddToggle({
    Title = "Third Person",
    Description = "Keeps the classic third-person camera available and prevents first-person zoom.",
    Flag = "UniversalThirdPerson",
    Default = thirdPersonEnabled,
    Callback = setThirdPerson,
})

if thirdPersonEnabled then setThirdPerson(true, false) end
eternium.OnClose(function()
    setThirdPerson(false, false)
end)

local muteAllSoundsEnabled = getSetting("mute_all_sounds_enabled", false) == true
local mutedAudioObjects = setmetatable({}, { __mode = "k" })
local audioAddedConnection
local audioVolumeClasses = {
    Sound = true,
    AudioPlayer = true,
    AudioFader = true,
    VideoPlayer = true,
}

local function isSupportedAudioObject(instance)
    local ok, className = pcall(function() return instance.ClassName end)
    return ok and audioVolumeClasses[className] == true
end

local function disconnectMutedAudio(audioObject, state)
    if state.VolumeConnection then
        pcall(function() state.VolumeConnection:Disconnect() end)
        state.VolumeConnection = nil
    end
    if state.DestroyingConnection then
        pcall(function() state.DestroyingConnection:Disconnect() end)
        state.DestroyingConnection = nil
    end
    mutedAudioObjects[audioObject] = nil
end

local function muteAudioObject(audioObject)
    if not audioObject or not isSupportedAudioObject(audioObject) then return end

    local existingState = mutedAudioObjects[audioObject]
    if existingState then
        local ok, volume = pcall(function() return audioObject.Volume end)
        if ok and volume ~= 0 then
            existingState.Applying = true
            pcall(function() audioObject.Volume = 0 end)
            existingState.Applying = false
        end
        return
    end

    local ok, originalVolume = pcall(function() return audioObject.Volume end)
    if not ok then return end

    local state = {
        Volume = originalVolume,
        Applying = false,
    }
    mutedAudioObjects[audioObject] = state

    local connected, volumeConnection = pcall(function()
        return audioObject:GetPropertyChangedSignal("Volume"):Connect(function()
            if not muteAllSoundsEnabled or state.Applying then return end

            local volumeOk, currentVolume = pcall(function() return audioObject.Volume end)
            if not volumeOk or currentVolume == 0 then return end

            state.Volume = currentVolume
            state.Applying = true
            pcall(function() audioObject.Volume = 0 end)
            state.Applying = false
        end)
    end)
    if connected then state.VolumeConnection = volumeConnection end

    local destroyingOk, destroyingConnection = pcall(function()
        return audioObject.Destroying:Connect(function()
            disconnectMutedAudio(audioObject, state)
        end)
    end)
    if destroyingOk then state.DestroyingConnection = destroyingConnection end

    state.Applying = true
    pcall(function() audioObject.Volume = 0 end)
    state.Applying = false
end

local function restoreAllAudio()
    if audioAddedConnection then
        pcall(function() audioAddedConnection:Disconnect() end)
        audioAddedConnection = nil
    end

    for audioObject, state in pairs(mutedAudioObjects) do
        state.Applying = true
        pcall(function() audioObject.Volume = state.Volume end)
        disconnectMutedAudio(audioObject, state)
    end
end

local function setMuteAllSounds(state, persist)
    muteAllSoundsEnabled = state == true
    if persist ~= false then
        setSetting("mute_all_sounds_enabled", muteAllSoundsEnabled)
    end

    if not muteAllSoundsEnabled then
        restoreAllAudio()
        return
    end

    if not audioAddedConnection then
        audioAddedConnection = game.DescendantAdded:Connect(function(instance)
            if muteAllSoundsEnabled and not eternium.IsClosed() then
                muteAudioObject(instance)
            end
        end)
        eternium.Track(audioAddedConnection)
    end

    for _, instance in ipairs(game:GetDescendants()) do
        if not muteAllSoundsEnabled or eternium.IsClosed() then break end
        if isSupportedAudioObject(instance) then muteAudioObject(instance) end
    end
end

VisualTab:AddSection({ Title = "Audio" })
VisualTab:AddToggle({
    Title = "Mute All Sounds",
    Description = "Mutes Sound, AudioPlayer, AudioFader, and video audio tracks, including newly added objects; restores their volumes when disabled.",
    Flag = "UniversalMuteAllSounds",
    Default = muteAllSoundsEnabled,
    Callback = setMuteAllSounds,
})

if muteAllSoundsEnabled then setMuteAllSounds(true, false) end
eternium.OnClose(function()
    muteAllSoundsEnabled = false
    restoreAllAudio()
end)

VisualTab:AddToggle({
    Title = "Player ESP",
    Flag = "UniversalPlayerESP",
    Default = espEnabled,
    Callback = function(state)
        espEnabled = state == true
        setSetting("player_esp", espEnabled)
        if not espEnabled then clearESP() else updateESP() end
    end
})

if espEnabled then updateESP() end
local espConnection = RunService.Heartbeat:Connect(function()
    if espEnabled then updateESP() end
end)
eternium.Track(espConnection)
local playerCharacterConnections = {}
local function watchPlayer(player)
    if player == LocalPlayer or playerCharacterConnections[player] then return end
    playerCharacterConnections[player] = player.CharacterAdded:Connect(function()
        task.wait(0.25)
        if espEnabled and not eternium.IsClosed() then updateESP() end
    end)
    eternium.Track(playerCharacterConnections[player])
end
for _, player in ipairs(Players:GetPlayers()) do watchPlayer(player) end
eternium.Track(Players.PlayerAdded:Connect(watchPlayer))
eternium.Track(Players.PlayerRemoving:Connect(function(player)
    local connection = playerCharacterConnections[player]
    if connection then connection:Disconnect(); playerCharacterConnections[player] = nil end
    local highlight = highlights[player]
    if highlight then pcall(function() highlight:Destroy() end); highlights[player] = nil end
end))
eternium.OnClose(function()
    espEnabled = false
    clearESP()
    for player, connection in pairs(playerCharacterConnections) do
        if connection then connection:Disconnect() end
        playerCharacterConnections[player] = nil
    end
    serverHopToken = serverHopToken + 1
    serverActionBusy = false
end)

local speedValue = getNumberSetting("walk_speed", 32, 1, 250)
local jumpValue = getNumberSetting("jump_power", 75, 1, 250)
local speedEnabled = getSetting("walk_speed_enabled", false) == true
local jumpEnabled = getSetting("jump_power_enabled", false) == true
local flyEnabled = getSetting("fly_enabled", false) == true
local noclipEnabled = getSetting("noclip_enabled", false) == true
local floatEnabled = getSetting("float_enabled", false) == true
local flySpeed = getNumberSetting("fly_speed", 60, 10, 250)
local flyVelocity
local flyGyro
local floatPosition
local movementConnection
local noclipDescendantConnection
local noclipOriginals = setmetatable({}, { __mode = "k" })
local original = setmetatable({}, { __mode = "k" })

local function applyNoclipPart(part)
    if not part or not part:IsA("BasePart") then return end
    if noclipOriginals[part] == nil then
        local baseline = eternium.GetCollisionBaseline and eternium.GetCollisionBaseline(part)
        if baseline == nil and eternium.GetNoclipCollisionBaseline then
            baseline = eternium.GetNoclipCollisionBaseline(part)
        end
        if baseline ~= nil then noclipOriginals[part] = baseline else noclipOriginals[part] = part.CanCollide end
    end
    part.CanCollide = false
end

eternium.GetNoclipCollisionBaseline = function(part)
    return noclipOriginals[part]
end

local function setNoclip(state)
    noclipEnabled = state == true
    eternium.IsNoclipEnabled = noclipEnabled
    if noclipDescendantConnection then
        noclipDescendantConnection:Disconnect()
        noclipDescendantConnection = nil
    end
    local character = LocalPlayer.Character
    if noclipEnabled then
        if character then
            for _, part in ipairs(character:GetDescendants()) do applyNoclipPart(part) end
            noclipDescendantConnection = character.DescendantAdded:Connect(applyNoclipPart)
            eternium.Track(noclipDescendantConnection)
        end
    else
        for part, canCollide in pairs(noclipOriginals) do
            if part and part.Parent then
                local restoreValue = canCollide
                if eternium.IsAntiFlingEnabled == true then restoreValue = false end
                pcall(function() part.CanCollide = restoreValue end)
            end
            noclipOriginals[part] = nil
        end
    end
end

local function getCharacter()
    local character = LocalPlayer.Character
    if not character then return nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

local function rememberHumanoid(humanoid)
    if humanoid and not original[humanoid] then
        original[humanoid] = {
            WalkSpeed = humanoid.WalkSpeed,
            UseJumpPower = humanoid.UseJumpPower,
            JumpPower = humanoid.JumpPower,
            JumpHeight = humanoid.JumpHeight,
        }
    end
end

local function applyMovement()
    local _, humanoid = getCharacter()
    if not humanoid then return end
    rememberHumanoid(humanoid)
    local saved = original[humanoid]
    humanoid.WalkSpeed = speedEnabled and speedValue or saved.WalkSpeed
    humanoid.UseJumpPower = saved.UseJumpPower
    if saved.UseJumpPower then
        humanoid.JumpPower = jumpEnabled and jumpValue or saved.JumpPower
    else
        humanoid.JumpHeight = jumpEnabled and jumpValue or saved.JumpHeight
    end
end

local selectedTeleportPlayer = nil
local playerTeleportDropdown

local function getTeleportPlayerValues()
    local values = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            values[#values + 1] = player.Name
        end
    end
    table.sort(values, function(a, b) return string.lower(a) < string.lower(b) end)
    return values
end

local function refreshTeleportPlayerDropdown()
    if not playerTeleportDropdown or eternium.IsClosed() then return end
    local values = getTeleportPlayerValues()
    playerTeleportDropdown:SetValues(values)
    if selectedTeleportPlayer and not table.find(values, selectedTeleportPlayer) then
        selectedTeleportPlayer = nil
        playerTeleportDropdown:Set(nil, true)
    end
end

MovementTab:AddSection({ Title = "Player Teleport" })
playerTeleportDropdown = MovementTab:AddDropdown({
    Title = "Select Player",
    Description = "Choose a player currently in this server.",
    Values = getTeleportPlayerValues(),
    Default = nil,
    Searchable = true,
    AllowNull = true,
    Flag = "UniversalTeleportPlayer",
    Callback = function(value)
        selectedTeleportPlayer = type(value) == "string" and value or nil
    end,
})

MovementTab:AddButton({
    Title = "Teleport to Player",
    Description = "Moves your character near the selected player's character.",
    ButtonText = "Teleport",
    Callback = function()
        if not selectedTeleportPlayer then
            notifyServer("Player Teleport", "Select a player first.", "Warning")
            return
        end

        local targetPlayer = Players:FindFirstChild(selectedTeleportPlayer)
        if not targetPlayer or targetPlayer == LocalPlayer then
            selectedTeleportPlayer = nil
            refreshTeleportPlayerDropdown()
            notifyServer("Player Teleport", "That player is no longer available. Select another player.", "Warning")
            return
        end

        local character = LocalPlayer.Character
        local targetCharacter = targetPlayer.Character
        local localRoot = character and character:FindFirstChild("HumanoidRootPart")
        local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not localRoot or not targetRoot or not humanoid or humanoid.Health <= 0 then
            notifyServer("Player Teleport", "Your character or the selected player's character is not ready.", "Warning")
            return
        end

        local ok, err = pcall(function()
            character:PivotTo(targetRoot.CFrame * CFrame.new(0, 0, 4))
            localRoot.AssemblyLinearVelocity = Vector3.zero
            localRoot.AssemblyAngularVelocity = Vector3.zero
        end)
        if ok then
            notifyServer("Player Teleport", "Teleported near " .. targetPlayer.DisplayName .. ".", "Success")
        else
            notifyServer("Player Teleport", "Teleport failed: " .. tostring(err), "Error")
        end
    end,
})

eternium.Track(Players.PlayerAdded:Connect(refreshTeleportPlayerDropdown))
eternium.Track(Players.PlayerRemoving:Connect(function(player)
    if selectedTeleportPlayer == player.Name then
        selectedTeleportPlayer = nil
    end
    task.defer(refreshTeleportPlayerDropdown)
end))
eternium.OnClose(function()
    selectedTeleportPlayer = nil
end)

MovementTab:AddToggle({
    Title = "WalkSpeed Changer",
    Flag = "UniversalWalkSpeedEnabled",
    Default = speedEnabled,
    Callback = function(state)
        speedEnabled = state == true
        setSetting("walk_speed_enabled", speedEnabled)
        applyMovement()
    end
})

MovementTab:AddSlider({
    Title = "WalkSpeed",
    Min = 1,
    Max = 250,
    Step = 1,
    Default = speedValue,
    Callback = function(value)
        speedValue = math.clamp(tonumber(value) or 32, 1, 250)
        setSetting("walk_speed", speedValue)
        if speedEnabled then applyMovement() end
    end
})

MovementTab:AddToggle({
    Title = "JumpPower Changer",
    Flag = "UniversalJumpPowerEnabled",
    Default = jumpEnabled,
    Callback = function(state)
        jumpEnabled = state == true
        setSetting("jump_power_enabled", jumpEnabled)
        applyMovement()
    end
})

MovementTab:AddSlider({
    Title = "JumpPower / Height",
    Min = 1,
    Max = 250,
    Step = 1,
    Default = jumpValue,
    Callback = function(value)
        jumpValue = math.clamp(tonumber(value) or 75, 1, 250)
        setSetting("jump_power", jumpValue)
        if jumpEnabled then applyMovement() end
    end
})

local function stopFly()
    flyEnabled = false
    if flyVelocity then pcall(function() flyVelocity:Destroy() end); flyVelocity = nil end
    if flyGyro then pcall(function() flyGyro:Destroy() end); flyGyro = nil end
    local _, humanoid = getCharacter()
    if humanoid then humanoid.PlatformStand = false end
end

local function startFly()
    flyEnabled = true
    local _, humanoid, root = getCharacter()
    if not humanoid or not root then return end
    if flyVelocity and flyVelocity.Parent == root and flyGyro and flyGyro.Parent == root then return end
    if flyVelocity then pcall(function() flyVelocity:Destroy() end); flyVelocity = nil end
    if flyGyro then pcall(function() flyGyro:Destroy() end); flyGyro = nil end
    humanoid.PlatformStand = true
    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Name = "EterniumFlyVelocity"
    flyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    flyVelocity.Velocity = Vector3.zero
    flyVelocity.Parent = root
    flyGyro = Instance.new("BodyGyro")
    flyGyro.Name = "EterniumFlyGyro"
    flyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    flyGyro.P = 90000
    flyGyro.CFrame = root.CFrame
    flyGyro.Parent = root
end

MovementTab:AddToggle({
    Title = "Fly",
    Flag = "UniversalFlyEnabled",
    Default = flyEnabled,
    Callback = function(state)
        flyEnabled = state == true
        setSetting("fly_enabled", flyEnabled)
        if flyEnabled then startFly() else stopFly() end
    end
})

MovementTab:AddSlider({
    Title = "Fly Speed",
    Min = 10,
    Max = 250,
    Step = 1,
    Default = flySpeed,
    Callback = function(value)
        flySpeed = math.clamp(tonumber(value) or 60, 10, 250)
        setSetting("fly_speed", flySpeed)
    end
})

MovementTab:AddToggle({
    Title = "Noclip",
    Flag = "UniversalNoclipEnabled",
    Default = noclipEnabled,
    Callback = function(state)
        noclipEnabled = state == true
        setSetting("noclip_enabled", noclipEnabled)
        setNoclip(noclipEnabled)
    end
})

MovementTab:AddToggle({
    Title = "Float",
    Flag = "UniversalFloatEnabled",
    Default = floatEnabled,
    Callback = function(state)
        floatEnabled = state == true
        setSetting("float_enabled", floatEnabled)
        if not floatEnabled and floatPosition then
            pcall(function() floatPosition:Destroy() end)
            floatPosition = nil
        end
    end
})

if speedEnabled or jumpEnabled then applyMovement() end
if flyEnabled then startFly() end
if noclipEnabled then setNoclip(true) end

local function updateFloat()
    local _, humanoid, root = getCharacter()
    if not floatEnabled or not humanoid or not root then
        if floatPosition then pcall(function() floatPosition:Destroy() end); floatPosition = nil end
        return
    end
    if not floatPosition or floatPosition.Parent ~= root then
        if floatPosition then pcall(function() floatPosition:Destroy() end) end
        floatPosition = Instance.new("BodyPosition")
        floatPosition.Name = "EterniumFloat"
        floatPosition.MaxForce = Vector3.new(0, 1e9, 0)
        floatPosition.P = 18000
        floatPosition.D = 1200
        floatPosition.Position = root.Position
        floatPosition.Parent = root
    end
    floatPosition.Position = Vector3.new(root.Position.X, floatPosition.Position.Y, root.Position.Z)
end

movementConnection = RunService.Heartbeat:Connect(function()
    if eternium.IsClosed and eternium.IsClosed() then return end
    applyMovement()
    updateFloat()
    if flyEnabled then
        local _, humanoid, root = getCharacter()
        if humanoid and root and flyVelocity and flyGyro then
            local camera = Workspace.CurrentCamera
            local direction = Vector3.zero
            if camera then
                local forward = camera.CFrame.LookVector
                local right = camera.CFrame.RightVector
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction = direction + forward end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction = direction - forward end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction = direction + right end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction = direction - right end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.yAxis end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction = direction - Vector3.yAxis end
                flyGyro.CFrame = camera.CFrame
            end
            flyVelocity.Velocity = direction.Magnitude > 0 and direction.Unit * flySpeed or Vector3.zero
        end
    end
end)
eternium.Track(movementConnection)

local function restoreCharacter()
    stopFly()
    noclipEnabled = false
    floatEnabled = false
    if floatPosition then pcall(function() floatPosition:Destroy() end); floatPosition = nil end
    local character = LocalPlayer.Character
    local _, humanoid = getCharacter()
    if humanoid then
        local saved = original[humanoid]
        if saved then
            humanoid.WalkSpeed = saved.WalkSpeed
            humanoid.UseJumpPower = saved.UseJumpPower
            humanoid.JumpPower = saved.JumpPower
            humanoid.JumpHeight = saved.JumpHeight
        end
        humanoid.PlatformStand = false
    end
end

eternium.Track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.4)
    applyMovement()
    if noclipEnabled then setNoclip(true) end
    if flyEnabled then startFly() end
end))

eternium.OnClose(function()
    restoreCharacter()
    eternium.IsNoclipEnabled = false
end)
