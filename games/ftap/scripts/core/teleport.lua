                                    local notificationCooldown = tbl16.NotificationCooldown

                                    if tick() - notificationCooldown >= n37 then
                                        tbl16.NotificationCooldown = tick()
                                        fn18("Player: " .. v24 .. "\nStatus: Line lag stopped", "Line Lag Ended")
                                    end
                                end
                            end)
                        end
                    end

                    tbl12.QueueTeleport = function(antiLag, reload)
                        local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
                        if type(queue) ~= "function" then
                            if reload then fn18("This executor does not support queue_on_teleport") end
                            return false
                        end
                        if reload and not reloadPath then
                            fn18("Local reload is unavailable: file persistence failed")
                            return false
                        end
                        local source = string.format([[
repeat task.wait() until game:IsLoaded()
local player = game:GetService("Players").LocalPlayer
if not player then return end
local scripts = player:WaitForChild("PlayerScripts", 15)
if scripts then
    for _, name in ipairs({"CharacterAndBeamMove", "StickyPartsTouchDetection"}) do
        local item = scripts:WaitForChild(name, 10)
        if item then item.Enabled = not %s end
    end
end
if %s then
    local env = getgenv and getgenv() or _G
    env.EterniumRunning = false
    env.EterniumStarting = false
    local source = assert(readfile, "readfile unavailable")(%q)
    local run, message = loadstring(source, "@Eternium")
    assert(run, message)
    run()
end
]], tostring(antiLag == true), tostring(reload == true), reloadPath or "")
                        local ok, err = pcall(queue, source)
                        if not ok then fn18("Unable to queue teleport: " .. tostring(err)) end
                        return ok
                    end

                    tbl12.Rejoin = function(arg, arg2)
                        if not jobId or jobId == "" then
                            fn18("Job ID not found! This might be because your executor is protecting you from other people joining your server. Couldn't rejoin")
                            return
                        end
                        tbl12.QueueTeleport(arg, arg2)

                        if #tbl7.PlayerList <= 1 then
                            localPlayer:Kick("\nRejoining...")
                            task.wait()
                            TeleportService:Teleport(placeId, localPlayer)
                        else
                            TeleportService:TeleportToPlaceInstance(placeId, jobId, localPlayer)
                        end
                    end

                    tbl10.Compact = function(arg)
                        local items = {}
                        local tail = 0

                        for i = arg.Head, arg.Tail do
                            local v24 = arg.Items[i]

                            if v24 then
                                tail += 1
                                items[tail] = v24
                            end
                        end

                        arg.Items = items
                        arg.Head = 1
                        arg.Tail = tail
                    end

                    tbl10.Enqueue = function(arg, arg2, arg3, arg4)
                        if not (arg and arg2 and arg3) then
                            return
                        end
                        arg4 = arg4 or arg
                        local tbl16 = tbl10.Workers[arg]

                        if not tbl16 then
                            tbl16 = { Items = {}, Pending = {}, Head = 1, Tail = 0, Running = false }
                            tbl10.Workers[arg] = tbl16
                        end

                        local n36 = tbl10.Generations[arg4] or 0
                        local v24 = tbl16.Pending[arg3]
                        if v24 and v24.Owner == arg4 and v24.Epoch == tbl10.Epoch and v24.Generation == n36 then
                            return
                        end
                        local tbl17 = { Callback = arg2, Player = arg3, Owner = arg4, Epoch = tbl10.Epoch, Generation = n36 }
                        tbl16.Tail = tbl16.Tail + 1
                        tbl16.Items[tbl16.Tail] = tbl17
                        tbl16.Pending[arg3] = tbl17
                        if tbl16.Running then
                            return
                        end
                        tbl16.Running = true

                        task.spawn(function()
                            while not flag11 do
                                local v25 = tbl16.Items[tbl16.Head]

                                if v25 then
                                    tbl16.Items[tbl16.Head] = nil
                                    tbl16.Head = tbl16.Head + 1
                                    local flag12 = v25.Epoch == tbl10.Epoch

                                    if flag12 then
                                        flag12 = v25.Generation == (tbl10.Generations[v25.Owner] or 0)
                                    end

                                    if flag12 and v25.Player.Parent then
                                        local ok, result = pcall(v25.Callback, v25.Player)

                                        if not ok then
                                        end

                                        task.wait()
                                    end

                                    if tbl16.Pending[v25.Player] == v25 then
                                        tbl16.Pending[v25.Player] = nil
                                    end

                                    if tbl16.Head > 128 and tbl16.Head > tbl16.Tail / 2 then
                                        tbl10.Compact(tbl16)
                                    end

                                    continue
                                end

                                break
                            end

                            tbl16.Items = {}
                            tbl16.Pending = {}
                            tbl16.Head = 1
                            tbl16.Tail = 0
                            tbl16.Running = false
                        end)
                    end

                    tbl10.Cancel = function(arg)
                        tbl10.Generations[arg] = (tbl10.Generations[arg] or 0) + 1
                    end

                    tbl10.CancelAll = function()
                        tbl10.Epoch = tbl10.Epoch + 1

                        for _, worker in pairs(tbl10.Workers) do
                            worker.Pending = {}
                        end
                    end

                    tbl12.IsTerminalDisconnect = function()
                        local ok, result = pcall(GuiService.GetErrorCode, GuiService)

                        if not ok then
                            ok, result = pcall(GuiService.GetErrorType, GuiService)
                        end

                        if not ok then
                            return false
                        end
                        local value

                        if typeof(result) == "EnumItem" then
                            value = result.Value
                        else
                            value = tonumber(result)
                        end

                        return value ~= nil and value >= Enum.ConnectionError.DisconnectErrors.Value and value < Enum.ConnectionError.PlacelaunchErrors.Value
                    end

                    tbl12.TweenFOV = function(arg, arg2)
                        if tween then
                            tween:Cancel()
                            tween = nil
                        end

                        local n36 = math.clamp(arg, 1, 120)
                        tween = TweenService:Create(currentCamera, TweenInfo.new(arg2 or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = n36 })
                        tween:Play()
                        return tween
                    end
                end

                do
                    tbl12.SetFOV = function(arg, arg2)
                        if arg2 then
                            tbl9.ZoomFOV = math.clamp(arg, tbl9.ZoomMinFOV, tbl9.ZoomMaxFOV)
                            return tbl12.TweenFOV(tbl9.ZoomFOV, 0.2)
                        end
                        fieldOfView = math.clamp(arg, 30, 120)
                        if not tbl8.Zoom then
                            return tbl12.TweenFOV(fieldOfView, 0.25)
                        end
                    end

                    tbl12.UpdateZoomCamera = function(arg)
                        if flag11 then
                            pcall(function()
                                RunService:UnbindFromRenderStep("RSCZoom")
                            end)

                            return
                        end

                        if not tbl8.Zoom or currentCamera.CameraType == Enum.CameraType.Scriptable then
                            cFrame = nil
                            return
                        end
                        local cFrame2 = currentCamera.CFrame
                        if not cFrame then
                            cFrame = cFrame2
                            return
                        end
                        cFrame = cFrame:Lerp(cFrame2, math.clamp(1 - math.exp(-(tbl9.ZoomCameraSmoothness or 14) * (arg or 0.016666666666666666)), 0, 1))
                        currentCamera.CFrame = cFrame
                    end

                    pcall(function()
                        RunService:UnbindFromRenderStep("RSCZoom")
                    end)

                    do
                        local v24 = nil
                        local v25 = nil
                        local v26 = nil
                        local v27 = nil
                        local v28 = nil
                        local v29 = nil

                        local function createPart(name)
                            local part4 = Instance.new("Part")
                            part4.Name = name
                            part4.Anchored = true
                            part4.CanCollide = false
                            part4.CanQuery = false
                            part4.CanTouch = false
                            local smoothPlastic = Enum.Material.SmoothPlastic
                            part4.CastShadow = false
                            part4.Transparency = 0.5
                            part4.Material = smoothPlastic
                            part4.Parent = workspace
                            return part4
                        end

                        local function fn21(arg, arg2, arg3)
                            local v30 = createPart(arg)
                            v30.Size = Vector3.one * 0.05
                            v30.Transparency = 1
                            local tbl16 = {}
                            local tbl17 = {}

                            for i = 1, 3 do
                                local tbl18 = {}

                                for i2 = 1, 24 do
                                    local n36 = (i2 - 1) / 24 * 3.1415926535897931 * 2
                                    local n37 = math.cos(n36) * arg2
                                    local n38 = math.sin(n36) * arg2
                                    local attachment = Instance.new("Attachment", v30)
                                    local vector

                                    if i == 1 then
                                        vector = Vector3.new(n37, n38, 0)
                                    elseif i == 2 then
                                        vector = Vector3.new(n37, 0, n38)
                                    else
                                        vector = Vector3.new(0, n37, n38)
                                    end

                                    attachment.Position = vector
                                    tbl18[i2] = attachment
                                    tbl16[#tbl16 + 1] = { attachment, i, n36 }
                                end

                                for i2 = 1, 24 do
                                    local beam = Instance.new("Beam", v30)
                                    local v31 = tbl18[i2]
                                    local v32 = tbl18[i2 % 24 + 1]
                                    beam.Attachment0 = v31
                                    beam.Attachment1 = v32
                                    local colorSequence = ColorSequence.new(arg3)
                                    local numberSequence = NumberSequence.new(0.5)
                                    beam.Color = colorSequence
                                    beam.Transparency = numberSequence
                                    local wrap = Enum.TextureMode.Wrap
                                    beam.Texture = tbl7.LineTypes.Dots
                                    beam.TextureMode = wrap
                                    beam.TextureLength = 0.75
                                    beam.Width0 = 0.12
                                    beam.Width1 = 0.12
                                    beam.FaceCamera = true
                                    tbl17[#tbl17 + 1] = beam
                                end
                            end

                            return v30, tbl16, tbl17
                        end

                        tbl12.UpdateAuraVisuals = function()
                            local v30
                            v30, v30 = tbl12.Char()
                            if not v30 then
                                return
                            end

                            if v24 then
                                v24.CFrame = CFrame.new(v30.Position)
                            end

                            if v25 then
                                v25.CFrame = CFrame.new(v30.Position)
                            end
                        end

                        tbl12.UpdateAuraVisualSettings = function()
                            local function fn22(arg, arg2, arg3, arg4)
                                local v30 = ipairs
                                arg2 = arg2 or {}

                                for _, v31 in v30(arg2) do
                                    v31.Color = ColorSequence.new(arg4)
                                end

                                local v31 = ipairs
                                arg = arg or {}

                                for _, v32 in v31(arg) do
                                    local n36 = math.cos(v32[3]) * arg3
                                    local n37 = math.sin(v32[3]) * arg3
                                    local v33 = v32[1]
                                    local vector

                                    if v32[2] == 1 then
                                        vector = Vector3.new(n36, n37, 0)
                                    elseif v32[2] == 2 then
                                        vector = Vector3.new(n36, 0, n37)
                                    else
                                        vector = Vector3.new(0, n36, n37)
                                    end

                                    v33.Position = vector
                                end
                            end

                            fn22(v26, v27, tbl9.AuraDistance, tbl7.AuraVisualSettings.AuraColor)
                            fn22(v28, v29, tbl9.ToyAuraDistance, tbl7.AuraVisualSettings.ToyAuraColor)
                        end

                        tbl12.RefreshAuraVisuals = function()
                            if v24 then
                                v24:Destroy()
                                v24 = nil
                            end

                            if v25 then
                                v25:Destroy()
                                v25 = nil
                            end

                            v26 = nil
                            v27 = nil
                            v28 = nil
                            v29 = nil

                            if tbl8.AuraVisualizer and tbl8.Aura then
                                local AuraRadius, v30, v31 = fn21("AuraRadius", tbl9.AuraDistance, tbl7.AuraVisualSettings.AuraColor)
                                v24 = AuraRadius
                                v26 = v30
                                v27 = v31
                            end

                            if tbl8.ToyAuraVisualizer and tbl8.ToyAuras then
                                local ToyAuraRadius, v30, v31 = fn21("ToyAuraRadius", tbl9.ToyAuraDistance, tbl7.AuraVisualSettings.ToyAuraColor)
                                v25 = ToyAuraRadius
                                v28 = v30
                                v29 = v31
                            end

                            tbl12.UpdateAuraVisualSettings()
                            tbl12.UpdateAuraVisuals()
                            local setRuntimeConnection = tbl12.SetRuntimeConnection
                            local renderStepped = RunService.RenderStepped
                            local v30 = v24
                            local v31

                            if v24 then
                                v31 = v30
                            else
                                v31 = v25
                            end

                            setRuntimeConnection("AuraVisuals", renderStepped, v31, tbl12.UpdateAuraVisuals)
                        end
                    end
                end

                tbl12.ClearAuraVisuals = function()
                    local v24 = tbl8
                    tbl8.AuraVisualizer = false
                    v24.ToyAuraVisualizer = false
                    tbl12.RefreshAuraVisuals()
                end

                tbl12.Ragdoll = function(arg)
                    if not arg or not arg.Parent or tbl7.States.Ragdolling then
                        return
                    end
                    local head = arg:FindFirstChild("Head")
                    local torso = head and arg:FindFirstChild("Torso")
                    local humanoid = torso and arg:FindFirstChild("Humanoid")
                    humanoid = humanoid and humanoid:FindFirstChild("Ragdolled")

                    if humanoid and humanoid.Value == false then
                        tbl7.States.Ragdolling = true
                        local ragdollRSC = v17:FindFirstChild("RagdollRSC") or tbl12.SpawnToy("PalletLightBrown")
                        local soundPart = ragdollRSC and ragdollRSC:WaitForChild("SoundPart", 0.5)
                        local main = soundPart and ragdollRSC:WaitForChild("Main", 0.5)
                        if not main or not tbl12.SNO(soundPart) then
                            tbl7.States.Ragdolling = false
                            return tbl12.DestroyToy(ragdollRSC)
                        end
                        ragdollRSC.Name = "RagdollRSC"

                        for _, child in pairs(ragdollRSC:GetChildren()) do
                            if child:IsA("BasePart") then
                                child.CanCollide = false
                            end
                        end

                        if not main:FindFirstChild("RagdollBP") then
                            local bodyPosition = Instance.new("BodyPosition")
                            bodyPosition.Name = "RagdollBP"
                            bodyPosition.D = 1500
                            bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                            bodyPosition.Position = Vector3.new(0, 100000, 0)
                            bodyPosition.Parent = main
                        end

                        local now3 = tick()

                        while true do
                            soundPart.Position = torso.Position
                            soundPart.Velocity = Vector3.new(0, -10, 0)
                            task.wait(0.1)
                            if not (humanoid.Value or not main.Parent or not arg.Parent or not head:FindFirstChild("PartOwner") or tick() - now3 > 0.5) then
                                continue
                            end
                            break
                        end

                        tbl7.States.Ragdolling = false
                        return humanoid.Value
                    end
                end

                tbl12.RemoveSticky = function(arg, arg2)
                    if not arg or not arg.Parent then
                        return
                    end

                    for _, v24 in pairs(arg:QueryDescendants("BasePart")) do
                        if v24.Parent then
                            for _, v25 in pairs(v24:GetConnectedParts()) do
                                if v25.Name == "StickyPart" then
                                    for _, child in pairs(v25:GetChildren()) do
                                        if child:IsA("TouchInterest") then
                                            child:Destroy()
                                        end
                                    end

                                    local parent2 = v25.Parent and tbl12.FindNicePart(v25.Parent)

                                    if parent2 then
                                        if not parent2:IsDescendantOf(workspace.PlotItems) then
                                            tbl12.Grab(parent2)
                                        end
                                    end
                                end
                            end
                        end
                    end

                    if arg2 then
                        return
                    end
                    local playerFromCharacter = getPlayerFromCharacter(arg)
                    if not playerFromCharacter then
                        return
                    end
                    local v24 = tbl12.GetInventory(playerFromCharacter)
                    if not v24 then
                        return
                    end
                    local humanoidRootPart = arg:FindFirstChild("HumanoidRootPart") or arg:FindFirstChild("Torso")
                    if not humanoidRootPart then
                        return
                    end

                    for _, v25 in v24:GetChildren() do
                        if v25:IsA("Model") then
                            local position = humanoidRootPart.Position

                            if (v25:GetPivot().Position - position).Magnitude < 10 then
                                local v26 = tbl12.FindNicePart(v25)

                                if v26 then
                                    tbl12.ToggleCollisions(v25, false)
                                    tbl12.Grab(v26)

                                    if not v25:FindFirstChild("StickyPart") then
                                        if not v26:FindFirstChild("RscBV") then
                                            local bodyVelocity2 = Instance.new("BodyVelocity")
                                            bodyVelocity2.Velocity = Vector3.new(0, -50000, 0)
                                            bodyVelocity2.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                            bodyVelocity2.Name = "RscBV"
                                            bodyVelocity2.Parent = v26
                                        end

                                        tbl12.PivotTo(v25, CFrame.new(0, -50000, 0))
                                        task.delay(1, tbl12.RNO, v26)
                                    end
                                end
                            end
                        end
                    end
                end

                tbl12.BreakLimb = function(arg, arg2)
                    local flag12 = arg == localPlayer
                    if flag12 and tbl8.GucciAntiGrab then
                        return fn18("Can't break limbs while in Gucci!")
                    end
                    local v24, v25, v26 = tbl12.Char(arg)
                    local ragdolled = v26 and v26:FindFirstChild("Ragdolled")
                    if not (v25 and v26 and v26.Health ~= 0 and ragdolled) then
                        return
                    end
                    local children = v24:GetChildren()
                    local flag13 = false

                    for _, child in ipairs(children) do
                        if child:IsA("BasePart") then
                            if child.Name:find("Arm") and (arg2 == "Arms" or arg2 == "All") or child.Name:find("Leg") and (arg2 == "Legs" or arg2 == "All") then
                                flag13 = true
                                break
                            end
                        end
                    end

                    if not flag13 then
                        return
                    end

                    if flag12 then
                        tbl11.RagdollRemote:FireServer(v25, 0.35)
                        local now3 = tick()

                        while true do
                            task.wait()
                            if not (ragdolled.Value or tick() - now3 > 0.5) then
                                continue
                            end
                            break
                        end
                    elseif not (tbl12.SNO(v25) and tbl12.Ragdoll(v24)) then
                        return
                    end

                    if not ragdolled.Value then
                        return
                    end
                    local cFrame2 = v25.CFrame

                    for _, child in ipairs(children) do
                        if child:IsA("BasePart") then
                            if child.Name:find("Arm") and (arg2 == "Arms" or arg2 == "All") then
                                tbl12.Teleport(child, CFrame.new(0, -100000, 0))
                            elseif child.Name:find("Leg") and (arg2 == "Legs" or arg2 == "All") then
                                tbl12.Teleport(child, CFrame.new(0, -100000, 0))
                            end
                        end
                    end

                    task.wait(0.15)
                    if not v25.Parent then
                        return
                    end

                    if flag12 then
                        tbl12.Grab(v25)
                        task.wait()

                        for _, v27 in children, nil, nil do
                            if v27.Parent then
                                tbl12.ResetVelocity(v27)
                            end
                        end

                        tbl11.RagdollRemote:FireServer(v25, 0)
                    else
                        workspace.FallenPartsDestroyHeight = -10000
                        tbl12.Teleport(v25, CFrame.new(0, -11000, 0))
                        task.wait()
                        local v27 = workspace
                        local fallenPartsDestroyHeight2

                        if tbl8.DestroyVoid then
                            fallenPartsDestroyHeight2 = (0 / 0)
                        else
                            fallenPartsDestroyHeight2 = -100
                        end

                        v27.FallenPartsDestroyHeight = fallenPartsDestroyHeight2

                        if v25.Parent then
                            tbl12.Teleport(v25, cFrame2)

                            for _, v28 in children, nil, nil do
                                if v28.Parent then
                                    tbl12.ResetVelocity(v28)
                                end
                            end

                            RunService.Heartbeat:Wait()

                            for _, v28 in children, nil, nil do
                                if v28.Parent then
                                    tbl12.ResetVelocity(v28)
                                end
                            end

                            if v25.Parent then
                                tbl12.RNO(v25)
                            end
                        end
                    end
                end

                tbl12.UpdateWalkSpeed = function(arg)
                    local v24, v25, v26 = tbl12.Char()
                    local humanoidCreature = parent and parent:FindFirstChild("HumanoidCreature")

                    if v26 and v26.Parent and v26.Health > 0 then
                        if humanoidCreature then
                            humanoidCreature.WalkSpeed = tbl9.WalkSpeed
                            return
                        end

                        if v26.MoveDirection.Magnitude > 0 then
                            v24:TranslateBy(v26.MoveDirection * tbl9.WalkSpeed * arg)
                        end
                    end
                end

                tbl12.UpdateFlight = function()
                    local v24, v25, v26 = tbl12.Char()

                    if not (v24 and v25 and v26 and v26.Health > 0) then
                        if bodyVelocity or bodyGyro then
                            tbl12.StopFly()
                        end

                        return
                    end

                    if not bodyVelocity or bodyVelocity.Parent ~= v25 or not bodyGyro or bodyGyro.Parent ~= v25 then
                        tbl12.StopFly()
                        tbl12.StartFly(v25)
                    end

                    if not v26.Sit then
                        v26.PlatformStand = true
                    end

                    local n36 = 0

                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                        n36 = 1
                    end

                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                        n36 -= 1
                    end

                    local n37 = 0

                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                        n37 = -1
                    end

                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                        n37 += 1
                    end

                    local n38 = 0

                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        n38 = 2
                    end

                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                        n38 -= 2
                    end

                    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
                        local v27 = v23
                        local ControlModule

                        if v23 then
                            ControlModule = v27
                        else
                            ControlModule = require(localPlayer.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
                        end

                        v23 = ControlModule
                        local moveVector = v23:GetMoveVector()
                        n37 += moveVector.X
                        n36 -= moveVector.Z

                        if v26.Jump then
                            n38 += 2
                        end
                    end

                    local n39 = currentCamera.CFrame.RightVector * n37 + currentCamera.CFrame.LookVector * n36 + Vector3.new(0, n38, 0)

                    if n39.Magnitude > 1 then
                        n39 = n39.Unit
                    end

                    local v27 = bodyVelocity
                    local velocity = bodyVelocity.Velocity
                    local lerp = velocity.Lerp
                    local n40 = n39 * tbl9.FlightSpeed * 50
                    local n41

                    if n39.Magnitude > 0 then
                        n41 = 0.22
                    else
                        n41 = 0.12
                    end

                    v27.Velocity = lerp(velocity, n40, n41)
                    bodyGyro.CFrame = currentCamera.CFrame
                end

                do
                    local v24 = nil
                    local flag12 = nil
                    local n36 = nil
                    local num = nil
                    local n37 = nil
                    local n38 = 0
                    tbl12.DesyncSupported = type(sethiddenproperty) == "function" and type(setfflag) == "function" and type(getfflag) == "function"

                    local function fn21(arg)
                        for _, v25 in ipairs({ tostring(arg), arg }) do
                            pcall(setfflag, "S2PhysicsSenderRate", v25)
                            local ok, result = pcall(getfflag, "S2PhysicsSenderRate")
                            if ok and tonumber(result) == arg then
                                return true
                            end
                        end

                        return false
                    end

                    local function fn22()
                        n38 += 1

                        if v24 and v24.Parent then
                            pcall(sethiddenproperty, v24, "PhysicsRepRootPart", nil)
                        end

                        v24 = nil
                        flag12 = false
                        n36 = 0
                    end

                    local function fn23()
                        tbl12.SetDesync(false)
                        local desyncT = toggles.DesyncT

                        if desyncT then
                            desyncT:SetValue(false)
                        end
                    end

                    tbl12.UpdateDesync = function()
                        if flag11 or not tbl8.Desync then
                            return
                        end
                        local now3 = os.clock()

                        if n37 <= now3 then
                            n37 = now3 + 1
                            local ok, result = pcall(getfflag, "S2PhysicsSenderRate")
                            if (not ok or tonumber(result) ~= 1000) and not fn21(1000) then
                                return fn23()
                            end
                        end

                        local v25, v26, v27 = tbl12.Char()
                        local flag13 = v25 ~= localPlayer.Character
                        local flag14

                        if flag13 then
                            flag14 = flag13
                        else
                            flag14 = not (v25 and v25.Parent and v26 and v27 and v27.Health > 0)
                        end

                        if flag14 then
                            if v24 then
                                fn22()
                            end

                            return
                        end

                        if v26 ~= v24 then
                            fn22()
                            v24 = v26
                            n36 = now3 + 0.14
                        end

                        if flag12 then
                            return
                        end

                        if now3 < n36 then
                            if not pcall(sethiddenproperty, v24, "PhysicsRepRootPart", v24) then
                                return fn23()
                            end
                            return
                        end

                        flag12 = true
                        local v28 = v24
                        local v29 = n38
                        if not pcall(sethiddenproperty, v28, "PhysicsRepRootPart", nil) then
                            return fn23()
                        end
                        task.wait(0.1)
                        if v29 ~= n38 or flag11 or not tbl8.Desync or v28 ~= v24 then
                            return
                        end

                        if not v28.Parent or v25 ~= localPlayer.Character or v27.Health <= 0 then
                            return fn22()
                        end

                        if not pcall(sethiddenproperty, v28, "PhysicsRepRootPart", v28) then
                            return fn23()
                        end
                        flag12 = false
                        n36 = os.clock() + 0.14
                    end

                    tbl12.SetDesync = function(arg)
                        local desync = arg == true and not flag11 and tbl12.DesyncSupported == true
                        if tbl8.Desync == desync then
                            return
                        end
                        tbl12.SetRuntimeConnection("Desync", nil, false)
                        tbl8.Desync = desync

                        if desync then
                            local ok, result = pcall(getfflag, "S2PhysicsSenderRate")

                            if ok and tonumber(result) then
                                num = tonumber(result)
                            end

                            if num == nil then
                                return fn23()
                            end
                            n37 = os.clock() + 1
                            if not fn21(1000) then
                                return fn23()
                            end
                        else
                            fn22()

                            if num ~= nil then
                                fn21(num)
                            end
                        end

                        tbl12.SetRuntimeConnection("Desync", RunService.Heartbeat, desync, tbl12.UpdateDesync)
                    end
                end
            end

            do
                do
                    do
                        local lookFigures = {
                            Enabled = false,
                            Preview = true,
                            Figure = "Sideways",
                            Clock = 0,
                            Cycle = 0,
                        }

                        local look = ReplicatedStorage.CharacterEvents.Look
                        tbl7.LookFigures = lookFigures

                        tbl12.ClearLookFigureCharacter = function()
                            if lookFigures.Root and lookFigures.Root.Parent then
                                lookFigures.Root.C0 = lookFigures.Saved[2]
                            end

                            local v23 = lookFigures
                            local v24 = lookFigures
                            lookFigures.Character = nil
                            v23.Root = nil
                            v24.Saved = nil
                        end

                        tbl12.UpdateLookFigures = function(arg)
                            if flag11 or not lookFigures.Enabled then
                                return
                            end
                            local v23, rootJoint, v24 = tbl12.Char()
                            local torso = v23 and v23:FindFirstChild("Torso")
                            local neck = torso and torso:FindFirstChild("Neck")
                            rootJoint = rootJoint and rootJoint:FindFirstChild("RootJoint")
                            torso = torso and torso:FindFirstChild("Right Shoulder")
                            if not (v24 and v24.Health > 0 and neck and rootJoint and torso) then
                                return tbl12.ClearLookFigureCharacter()
                            end

                            if lookFigures.Character ~= v23 or lookFigures.Root ~= rootJoint then
                                tbl12.ClearLookFigureCharacter()
                                local v25 = lookFigures
                                local v26 = lookFigures
                                local saved = { neck.C0, rootJoint.C0, torso.C0 }
                                lookFigures.Character = v23
                                v25.Root = rootJoint
                                v26.Saved = saved
                            end

                            local cframe = CFrame.Angles
                            local n36

                            if lookFigures.Figure == "Upside Down" then
                                n36 = 3.1415926535897931
                            else
                                n36 = 1.5707963267948966
                            end

                            local v25 = lookFigures.Saved[2]
                            local n37 = cframe(0, 0, n36) * v25
                            local v26

                            if lookFigures.Preview then
                                v26 = n37
                            else
                                v26 = lookFigures.Saved[2]
                            end

                            if rootJoint.C0 ~= v26 then
                                rootJoint.C0 = v26
                            end

                            lookFigures.Clock = lookFigures.Clock + arg
                            if lookFigures.Clock < 0.05 then
                                return
                            end
                            local v27 = lookFigures
                            local cycle = lookFigures.Cycle % 20 + 1
                            lookFigures.Clock = lookFigures.Clock % 0.05
                            v27.Cycle = cycle
                            look:FireServer(lookFigures.Saved[1], n37, lookFigures.Saved[3], "high")

                            if lookFigures.Cycle % 5 == 0 then
                                look:FireServer(lookFigures.Saved[1], n37, lookFigures.Saved[3], "medium")
                            end

                            if lookFigures.Cycle % 10 == 0 then
                                look:FireServer(lookFigures.Saved[1], n37, lookFigures.Saved[3], "low")
                            end

                            if lookFigures.Cycle == 20 then
                                look:FireServer(lookFigures.Saved[1], n37, lookFigures.Saved[3], "lowest")
                            end
                        end

                        tbl12.SetLookFigures = function(arg)
                            local enabled = arg and not flag11
                            if lookFigures.Enabled == enabled then
                                return
                            end
                            lookFigures.Enabled = enabled
                            local antiLag = toggles.AntiLag

                            if enabled then
                                lookFigures.AntiLag = antiLag.Value

                                if not antiLag.Value then
                                    antiLag:SetValue(true)
                                end

                                antiLag:SetDisabled(true)
                                tbl12.UpdateLookFigures(0)
                            else
                                local saved = lookFigures.Character == localPlayer.Character and lookFigures.Saved
                                tbl12.ClearLookFigureCharacter()
                                local v23 = lookFigures
                                lookFigures.Clock = 0
                                v23.Cycle = 0

                                if saved then
                                    for _, v24 in ipairs({ "high", "medium", "low", "lowest" }) do
                                        look:FireServer(saved[1], saved[2], saved[3], v24)
                                    end
                                end

                                antiLag:SetDisabled(false)

                                if antiLag.Value ~= lookFigures.AntiLag then
                                    antiLag:SetValue(lookFigures.AntiLag)
                                end

                                lookFigures.AntiLag = nil
                            end

                            tbl12.SetRuntimeConnection("LookFigures", RunService.Heartbeat, enabled, tbl12.UpdateLookFigures)
                        end
                    end

                    tbl12.AntiGrab = function()
                        if flag11 then
                            return
                        end

                        if isHeld.Value and tbl8.AntiGrab and not tbl7.States["Anti Grab"] then
                            tbl11.Struggle:FireServer()
                            local v23, v24, v25 = tbl12.Char()
                            local torso = v23 and v23:FindFirstChild("Torso")
                            local neck = torso and torso:FindFirstChild("Neck")
                            if not (v25 and torso) then
                                return
                            end
                            v25.RequiresNeck = false
                            v25.AutoRotate = false
                            tbl12.ResetVelocity(v24 or torso)
                            local position = torso.Position
                            local lookVector = torso.CFrame.LookVector
                            local unit = Vector3.new(lookVector.X, 0, lookVector.Z).Unit
                            tbl7.States["Anti Grab"] = true
                            local flag12 = tbl9.AGType == "Escapes Anything, but buggy"
                            local sit = tbl9.AGType == "Anti-Kill"
                            local flag13 = tbl9.AGType == "No Ragdoll"

                            if flag12 then
                                task.spawn(tbl12.ExtraEscape)
                            end

                            local now3 = tick()
                            local connection = nil
                            local n36 = tick() + 0.033333333333333333
                            local n37 = 0

                            connection = RunService.RenderStepped:Connect(function(deltaTime)
                                local now4 = tick()

                                if now4 >= n36 then
                                    tbl11.Struggle:FireServer()
                                    n36 = now4 + 0.033333333333333333
                                end

                                if v24 and not flag12 and not flag13 and now4 >= n37 then
                                    local ragdollRemote = tbl11.RagdollRemote
                                    local fireServer = ragdollRemote.FireServer
                                    local n38

                                    if sit then
                                        n38 = 0.11
                                    else
                                        n38 = 0
                                    end

                                    fireServer(ragdollRemote, v24, n38)
                                    n37 = now4 + 0.033333333333333333
                                end

                                if flag12 and tick() - now3 > 2 then
                                    task.spawn(tbl12.ExtraEscape)
                                    now3 = tick()
                                end

                                local moveDirection = v25.MoveDirection
                                local walkSpeed

                                if tbl8.WalkSpeed and tbl9.WalkSpeed > 16 then
                                    walkSpeed = tbl9.WalkSpeed
                                else
                                    walkSpeed = 16
                                end

                                if moveDirection.Magnitude > 0 then
                                    position += moveDirection * walkSpeed * deltaTime
                                end

                                if (currentCamera.CFrame.Position - currentCamera.Focus.Position).Magnitude < 1 then
                                    moveDirection = currentCamera.CFrame.LookVector
                                end
