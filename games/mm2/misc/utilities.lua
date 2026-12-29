local function miscSendChatMessage(message)
    pcall(function()
        local textChat = game:GetService("TextChatService")
        local channels = textChat:FindFirstChild("TextChannels")
        local general = channels and channels:FindFirstChild("RBXGeneral")
        if general then general:SendAsync(message) end
    end)
end

MiscTab:AddButton({ Title = "Expose Murderer", Description = "Send the detected murderer name to chat", ButtonText = "Send", Callback = function()
    local target = getMurderer()
    if target then
        miscSendChatMessage("Murderer is " .. target.Name)
    else
        EterniumUI:Notify({ Title = "Misc", Content = "No murderer found.", Style = "Warning", Duration = 2 })
    end
end })

MiscTab:AddButton({ Title = "Expose Sheriff", Description = "Send the detected sheriff name to chat", ButtonText = "Send", Callback = function()
    local target = getSheriff()
    if target then
        miscSendChatMessage("Sheriff is " .. target.Name)
    else
        EterniumUI:Notify({ Title = "Misc", Content = "No sheriff found.", Style = "Warning", Duration = 2 })
    end
end })

local miscSpectateMurderer = false
local miscSpectateSheriff = false
local miscActiveSpectateRole = nil
local miscSavedCameraSubject = nil
local miscHasSavedCameraSubject = false
local miscSpectateConnection = nil
local miscLastSpectateUpdate = 0
local miscLastSpectateTarget = nil

local function miscGetLivingHumanoid(player)
    local character = player and player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 or not humanoid.Parent then return nil end
    return humanoid
end

local function miscHasRoleTool(player, toolName)
    if not player then return false end
    local character = player.Character
    local backpack = player:FindFirstChildOfClass("Backpack")
    return hasTool(character, toolName) or hasTool(backpack, toolName)
end

local function miscFindSpectateTarget(role)
    local toolName = role == "Murderer" and "knife" or "gun"
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and miscGetLivingHumanoid(player) and miscHasRoleTool(player, toolName) then
            return player
        end
    end

    local cachedTarget
    if role == "Murderer" then
        cachedTarget = getMurderer()
    else
        cachedTarget = getSheriff()
    end
    if cachedTarget and cachedTarget ~= LocalPlayer and miscGetLivingHumanoid(cachedTarget) then
        return cachedTarget
    end

    return nil
end

local function miscGetSpectateTarget()
    local preferred = miscActiveSpectateRole
    local alternate = preferred == "Murderer" and "Sheriff" or "Murderer"
    local function enabled(role)
        return role == "Murderer" and miscSpectateMurderer or role == "Sheriff" and miscSpectateSheriff
    end

    if preferred and enabled(preferred) then
        local target = miscFindSpectateTarget(preferred)
        if target then return target end
    end
    if enabled(alternate) then
        local target = miscFindSpectateTarget(alternate)
        if target then
            miscActiveSpectateRole = alternate
            return target
        end
    end
    return nil
end

local function miscUpdateSpectate()
    if hubClosing or (not miscSpectateMurderer and not miscSpectateSheriff) then return end
    local now = tick()
    if miscLastSpectateUpdate > 0 and now - miscLastSpectateUpdate < 0.1 then return end
    miscLastSpectateUpdate = now

    local camera = workspace.CurrentCamera
    if not camera then return end

    local target = miscGetSpectateTarget()
    local subject = miscGetLivingHumanoid(target)
    if subject then
        miscLastSpectateTarget = target
        if camera.CameraSubject ~= subject then
            pcall(function() camera.CameraSubject = subject end)
        end
        return
    end

    miscLastSpectateTarget = nil
    local localSubject = miscGetLivingHumanoid(LocalPlayer)
    if localSubject and camera.CameraSubject ~= localSubject then
        pcall(function() camera.CameraSubject = localSubject end)
    end
end

local function miscRestoreSpectateCamera()
    local camera = workspace.CurrentCamera
    if camera then
        local subject = miscSavedCameraSubject
        local valid = subject and subject.Parent and subject:IsDescendantOf(game)
        if valid and subject:IsA("Humanoid") and subject.Health <= 0 then valid = false end
        if not valid then subject = miscGetLivingHumanoid(LocalPlayer) end
        if subject then pcall(function() camera.CameraSubject = subject end) end
    end
    miscSavedCameraSubject = nil
    miscHasSavedCameraSubject = false
    miscLastSpectateTarget = nil
end

local function miscSetupSpectate()
    if miscSpectateConnection then
        miscSpectateConnection:Disconnect()
        miscSpectateConnection = nil
    end

    if miscSpectateMurderer or miscSpectateSheriff then
        local camera = workspace.CurrentCamera
        if camera and not miscHasSavedCameraSubject then
            miscSavedCameraSubject = camera.CameraSubject
            miscHasSavedCameraSubject = true
        end
        miscLastSpectateUpdate = 0
        miscUpdateSpectate()
        miscSpectateConnection = RunService.RenderStepped:Connect(miscUpdateSpectate)
        return
    end

    miscRestoreSpectateCamera()
end

MiscTab:AddSection({ Title = "Quick Travel" })

local function miscTeleportToPlayer(target)
    local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    local localRoot = getRootPart()
    if targetRoot and localRoot then
        localRoot.CFrame = targetRoot.CFrame
        return true
    end
    return false
end

MiscTab:AddButton({ Title = "Teleport to Murderer", Description = "Teleport to the current murderer", ButtonText = "Go", Callback = function()
    if not miscTeleportToPlayer(getMurderer()) then
        EterniumUI:Notify({ Title = "Misc", Content = "Murderer not available.", Style = "Warning", Duration = 2 })
    end
end })

MiscTab:AddButton({ Title = "Teleport to Sheriff", Description = "Teleport to the current sheriff", ButtonText = "Go", Callback = function()
    if not miscTeleportToPlayer(getSheriff()) then
        EterniumUI:Notify({ Title = "Misc", Content = "Sheriff not available.", Style = "Warning", Duration = 2 })
    end
end })

MiscTab:AddButton({ Title = "Rejoin Server", Description = "Reconnect to this server instance", ButtonText = "Rejoin", Callback = function()
    requestRejoin(true)
end })

MiscTab:AddSection({ Title = "Movement & Protection" })

local miscAntiFlingEnabled = false
local miscAntiFlingGuards = {}
local miscAntiFlingOriginals = {}
local miscAntiFlingDescConnection = nil
local miscAntiFlingCharacterConnection = nil
local miscAntiFlingSafeCFrame = nil
local miscAntiFlingSafeTime = 0
local miscAntiFlingLastRecovery = 0
local miscAntiFlingCharacter = nil
local miscAntiFlingLastPosition = nil
local miscAntiFlingLastPositionTime = 0
local miscWalkFlingEnabled = false

local function miscIsLocalPart(part)
    if not part or not part.Parent then return false end
    if Players:GetPlayerFromCharacter(part.Parent) == LocalPlayer then return true end
    local character = LocalPlayer.Character
    return character ~= nil and part:IsDescendantOf(character)
end

local function miscGuardPart(part)
    if not part or miscAntiFlingGuards[part] or miscIsLocalPart(part) then return end
    pcall(function()
        miscAntiFlingOriginals[part] = {
            CanCollide = part.CanCollide,
            CustomPhysicalProperties = part.CustomPhysicalProperties,
        }
        part.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0, 0, 0)
    end)
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if hubClosing or not miscAntiFlingEnabled or not part.Parent or miscIsLocalPart(part) then
            if connection then connection:Disconnect() end
            miscAntiFlingGuards[part] = nil
            return
        end
        if EterniumWindow.Minimized or (EterniumFarmSettings and EterniumFarmSettings.On and EterniumState.farm.active) then return end
        pcall(function()
            part.AssemblyLinearVelocity = Vector3.zero
            part.AssemblyAngularVelocity = Vector3.zero
            part.CanCollide = false
        end)
    end)
    miscAntiFlingGuards[part] = connection
end

local function miscProtectLocalCharacter()
    if not miscAntiFlingEnabled or miscWalkFlingEnabled or hubClosing then return end
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then return end

    local now = os.clock()
    if character ~= miscAntiFlingCharacter then
        miscAntiFlingCharacter = character
        miscAntiFlingSafeCFrame = root.CFrame
        miscAntiFlingSafeTime = now
        miscAntiFlingLastPosition = root.Position
        miscAntiFlingLastPositionTime = now
    end

    local elapsed = now - miscAntiFlingLastPositionTime
    local positionSpike = elapsed > 0 and elapsed <= 0.25
        and (root.Position - miscAntiFlingLastPosition).Magnitude > math.max(12, 80 * elapsed)
    miscAntiFlingLastPosition = root.Position
    miscAntiFlingLastPositionTime = now

    local velocity = root.AssemblyLinearVelocity
    local angular = root.AssemblyAngularVelocity
    local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
    local velocitySpike = velocity.Magnitude > 95 or horizontalSpeed > 55 or angular.Magnitude > 65
    if positionSpike and not velocitySpike then
        miscAntiFlingSafeCFrame = root.CFrame
        miscAntiFlingSafeTime = now
    end
    if velocity.Magnitude < 55 and angular.Magnitude < 45 and humanoid.FloorMaterial ~= Enum.Material.Air then
        if now - miscAntiFlingSafeTime > 0.12 then
            miscAntiFlingSafeCFrame = root.CFrame
            miscAntiFlingSafeTime = now
        end
    end

    if (positionSpike or velocitySpike) and now - miscAntiFlingLastRecovery >= 0.12 then
        miscAntiFlingLastRecovery = now
        pcall(function()
            if miscAntiFlingSafeCFrame and now - miscAntiFlingSafeTime < 3 then
                root.CFrame = miscAntiFlingSafeCFrame
            end
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.Velocity = Vector3.zero
            root.RotVelocity = Vector3.zero
            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            miscAntiFlingLastPosition = root.Position
            miscAntiFlingLastPositionTime = now
        end)
    end
end

local function miscSetAntiFling(state)
    miscAntiFlingEnabled = state
    if state then
        miscAntiFlingCharacter = nil
        miscAntiFlingSafeCFrame = nil
        miscAntiFlingSafeTime = 0
        miscAntiFlingLastRecovery = 0
        miscAntiFlingLastPosition = nil
        miscAntiFlingLastPositionTime = 0
        if not miscAntiFlingCharacterConnection then
            miscAntiFlingCharacterConnection = RunService.Heartbeat:Connect(miscProtectLocalCharacter)
        end
        for _, item in ipairs(workspace:GetDescendants()) do
            if item:IsA("BasePart") and item.Name == "HumanoidRootPart" and not item.Anchored then
                miscGuardPart(item)
            end
        end
        if not miscAntiFlingDescConnection then
            miscAntiFlingDescConnection = workspace.DescendantAdded:Connect(function(item)
                if not miscAntiFlingEnabled or hubClosing then return end
                if item:IsA("BasePart") and item.Name == "HumanoidRootPart" then
                    task.delay(2, function()
                        if miscAntiFlingEnabled and item.Parent then miscGuardPart(item) end
                    end)
                end
            end)
        end
    else
        if miscAntiFlingDescConnection then
            miscAntiFlingDescConnection:Disconnect()
            miscAntiFlingDescConnection = nil
        end
        if miscAntiFlingCharacterConnection then
            miscAntiFlingCharacterConnection:Disconnect()
            miscAntiFlingCharacterConnection = nil
        end
        miscAntiFlingCharacter = nil
        miscAntiFlingSafeCFrame = nil
        miscAntiFlingSafeTime = 0
        miscAntiFlingLastRecovery = 0
        miscAntiFlingLastPosition = nil
        miscAntiFlingLastPositionTime = 0
        for part, connection in pairs(miscAntiFlingGuards) do
            if connection then pcall(function() connection:Disconnect() end) end
            local original = miscAntiFlingOriginals[part]
            if original and part and part.Parent then
                pcall(function()
                    part.CanCollide = original.CanCollide
                    part.CustomPhysicalProperties = original.CustomPhysicalProperties
                end)
            end
            miscAntiFlingGuards[part] = nil
            miscAntiFlingOriginals[part] = nil
        end
    end
end

MiscTab:AddToggle({ Title = "Anti-Fling", Description = "Reduce collisions and recover your character from extreme fling velocity", Flag = "MiscAntiFling", Default = false, Callback = miscSetAntiFling })

local miscWalkFlingSession = 0

local function miscStopWalkFling()
    miscWalkFlingSession = miscWalkFlingSession + 1
end

local function miscStartWalkFling()
    if not miscWalkFlingEnabled or hubClosing then return end
    miscWalkFlingSession = miscWalkFlingSession + 1
    local session = miscWalkFlingSession
    task.spawn(function()
        while miscWalkFlingEnabled and session == miscWalkFlingSession and not hubClosing do
            local character = LocalPlayer.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if root and humanoid and humanoid.Health > 0 then
                RunService.Heartbeat:Wait()
                pcall(function()
                    local velocity = root.AssemblyLinearVelocity
                    root.AssemblyLinearVelocity = velocity * 99999999 + Vector3.new(0, 99999999, 0)
                    RunService.RenderStepped:Wait()
                    root.AssemblyLinearVelocity = velocity
                    RunService.Stepped:Wait()
                    root.AssemblyLinearVelocity = velocity
                end)
            else
                RunService.Heartbeat:Wait()
            end
        end
    end)
end

MiscTab:AddToggle({ Title = "Walk Fling", Description = "Apply the reference movement fling while moving", Flag = "MiscWalkFling", Default = false, Callback = function(state)
    miscWalkFlingEnabled = state
    if state then
        miscStartWalkFling()
    else
        miscStopWalkFling()
    end
end })

local miscFloatEnabled = false
local miscFloatPart = nil
local miscFloatConnection = nil
local miscFloatInputConnections = {}
local miscFloatGui = nil
local miscFloatControls = { increase = false, decrease = false, isTyping = false }

local function miscStopFloat()
    miscFloatEnabled = false
    if miscFloatConnection then
        miscFloatConnection:Disconnect()
        miscFloatConnection = nil
    end
    for _, connection in ipairs(miscFloatInputConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(miscFloatInputConnections)
    if miscFloatPart then
        pcall(function() miscFloatPart:Destroy() end)
        miscFloatPart = nil
    end
    if miscFloatGui then
        pcall(function() miscFloatGui:Destroy() end)
        miscFloatGui = nil
    end
    miscFloatControls.increase = false
    miscFloatControls.decrease = false
    miscFloatControls.isTyping = false
end

local function miscCreateFloatGui()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end
    local gui = Instance.new("ScreenGui")
    gui.Name = "EterniumFloatControls"
    gui.ResetOnSpawn = false
    gui.Parent = playerGui
    miscFloatGui = gui
    local function makeButton(label, y, down, up)
        local button = Instance.new("TextButton")
        button.Name = "Float" .. label
        button.AnchorPoint = Vector2.new(1, 0.5)
        button.Position = UDim2.new(1, -24, y, 0)
        button.Size = UDim2.fromOffset(68, 44)
        button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        button.Text = label
        button.TextColor3 = Color3.new(1, 1, 1)
        button.TextScaled = true
        button.Font = Enum.Font.GothamBold
        button.AutoButtonColor = true
        button.Parent = gui
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = button
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.new(1, 1, 1)
        stroke.Thickness = 1
        stroke.Parent = button
        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then down() end
        end)
        button.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then up() end
        end)
        return button
    end
    makeButton("UP", 0.5, function() miscFloatControls.increase = true end, function() miscFloatControls.increase = false end)
    makeButton("DOWN", 0.65, function() miscFloatControls.decrease = true end, function() miscFloatControls.decrease = false end)
end

local function miscStartFloat()
    miscStopFloat()
    miscFloatEnabled = true
    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    if isMobile then
        miscCreateFloatGui()
    else
        table.insert(miscFloatInputConnections, UserInputService.TextBoxFocused:Connect(function()
            miscFloatControls.isTyping = true
        end))
        table.insert(miscFloatInputConnections, UserInputService.TextBoxFocusReleased:Connect(function()
            miscFloatControls.isTyping = false
        end))
        table.insert(miscFloatInputConnections, UserInputService.InputBegan:Connect(function(input, processed)
            if processed or miscFloatControls.isTyping then return end
            if input.KeyCode == Enum.KeyCode.E then miscFloatControls.increase = true end
            if input.KeyCode == Enum.KeyCode.Q then miscFloatControls.decrease = true end
        end))
        table.insert(miscFloatInputConnections, UserInputService.InputEnded:Connect(function(input)
            if input.KeyCode == Enum.KeyCode.E then miscFloatControls.increase = false end
            if input.KeyCode == Enum.KeyCode.Q then miscFloatControls.decrease = false end
        end))
    end
    miscFloatPart = Instance.new("Part")
    miscFloatPart.Name = "EterniumFloatPart"
    miscFloatPart.Size = Vector3.new(10, 2, 10)
    miscFloatPart.Transparency = 1
    miscFloatPart.Anchored = true
    miscFloatPart.CanCollide = true
    miscFloatPart.Parent = workspace
    miscFloatConnection = RunService.RenderStepped:Connect(function()
        if not miscFloatEnabled or not miscFloatPart or hubClosing then return end
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid then return end
        local rootHalf = root.Size.Y * 0.5
        local feetFromRoot
        if humanoid.RigType == Enum.HumanoidRigType.R6 then
            feetFromRoot = rootHalf + ((humanoid.HipHeight and humanoid.HipHeight > 0) and humanoid.HipHeight or 2)
        else
            feetFromRoot = rootHalf + (humanoid.HipHeight or 2)
        end
        local offset = feetFromRoot + miscFloatPart.Size.Y * 0.5
        if miscFloatControls.increase then offset = math.max(0, offset - 1.5) end
        if miscFloatControls.decrease then offset = offset + 1.5 end
        miscFloatPart.CFrame = CFrame.new(root.Position.X, root.Position.Y - offset, root.Position.Z)
    end)
end

MiscTab:AddToggle({ Title = "Float", Description = "Stand on an invisible platform; E/Q or mobile buttons adjust height", Flag = "MiscFloat", Default = false, Callback = function(state)
    if state then
        miscStartFloat()
    else
        miscStopFloat()
    end
end })

local function miscCleanup()
    if hubClosing then return end
    hubClosing = true
    autoFlingMurdererEnabled = false
    autoFlingSheriffEnabled = false
    loopFlingPlayerEnabled = false
    loopFlingPlayerSession = loopFlingPlayerSession + 1
    if loopFlingPlayerToggle then loopFlingPlayerToggle:Set(false, true) end
    if autoFlingConnection then autoFlingConnection:Disconnect(); autoFlingConnection = nil end
    if playerListAddedConnection then playerListAddedConnection:Disconnect(); playerListAddedConnection = nil end
    if playerListRemovingConnection then playerListRemovingConnection:Disconnect(); playerListRemovingConnection = nil end
    table.clear(playerHeadshotCache)
    trollCleanupFling()
    miscSpectateMurderer = false
    miscSpectateSheriff = false
    if miscSpectateConnection then
        miscSpectateConnection:Disconnect()
        miscSpectateConnection = nil
    end
    miscRestoreSpectateCamera()
    miscSetAntiFling(false)
    miscWalkFlingEnabled = false
    miscStopWalkFling()
    miscStopFloat()
    if EterniumState.noclipConn then
        EterniumState.noclipConn:Disconnect()
        EterniumState.noclipConn = nil
    end
    EterniumMovementSettings.Noclip = false
    if not EterniumState.farm.active then setNoClip(false) end
end

EterniumWindow._EterniumCleanup = miscCleanup


