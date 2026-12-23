;(function()
local TrollTab = EterniumWindow._EterniumTrollTab
local MiscTab = EterniumWindow._EterniumMiscTab
TrollTab:AddSection({ Title = "Role Fling" })

local hubClosing = false
local trollActiveFling = nil
local trollFlingManager = {
    FlingVelocity = Vector3.new(9e7, -9e8, 9e7),
    FlingAngularVelocity = Vector3.new(9e8, 9e8, 9e8),
    MoverFlingVelocity = Vector3.new(9e8, 9e8, 9e8),
}

local function trollIsFiniteNumber(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function trollIsFiniteVector(value)
    return typeof(value) == "Vector3"
        and trollIsFiniteNumber(value.X)
        and trollIsFiniteNumber(value.Y)
        and trollIsFiniteNumber(value.Z)
end

local function trollSetFlingVelocity(part)
    if not part then return end
    pcall(function() part.AssemblyLinearVelocity = trollFlingManager.FlingVelocity end)
    pcall(function() part.AssemblyAngularVelocity = trollFlingManager.FlingAngularVelocity end)
    pcall(function() part.Velocity = trollFlingManager.FlingVelocity end)
    pcall(function() part.RotVelocity = trollFlingManager.FlingAngularVelocity end)
end

local function trollSetMoverVelocity(mover)
    if mover then pcall(function() mover.Velocity = trollFlingManager.MoverFlingVelocity end) end
end

local function trollClearVelocity(part)
    if not part then return end
    pcall(function() part.AssemblyLinearVelocity = Vector3.zero end)
    pcall(function() part.AssemblyAngularVelocity = Vector3.zero end)
    pcall(function() part.Velocity = Vector3.zero end)
    pcall(function() part.RotVelocity = Vector3.zero end)
end

local function trollGetPartVelocity(part)
    local best = Vector3.zero
    local bestSq = 0
    if not part then return best, 0 end
    local ok, velocity = pcall(function() return part.AssemblyLinearVelocity end)
    if ok and trollIsFiniteVector(velocity) then
        best = velocity
        bestSq = velocity:Dot(velocity)
    end
    local legacyOk, legacyVelocity = pcall(function() return part.Velocity end)
    if legacyOk and trollIsFiniteVector(legacyVelocity) then
        local legacySq = legacyVelocity:Dot(legacyVelocity)
        if legacySq > bestSq then
            best = legacyVelocity
            bestSq = legacySq
        end
    end
    return best, math.sqrt(bestSq)
end

local function trollGetCharacter(player)
    if not player or not player:IsA("Player") then return nil end
    local character = player.Character
    if character and character.Parent and character:IsDescendantOf(workspace) then return character end
    return character
end

local function trollGetRoot(model)
    if not model then return nil end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.RootPart then return humanoid.RootPart end
    return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart")
end

local function trollGetHumanoid(model)
    return model and model:FindFirstChildOfClass("Humanoid") or nil
end

local function trollGetHead(model)
    return model and (model:FindFirstChild("Head") or model:FindFirstChildWhichIsA("BasePart")) or nil
end

local function trollGetLobbyPosition()
    local lobby = workspace:FindFirstChild("Lobby") or workspace:FindFirstChild("RegularLobby")
    if not lobby then return nil end
    if lobby:IsA("BasePart") then return lobby.Position end
    if lobby.PrimaryPart then return lobby.PrimaryPart.Position end
    for _, part in ipairs(lobby:GetDescendants()) do
        if part:IsA("BasePart") then return part.Position end
    end
    return nil
end

local function trollIsPlayerInLobby(player)
    local character = player and player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local lobbyPosition = trollGetLobbyPosition()
    return root ~= nil and lobbyPosition ~= nil and (root.Position - lobbyPosition).Magnitude < 75
end

local function trollIsRoundActive()
    if EterniumState.roundActive then return true end
    local timer = workspace:FindFirstChild("RoundTimerPart")
    local time = timer and timer:GetAttribute("Time")
    return time ~= nil and time > 0
end

local function trollIsSeated(player)
    local humanoid = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    return humanoid and (humanoid.SeatPart or humanoid:GetState() == Enum.HumanoidStateType.Seated) or false
end

local function trollCleanupFling()
    local state = trollActiveFling
    if not state then return end
    trollActiveFling = nil
    if state.bodyVelocity then pcall(function() state.bodyVelocity:Destroy() end) end
    if state.weldedPart then pcall(function() state.weldedPart:Destroy() end) end
    if state.fpdh ~= nil then pcall(function() workspace.FallenPartsDestroyHeight = state.fpdh end) end

    local character = state.character
    local rootPart = state.rootPart
    local humanoid = state.humanoid
    local canRestore = character ~= nil
        and LocalPlayer.Character == character
        and character.Parent ~= nil
        and rootPart ~= nil
        and rootPart.Parent ~= nil
        and humanoid ~= nil
        and humanoid.Parent == character
        and humanoid.Health > 0

    if canRestore then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then trollClearVelocity(part) end
        end
        pcall(function() character:PivotTo(state.oldPivot) end)
        pcall(function() rootPart.CFrame = state.oldCFrame end)
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then trollClearVelocity(part) end
        end
        if state.platformStand ~= nil then pcall(function() humanoid.PlatformStand = state.platformStand end) end
        if state.autoRotate ~= nil then pcall(function() humanoid.AutoRotate = state.autoRotate end) end
        if state.seatedEnabled ~= nil then
            pcall(function() humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, state.seatedEnabled) end)
        end
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end

    local camera = workspace.CurrentCamera
    if camera then
        local subject = state.oldCameraSubject
        if subject and subject.Parent then
            pcall(function() camera.CameraSubject = subject end)
        elseif humanoid and humanoid.Parent then
            pcall(function() camera.CameraSubject = humanoid end)
        end
    end
end

local function trollFlingPlayer(target, shouldCancel)
    if hubClosing or trollActiveFling or not target or target == LocalPlayer then return false end
    if not trollIsRoundActive() or trollIsPlayerInLobby(target) or trollIsSeated(target) then return false end

    local targetCharacter = trollGetCharacter(target)
    local targetHumanoid = trollGetHumanoid(targetCharacter)
    if not targetCharacter or not targetHumanoid or targetHumanoid.Health <= 0 then return false end

    local character = trollGetCharacter(LocalPlayer) or LocalPlayer.Character
    local humanoid = trollGetHumanoid(character)
    local rootPart = humanoid and humanoid.RootPart or trollGetRoot(character)
    local targetRoot = trollGetRoot(targetCharacter)
    local targetHead = trollGetHead(targetCharacter)
    if not rootPart or not humanoid or not targetRoot or targetHumanoid.Health <= 0 then return false end

    local accessory = targetCharacter:FindFirstChildOfClass("Accessory")
    local accessoryHandle = accessory and accessory:FindFirstChild("Handle")
    local camera = workspace.CurrentCamera
    local originalCameraSubject = camera and camera.CameraSubject
    local oldCFrame = rootPart.CFrame
    local oldPivot = character:GetPivot()
    local originalFallenHeight = workspace.FallenPartsDestroyHeight
    local originalPlatformStand = humanoid.PlatformStand
    local originalAutoRotate = humanoid.AutoRotate
    local originalSeatedEnabled = humanoid:GetStateEnabled(Enum.HumanoidStateType.Seated)

    local flingPart = Instance.new("Part")
    flingPart.Name = "EterniumTrollFlingPart"
    flingPart.Anchored = false
    flingPart.CanCollide = false
    flingPart.Transparency = 1
    flingPart.Size = Vector3.new(1, 1, 1)
    flingPart.CFrame = rootPart.CFrame
    flingPart.Parent = workspace

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = flingPart
    weld.Part1 = rootPart
    weld.Parent = flingPart

    local state = {
        weldedPart = flingPart,
        bodyVelocity = nil,
        fpdh = originalFallenHeight,
        character = character,
        rootPart = rootPart,
        humanoid = humanoid,
        oldCFrame = oldCFrame,
        oldPivot = oldPivot,
        platformStand = originalPlatformStand,
        autoRotate = originalAutoRotate,
        seatedEnabled = originalSeatedEnabled,
        oldCameraSubject = originalCameraSubject,
    }
    trollActiveFling = state

    local ok = pcall(function()
        workspace.FallenPartsDestroyHeight = 0 / 0
        if camera then
            if targetHead then
                camera.CameraSubject = targetHead
            elseif accessoryHandle then
                camera.CameraSubject = accessoryHandle
            else
                camera.CameraSubject = targetHumanoid
            end
        end

        local bodyVelocity = Instance.new("BodyVelocity")
        state.bodyVelocity = bodyVelocity
        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bodyVelocity.Parent = flingPart
        trollSetMoverVelocity(bodyVelocity)

        humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

        local function moveAround(part, offset, angle)
            if hubClosing or trollActiveFling ~= state or (shouldCancel and shouldCancel()) or not part.Parent or not character.Parent then return end
            local targetCFrame = CFrame.new(part.Position) * offset * angle
            flingPart.CFrame = targetCFrame
            character:PivotTo(targetCFrame)
            trollSetFlingVelocity(flingPart)
        end

        local basePart = targetRoot
        if targetHead and (targetRoot.Position - targetHead.Position).Magnitude > 5 then
            basePart = targetHead
        elseif not basePart then
            basePart = targetHead or accessoryHandle
        end
        if not basePart then return end

        local startTime = tick()
        local angle = 0
        while not hubClosing and trollActiveFling == state and not (shouldCancel and shouldCancel()) and tick() - startTime < 2
            and target and target.Parent == Players and targetHumanoid.Parent
            and targetHumanoid.Health > 0 and basePart:IsDescendantOf(targetCharacter) do
            local _, baseSpeed = trollGetPartVelocity(basePart)
            local move = targetHumanoid.MoveDirection
            angle = angle + 100
            if baseSpeed < 50 then
                local offset = move * baseSpeed / 1.25
                moveAround(basePart, CFrame.new(0, 1.5, 0) + offset, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
                moveAround(basePart, CFrame.new(0, -1.5, 0) + offset, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
                moveAround(basePart, CFrame.new(2.25, 1.5, -2.25) + offset, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
                moveAround(basePart, CFrame.new(-2.25, -1.5, 2.25) + offset, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
            else
                local _, targetSpeed = trollGetPartVelocity(targetRoot)
                moveAround(basePart, CFrame.new(0, 1.5, targetHumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                moveAround(basePart, CFrame.new(0, -1.5, -targetHumanoid.WalkSpeed), CFrame.Angles(0, 0, 0))
                task.wait()
                moveAround(basePart, CFrame.new(0, 1.5, targetSpeed / 1.25), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                moveAround(basePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(-90), 0, 0))
                task.wait()
            end
        end

    end)

    trollCleanupFling()
    if not ok and camera and originalCameraSubject and originalCameraSubject.Parent then
        pcall(function() camera.CameraSubject = originalCameraSubject end)
    end
    return ok
end

local autoFlingMurdererEnabled = false
local autoFlingSheriffEnabled = false
local autoFlingCooldown = 5
local lastFlingMurdererTime = 0
local lastFlingSheriffTime = 0

TrollTab:AddButton({ Title = "Fling Murderer", Description = "Run the role fling sequence against the current murderer", ButtonText = "Fling", Callback = function()
    local target = getMurderer()
    if target then
        task.spawn(trollFlingPlayer, target)
    else
        EterniumUI:Notify({ Title = "Troll", Content = "No murderer found.", Style = "Warning", Duration = 2 })
    end
end })

TrollTab:AddToggle({ Title = "Auto Fling Murderer", Description = "Automatically target the murderer during active rounds", Flag = "AutoFlingMurderer", Default = false, Callback = function(state)
    autoFlingMurdererEnabled = state
    if state then lastFlingMurdererTime = tick() end
end })

TrollTab:AddButton({ Title = "Fling Sheriff", Description = "Run the role fling sequence against the current sheriff", ButtonText = "Fling", Callback = function()
    local target = getSheriff()
    if target then
        task.spawn(trollFlingPlayer, target)
    else
        EterniumUI:Notify({ Title = "Troll", Content = "No sheriff found.", Style = "Warning", Duration = 2 })
    end
end })

TrollTab:AddToggle({ Title = "Auto Fling Sheriff", Description = "Automatically target the sheriff during active rounds", Flag = "AutoFlingSheriff", Default = false, Callback = function(state)
    autoFlingSheriffEnabled = state
    if state then lastFlingSheriffTime = tick() end
end })

TrollTab:AddSection({ Title = "Player Fling" })

local playerHeadshotCache = {}
local selectedPlayerUsername = nil

local function getPlayerDropdownValues()
    local values = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(values, player.Name)
        end
    end
    table.sort(values, function(a, b)
        local playerA = Players:FindFirstChild(a)
        local playerB = Players:FindFirstChild(b)
        local nameA = playerA and playerA.DisplayName or a
        local nameB = playerB and playerB.DisplayName or b
        local foldedA = string.lower(nameA .. " " .. a)
        local foldedB = string.lower(nameB .. " " .. b)
        return foldedA < foldedB
    end)
    return values
end

local function getPlayerDropdownLabel(username)
    local player = Players:FindFirstChild(username)
    if not player then return tostring(username) end
    return string.format("%s (@%s)", player.DisplayName, player.Name)
end

local function getCachedPlayerHeadshot(username)
    local player = Players:FindFirstChild(username)
    return player and playerHeadshotCache[player.UserId] or nil
end

local function loadPlayerHeadshot(username)
    local player = Players:FindFirstChild(username)
    if not player then return nil end
    local cached = playerHeadshotCache[player.UserId]
    if cached then return cached end
    local ok, image = pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and type(image) == "string" then
        playerHeadshotCache[player.UserId] = image
        return image
    end
    return nil
end

local selectedPlayerDropdown = TrollTab:AddDropdown({
    Title = "Select Player",
    Description = "Choose a player by display name and username",
    Values = getPlayerDropdownValues(),
    Default = nil,
    Searchable = true,
    OptionHeight = 46,
    OptionImageSize = 32,
    DisplayValue = getPlayerDropdownLabel,
    OptionImage = getCachedPlayerHeadshot,
    LoadOptionImage = loadPlayerHeadshot,
    Callback = function(username)
        selectedPlayerUsername = username
    end,
})

local function refreshPlayerDropdown()
    if hubClosing or not selectedPlayerDropdown then return end
    local values = getPlayerDropdownValues()
    selectedPlayerDropdown:SetValues(values)
    if selectedPlayerUsername then
        local found = false
        for _, username in ipairs(values) do
            if username == selectedPlayerUsername then
                found = true
                break
            end
        end
        if not found then
            selectedPlayerUsername = nil
            selectedPlayerDropdown:Set(nil, true)
        end
    end
end

local playerListAddedConnection = Players.PlayerAdded:Connect(function()
    task.defer(refreshPlayerDropdown)
end)

local playerListRemovingConnection = Players.PlayerRemoving:Connect(function(player)
    playerHeadshotCache[player.UserId] = nil
    task.defer(refreshPlayerDropdown)
end)

TrollTab:AddButton({
    Title = "Fling Selected Player",
    Description = "Fling the player selected in the dropdown",
    ButtonText = "Fling",
    Callback = function()
        local username = selectedPlayerUsername or selectedPlayerDropdown.Value
        local target = username and Players:FindFirstChild(username)
        if not target or target == LocalPlayer then
            EterniumUI:Notify({ Title = "Troll", Content = "Select a player first.", Style = "Warning", Duration = 2 })
            return
        end
        if not trollIsRoundActive() then
            EterniumUI:Notify({ Title = "Troll", Content = "This can only be used during an active round.", Style = "Warning", Duration = 2 })
            return
        end
        if trollIsPlayerInLobby(target) then
            EterniumUI:Notify({ Title = "Troll", Content = "That player is in the lobby.", Style = "Warning", Duration = 2 })
            return
        end
        task.spawn(trollFlingPlayer, target)
    end,
})

local loopFlingPlayerEnabled = false
local loopFlingPlayerSession = 0
local loopFlingPlayerToggle

loopFlingPlayerToggle = TrollTab:AddToggle({
    Title = "Loop Fling Player",
    Description = "Repeatedly fling the selected player during an active round",
    Flag = "LoopFlingPlayer",
    Default = false,
    Callback = function(enabled)
        loopFlingPlayerEnabled = enabled == true
        loopFlingPlayerSession = loopFlingPlayerSession + 1
        local session = loopFlingPlayerSession
        if not loopFlingPlayerEnabled then return end

        local username = selectedPlayerUsername or selectedPlayerDropdown.Value
        local target = username and Players:FindFirstChild(username)
        if not target or target == LocalPlayer then
            loopFlingPlayerEnabled = false
            loopFlingPlayerToggle:Set(false, true)
            EterniumUI:Notify({ Title = "Troll", Content = "Select a player before enabling Loop Fling Player.", Style = "Warning", Duration = 3 })
            return
        end
        if not trollIsRoundActive() then
            loopFlingPlayerEnabled = false
            loopFlingPlayerToggle:Set(false, true)
            EterniumUI:Notify({ Title = "Troll", Content = "Loop Fling Player only works during an active round.", Style = "Warning", Duration = 3 })
            return
        end

        task.spawn(function()
            while loopFlingPlayerEnabled and loopFlingPlayerSession == session and not hubClosing do
                if selectedPlayerUsername ~= username then break end
                target = Players:FindFirstChild(username)
                if not target or target == LocalPlayer or target.Parent ~= Players then break end
                if not trollIsRoundActive() or trollIsPlayerInLobby(target) or trollIsSeated(target) then break end

                local targetCharacter = trollGetCharacter(target)
                local targetHumanoid = trollGetHumanoid(targetCharacter)
                local localHumanoid = getLocalHumanoid()
                if not targetHumanoid or targetHumanoid.Health <= 0 or not localHumanoid or localHumanoid.Health <= 0 then break end

                trollFlingPlayer(target, function()
                    return not loopFlingPlayerEnabled
                        or loopFlingPlayerSession ~= session
                        or hubClosing
                        or selectedPlayerUsername ~= username
                        or not trollIsRoundActive()
                        or target.Parent ~= Players
                        or LocalPlayer.Character ~= localHumanoid.Parent
                        or localHumanoid.Health <= 0
                end)
                task.wait(0.2)
            end

            if loopFlingPlayerSession == session then
                loopFlingPlayerEnabled = false
                loopFlingPlayerToggle:Set(false, true)
                if not hubClosing then
                    EterniumUI:Notify({ Title = "Troll", Content = "Loop Fling Player stopped.", Style = "Info", Duration = 2 })
                end
            end
        end)
    end,
})

local autoFlingConnection = RunService.Heartbeat:Connect(function()
    if hubClosing or EterniumWindow.Minimized or not trollIsRoundActive() then return end
    local now = tick()
    if autoFlingMurdererEnabled and now - lastFlingMurdererTime >= autoFlingCooldown then
        local target = getMurderer()
        if target and target.Character and not trollIsPlayerInLobby(target) then
            local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                lastFlingMurdererTime = now
                task.spawn(trollFlingPlayer, target)
            end
        end
    end
    if autoFlingSheriffEnabled and now - lastFlingSheriffTime >= autoFlingCooldown then
        local target = getSheriff()
        if target and target.Character and not trollIsPlayerInLobby(target) then
            local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
            local backpack = target:FindFirstChildOfClass("Backpack")
            if humanoid and humanoid.Health > 0 and (hasTool(target.Character, "gun") or hasTool(backpack, "gun")) then
                lastFlingSheriffTime = now
                task.spawn(trollFlingPlayer, target)
            end
        end
    end
end)

MiscTab:AddSection({ Title = "Role Tools" })
