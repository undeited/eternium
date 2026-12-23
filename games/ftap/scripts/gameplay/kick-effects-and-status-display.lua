                    if kickAO then
                        kickAO:Destroy()
                    end

                    if weldHRP and v24:FindFirstChild("Ragdolled") and v24.Ragdolled.Value then
                        weldHRP.Enabled = true
                    end

                    if tbl12.IsNetworkOwner(v23) then
                        fn21(v23, nil)
                    end
                end

                if v22 then
                    task.spawn(tbl12.ToggleMotor6D, v22, true, true)
                    task.spawn(tbl12.ToggleCollisions, v22, true)
                end
            end

            local function fn23(arg, arg2, arg3)
                local n36 = 6.2831853071795862 / arg3 * (arg2 - 1)
                local nkOffset = tbl9.NKOffset
                return arg.Position + Vector3.new(math.cos(n36) * 10, nkOffset, math.sin(n36) * 10)
            end

            while task.wait() do
                if flag11 then
                    for k in tbl16, nil, nil do
                        fn22(k)
                    end

                    return
                end

                if not tbl8.LoopApplyMethodT then
                    for k in tbl16, nil, nil do
                        fn22(k)
                        tbl16[k] = nil
                    end

                    if not tbl12.WaitForRuntimeToggle("LoopApplyMethodT") then
                        return
                    end
                end

                local loopApplyMethodT = tbl8.LoopApplyMethodT
                local selectedPlayers = tbl7.SelectedPlayers
                local targetMethods = tbl7.TargetMethods

                for k in tbl16, nil, nil do
                    if k and (not k.Parent or not targetMethods.Kick or inPlot.Value or not loopApplyMethodT or not selectedPlayers[k]) then
                        fn22(k)
                        tbl16[k] = nil
                    end
                end

                if not (not loopApplyMethodT or not targetMethods.Kick or inPlot.Value) then
                    local v22, v23, v24 = tbl12.Char()

                    if v23 and v24 and v24.Health > 0 then
                        local tbl17 = {}

                        for k in selectedPlayers, nil, nil do
                            if k and k.Parent and k:IsA("Player") then
                                table.insert(tbl17, k)
                                tbl16[k] = true
                            end
                        end

                        if #tbl17 ~= 0 then
                            for i, v25 in ipairs(tbl17) do
                                if v23 and v24 and v24.Health > 0 and not inPlot.Value then
                                    local v26, v27, v28 = tbl12.Char(v25)
                                    local torso = v26 and v26:FindFirstChild("Torso")

                                    if not (v27 and v28 and torso and v28.Health > 0) then
                                        fn22(v25)
                                    else
                                        local v29 = fn23(v23, i, #tbl17)
                                        local kickAP = v27:FindFirstChild("KickAP")
                                        local kickAO = v27:FindFirstChild("KickAO")
                                        local weldHRP = v27:FindFirstChild("WeldHRP")

                                        if not kickAP or not kickAO then
                                            if kickAP then
                                                kickAP:Destroy()
                                            end

                                            if kickAO then
                                                kickAO:Destroy()
                                            end

                                            kickAP = Instance.new("BodyPosition")
                                            local bodyGyro = Instance.new("BodyGyro")
                                            kickAP.D = 200
                                            kickAP.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                            kickAP.Position = v29
                                            kickAP.Parent = v27
                                            bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                                            bodyGyro.D = 200
                                            bodyGyro.CFrame = CFrame.new()
                                            bodyGyro.Parent = v27
                                            kickAP.Name = "KickAP"
                                            bodyGyro.Name = "KickAO"
                                        end

                                        if weldHRP then
                                            weldHRP.Enabled = false
                                        end

                                        kickAP.Position = v29
                                        local flag12

                                        if not (tbl12.GetMagnitude(v23, v27) > 33) then
                                            tbl12.Grab(v27)
                                            flag12 = tbl9.NKDelayMode == "Faster but worse" or not tbl9.NKDelayMode

                                            if flag12 then
                                                task.delay(0.2, tbl12.RNO, v27)
                                            elseif tbl9.NKDelayMode == "Normal" then
                                                task.spawn(function()
                                                    task.wait()
                                                    tbl12.RNO(v27)
                                                end)
                                            end

                                            if tbl8.RagdollInNK then
                                                task.spawn(tbl12.Ragdoll, v26)
                                            end

                                            if tbl8.DeleteShurInNK then
                                                task.spawn(tbl12.RemoveSticky, v26)
                                            end

                                            tbl12.ToggleCollisions(v26, false)
                                            tbl12.RepositionLimbs(v26, true)

                                            task.delay(0.6, function()
                                                if tbl8.LoopApplyMethodT and tbl7.TargetMethods.Kick and tbl7.SelectedPlayers[v25] and tbl12.IsNetworkOwner(v27) then
                                                    fn21(v27, v27)
                                                end
                                            end)
                                        elseif tbl12.SNO(v27) then
                                            tbl12.Teleport(v27, v29)
                                            tbl12.Grab(v27)
                                            flag12 = tbl9.NKDelayMode == "Faster but worse" or not tbl9.NKDelayMode

                                            if flag12 then
                                                task.delay(0.2, tbl12.RNO, v27)
                                            elseif tbl9.NKDelayMode == "Normal" then
                                                task.spawn(function()
                                                    task.wait()
                                                    tbl12.RNO(v27)
                                                end)
                                            end

                                            if tbl8.RagdollInNK then
                                                task.spawn(tbl12.Ragdoll, v26)
                                            end

                                            if tbl8.DeleteShurInNK then
                                                task.spawn(tbl12.RemoveSticky, v26)
                                            end

                                            tbl12.ToggleCollisions(v26, false)
                                            tbl12.RepositionLimbs(v26, true)

                                            task.delay(0.6, function()
                                                if tbl8.LoopApplyMethodT and tbl7.TargetMethods.Kick and tbl7.SelectedPlayers[v25] and tbl12.IsNetworkOwner(v27) then
                                                    fn21(v27, v27)
                                                end
                                            end)
                                        else
                                            fn21(v27, nil)
                                        end
                                    end
                                end
                            end

                            if tbl9.NKDelayMode == "Normal" then
                                task.wait()
                            end
                        end
                    end
                end
            end
        end)

        lib.ForceCheckbox = true

        v19 = lib:CreateWindow({
            Title = "<b>Eternium</b>",
            Footer = "<b>Eternium | FTAP</b>",
            ToggleKeybind = Enum.KeyCode.Q,
            Center = true,
            AutoShow = true,
            EnableSidebarResize = true,
            Icon = 79685990879972,
            IconSize = UDim2.fromOffset(32, 32),
            CornerRadius = 6,
            Compact = true,
            Animations = {
                ToggleWindow = false,
                TabSwitch = true,
                Dropdown = true,
                Groupbox = true,
                KeyPicker = true,
            },
            TabSwipeFrom = "Auto",
            TabButtonsStyle = {
                Gap = 3,
                Padding = 8,
                CornerRadius = 6,
                Indicator = true,
                IndicatorWidth = 2,
                IndicatorHeight = 20,
            },
        })

        do
            local v22 = nil
            local v23 = nil

            for _, v24 in v19.MainFrame:GetChildren() do
                if v24:IsA("Frame") and v24.AnchorPoint == Vector2.new(0, 1) and v24.Position == UDim2.fromScale(0, 1) then
                    if v24:FindFirstChildOfClass("UICorner") then
                        v22 = v24
                    elseif v24:FindFirstChildOfClass("TextLabel") then
                        v23 = v24
                    end
                end
            end

            if v22 and v23 then
                local uiCorner = v22:FindFirstChildOfClass("UICorner")
                local frame2 = Instance.new("Frame")
                frame2.Name = "FooterClip"
                frame2.BackgroundTransparency = 1
                frame2.BorderSizePixel = 0
                frame2.AnchorPoint = v23.AnchorPoint
                frame2.Position = v23.Position
                frame2.Size = v23.Size
                frame2.ZIndex = v22.ZIndex
                frame2.ClipsDescendants = true
                frame2.Parent = v19.MainFrame
                v22.Parent = frame2

                local function fn21()
                    frame2.Size = v23.Size
                    local offset = uiCorner.CornerRadius.Offset
                    local udim2 = UDim2.new(1, 0, 0, math.max(v23.Size.Y.Offset + offset, offset * 2))

                    if v22.Size ~= udim2 then
                        v22.Size = udim2
                    end
                end

                lib:GiveSignal(v22:GetPropertyChangedSignal("Size"):Connect(fn21))
                lib:GiveSignal(v23:GetPropertyChangedSignal("Size"):Connect(fn21))
                lib:GiveSignal(uiCorner:GetPropertyChangedSignal("CornerRadius"):Connect(fn21))
                fn21()
            end
        end

        v21 = lib:AddDraggableLabel("Object Info")
        v21:SetVisible(false)

        do
            local viewportSize = currentCamera.ViewportSize
            local label = v21.Label
            label.AnchorPoint = Vector2.new(0.5, 1)
            label.Position = UDim2.fromOffset(viewportSize.X * 0.5, viewportSize.Y * 0.8)
        end

        tbl15 = {
            Home = v19:AddTab("<b>Home</b>", "house"),
            Player = v19:AddTab("<b>Player</b>", "person-standing"),
            Visual = v19:AddTab("<b>Visual</b>", "eye"),
            Combat = v19:AddTab("<b>Combat</b>", "hand"),
            Invincibility = v19:AddTab("<b>Invincibility</b>", "shield"),
            Target = v19:AddTab("<b>Target</b>", "crosshair"),
            Blobman = v19:AddTab("<b>Blobman</b>", "venetian-mask"),
            Toys = v19:AddTab("<b>Toys</b>", "shapes"),
            Misc = v19:AddTab("<b>Misc</b>", "sliders-horizontal"),
            Lists = v19:AddTab("<b>Lists</b>", "scroll-text"),
            Settings = v19:AddTab("<b>Settings</b>", "settings"),
        }

        do
            local Statistics = tbl15.Home:AddRightGroupbox("Statistics", "chart-no-axes-combined")
            Statistics:AddLabel("CurrentTime", { Text = "Current time: 00:00", DoesWrap = true })
            Statistics:AddLabel("TogglesCurrentlyOn", { Text = "Toggles currently enabled: 0", DoesWrap = true })
            Statistics:AddDivider("Server Statistics")
            Statistics:AddLabel("Game name: <b>FTAP</b>")
            Statistics:AddLabel("SpentTime", { Text = "Elapsed time: 0 seconds", DoesWrap = true })
            Statistics:AddLabel("LabelHi", { Text = "Kicked players: 0", DoesWrap = true })
        end

        tbl12.UpdateEnabledToggleCount = function()
            local n36 = 0

            for _, v22 in toggles, nil, nil do
                if v22 and v22.Value then
                    n36 += 1
                end
            end

            if lib.Labels.TogglesCurrentlyOn then
                local togglesCurrentlyOn = lib.Labels.TogglesCurrentlyOn
                local setText = togglesCurrentlyOn.SetText
                local str5 = ("Toggles currently on: <b>%*</b>"):format(n36)
                setText(togglesCurrentlyOn, str5)
            end
        end

        task.spawn(function()
            local v22 = nil
            local v23 = nil
            local v24 = nil

            while task.wait(0.1) do
                if flag11 then
                    return
                end
                local v25 = os.date("%H:%M")
                local blackHoles = tbl9.BlackHoles
                local n36 = math.floor(tick() - now2)

                if v25 ~= v22 then
                    local currentTime = lib.Labels.CurrentTime
                    local setText = currentTime.SetText
                    local str5 = ("Current time: <b>%*</b>"):format(v25)
                    setText(currentTime, str5)
                    v22 = v25
                end

                if blackHoles ~= v23 then
                    local labelHi = lib.Labels.LabelHi
                    local setText = labelHi.SetText
                    local str5 = ("Kicked players: <b>%*</b>"):format(blackHoles)
                    setText(labelHi, str5)
                    v23 = blackHoles
                end

                if n36 ~= v24 then
                    local spentTime = lib.Labels.SpentTime
                    local setText = spentTime.SetText
                    local str5 = ("Elapsed time: <b>%* seconds</b>"):format(n36)
                    setText(spentTime, str5)
                    v24 = n36
                end
            end
        end)

        do
            local Script = tbl15.Home:AddRightGroupbox("Script", "scroll")

            Script:AddButton({
                Text = "Unload Script",
                Func = function()
                    lib:Unload()
                end,
                DoubleClick = true,
            })

            Script:AddButton({
                Text = "Rejoin",
                Func = function()
                    tbl12.Rejoin(tbl8.RejoinWithAntiLag ~= false, tbl8.RejoinWithScript)
                end,
                DoubleClick = true,
            })

            tbl7.ServerHop.Button = Script:AddButton({
                Text = "Server-Hop",
                Func = function()
                    if tbl7.ServerHop.Busy or tbl7.ServerHop.Pending or tbl7.ServerHop.Retrying then
                        tbl12.CancelServerHop()
                    else
                        task.defer(tbl12.ServerHop, tbl8.RejoinWithAntiLag ~= false, tbl8.RejoinWithScript)
                    end
                end,
                DoubleClick = true,
            })

            Script:AddDivider("Options")

            Script:AddToggle("AutoRj", {
                Text = "Auto Rejoin",
                Tooltip = "Rejoins immediately as soon as you get kicked",
                Callback = function(autoRejoin)
                    tbl8.AutoRejoin = autoRejoin
                end,
            })

            Script:AddToggle("RejoinWithAntiLag", {
                Text = "Join with Anti-Lag",
                Tooltip = "Queues anti-lag on next teleport (server-hop or rejoin)",
                Default = true,
                Disabled = not compat.IsSupported("Queue On Teleport"),
                DisabledTooltip = "Your executor does not support queue_on_teleport",
                Callback = function(rejoinWithAntiLag)
                    tbl8.RejoinWithAntiLag = rejoinWithAntiLag and compat.IsSupported("Queue On Teleport")
                end,
            })

            Script:AddToggle("RejoinWithScript", {
                Text = "Join with script",
                Tooltip = "Executes the script for you after teleporting (server-hop or rejoin)",
                Disabled = not compat.IsSupported("Script Reload After Teleport"),
                DisabledTooltip = "Missing requirements: " .. compat.MissingText("Script Reload After Teleport"),
                Callback = function(rejoinWithScript)
                    if rejoinWithScript and not compat.IsSupported("Script Reload After Teleport") then
                        tbl8.RejoinWithScript = false
                        task.defer(function()
                            toggles.RejoinWithScript:SetValue(false)
                        end)
                        fn18("Script reload is unavailable: " .. compat.MissingText("Script Reload After Teleport"))
                        return
                    end
                    tbl8.RejoinWithScript = rejoinWithScript
                end,
            })

            Script:AddDivider("Server-Hop Settings")

            Script:AddDropdown("ServerHopRegion", {
                Values = tbl7.ServerHop.RegionNames,
                Default = 1,
                Multi = false,
                Searchable = true,
                Text = "Preferred Region",
                Tooltip = "Chooses the closest datacenter inside the selected continent; Automatic chooses the closest continent first",
                Callback = function(serverHopRegion)
                    tbl9.ServerHopRegion = serverHopRegion
                end,
            })

            Script:AddDropdown("ServerHopSort", {
                Values = {
                    "Closest Datacenter",
                    "Lowest Players",
                    "Highest Players",
                    "Highest FPS",
                    "Random",
                },
                Default = 1,
                Multi = false,
                Text = "Selection",
                Callback = function(serverHopSort)
                    tbl9.ServerHopSort = serverHopSort
                end,
            })

            Script:AddSlider("ServerHopMinPlayers", {
                Text = "Minimum Players",
                Default = 0,
                Min = 0,
                Max = Players.MaxPlayers,
                Rounding = 0,
                Compact = true,
                Callback = function(serverHopMinPlayers)
                    tbl9.ServerHopMinPlayers = serverHopMinPlayers
                end,
            })

            Script:AddSlider("ServerHopMaxPlayers", {
                Text = "Maximum Players",
                Default = Players.MaxPlayers,
                Min = 0,
                Max = Players.MaxPlayers,
                Rounding = 0,
                Compact = true,
                Callback = function(serverHopMaxPlayers)
                    tbl9.ServerHopMaxPlayers = serverHopMaxPlayers
                end,
            })

            Script:AddDivider("Server-Hop Timer")

            Script:AddSlider("AutoServerHopTime", {
                Text = "Server-Hop After",
                Default = 30,
                Min = 1,
                Max = 360,
                Rounding = 0,
                Suffix = " seconds",
                Compact = true,
                Callback = function(autoServerHopTime)
                    tbl9.AutoServerHopTime = autoServerHopTime

                    if tbl8.AutoServerHop then
                        tbl12.ScheduleAutoServerHop()
                    end
                end,
            })

            Script:AddToggle("AutoServerHop", {
                Text = "Auto Server-Hop",
                Tooltip = "Automatically server-hops after the selected time",
                Callback = function(autoServerHop)
                    tbl8.AutoServerHop = autoServerHop
                    tbl12.ScheduleAutoServerHop()
                end,
            })
        end

        do
            local Values = tbl15.Player:AddLeftGroupbox("Values", "user")

            Values:AddSlider("WalkspeedS", {
                Text = "Walk Speed",
                Default = 16,
                Min = 5,
                Max = 1000,
                Callback = function(walkSpeed)
                    tbl9.WalkSpeed = walkSpeed
                end,
            })

            Values:AddSlider("JumpPowerS", {
                Text = "Jump Power",
                Default = 24,
                Min = 24,
                Max = 1000,
                Callback = function(jumpPower)
                    tbl9.JumpPower = jumpPower
                end,
            })

            Values:AddSlider("FlightSpeedS", {
                Text = "Flight Speed",
                Default = 1,
                Min = 1,
                Max = 20,
                Callback = function(flightSpeed)
                    tbl9.FlightSpeed = flightSpeed
                end,
            })

            Values:AddSlider("SpinS", {
                Text = "Spin Speed",
                Default = 15,
                Min = 5,
                Max = 1000,
                Callback = function(spinSpeed)
                    tbl9.SpinSpeed = spinSpeed
                end,
            })
        end

        do
            local Character = tbl15.Player:AddLeftGroupbox("Character", "badge")

            Character:AddToggle("FlyT", {
                Text = "Flight",
                Default = false,
                Callback = function(flight)
                    tbl8.Flight = flight
                    tbl12.SetRuntimeConnection("Flight", RunService.RenderStepped, flight, tbl12.UpdateFlight)

                    if not flight then
                        tbl12.StopFly()
                    end
                end,
            })

            Character:AddToggle("WalkspeedT", {
                Text = "Walk Speed",
                Default = false,
                Callback = function(walkSpeed)
                    tbl8.WalkSpeed = walkSpeed
                    tbl12.SetRuntimeConnection("WalkSpeed", RunService.Heartbeat, walkSpeed, tbl12.UpdateWalkSpeed)

                    if not walkSpeed and parent then
                        local humanoidCreature = parent and parent:FindFirstChild("HumanoidCreature")

                        if humanoidCreature then
                            humanoidCreature.WalkSpeed = 20
                        end
                    end
                end,
            })

            Character:AddToggle("JumpPowerT", {
                Text = "Jump Power",
                Default = false,
                Callback = function(jumpPower)
                    tbl8.JumpPower = jumpPower
                    tbl12.WakeRuntimeGate("MovementPhysics")
                end,
            })

            Character:AddToggle("SpinT", {
                Text = "Character Spin",
                Default = false,
                Callback = function()
                    local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
                    bodyAngularVelocity.MaxTorque = Vector3.new(0, math.huge, 0)

                    task.spawn(function()
                        while toggles.SpinT.Value do
                            local v22, v23, v24 = tbl12.Char()

                            if v23 then
                                bodyAngularVelocity.Parent = v23
                                bodyAngularVelocity.AngularVelocity = Vector3.new(0, options.SpinS.Value, 0)
                            end

                            if v24 then
                                v24.AutoRotate = false
                            end

                            task.wait()
                        end

                        bodyAngularVelocity:Destroy()
                        local v22, v23, v24 = tbl12.Char()

                        if v24 then
                            v24.AutoRotate = true
                        end
                    end)
                end,
            })

            Character:AddDivider()

            Character:AddToggle("NoclipT", {
                Text = "Noclip",
                Default = false,
                Callback = function(noclip)
                    tbl8.Noclip = noclip
                    tbl12.WakeRuntimeGate("MovementPhysics")

                    if not noclip then
                        local v22 = tbl12.Char()

                        if v22 then
                            tbl12.ToggleCollisions(v22, true)
                        end
                    end
                end,
            })

            Character:AddToggle("InfJumpT", {
                Text = "Inf Jump",
                Default = false,
                Callback = function(infJump)
                    tbl8.InfJump = infJump
                end,
            })

            Character:AddToggle("JerkOffT", {
                Text = "Jerk Off",
                Default = false,
                Callback = function(jerkOff)
                    tbl8.JerkOff = jerkOff
                    local v22, v23, v24 = tbl12.Char()
                    local v25 = v24
                    local animation = Instance.new("Animation")
                    animation.Name = "JerkOff"
                    local animator = v25:WaitForChild("Animator", 2)
                    animation.AnimationId = "rbxassetid://168268306"
                    local v26 = animator:LoadAnimation(animation)
                    v26:Play()

                    while task.wait(0.1) and tbl8.JerkOff and not flag11 do
                        if v25.Health == 0 then
                            v26:Stop()
                            local result = localPlayer.CharacterAdded:Wait()

                            while true do
                                task.wait()
                                if not (result:FindFirstChild("Humanoid") and result:FindFirstChild("HumanoidRootPart")) then
                                    continue
                                end
                                break
                            end

                            local v27, v28, v29 = tbl12.Char()
                            v25 = v29
                            v26 = v25:WaitForChild("Animator", 2):LoadAnimation(animation)
                            v26:Play()
                        end

                        v26.TimePosition = 0.3
                    end

                    v26:Stop()
                end,
            })

            Character:AddDivider()

            Character:AddToggle("DesyncT", {
                Text = "Position Desync",
                Default = false,
                Tooltip = "Basically invisibility (makes your character stay still for other players, but not for the server)",
                Disabled = not tbl12.DesyncSupported,
                Risky = true,
                DisabledTooltip = "Your executor does not support this feature (missing: "
                    .. compat.MissingText("Position Desync")
                    .. ")",
                Callback = tbl12.SetDesync,
            })

            Character:AddLabel("Only use this if you have >= 100 FPS!", true)
        end

        do
            local Teleporting = tbl15.Player:AddRightGroupbox("Teleporting", "house")

            Teleporting:AddDropdown("TeleportToDropdown", {
                Values = tbl7.TeleportLocations,
                Default = 1,
                Multi = false,
                Text = "Location",
                Callback = function(teleportLocation)
                    tbl9.TeleportLocation = teleportLocation
                end,
            })

            Teleporting:AddToggle("MakeSpawnLoc", {
                Text = "Make Spawn Location",
                Default = false,
                Callback = function(arg)
                    if not arg then
                        return
                    end

                    local connection = localPlayer.CharacterAdded:Connect(function(character)
                        local teleportLocation = tbl9.TeleportLocation
                        if not teleportLocation then
                            return
                        end
                        local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 0.5)

                        if humanoidRootPart then
                            tbl12.Teleport(humanoidRootPart, teleportLocation)
                        end
                    end)

                    repeat
                        task.wait()
                    until not toggles.MakeSpawnLoc.Value

                    connection:Disconnect()
                end,
            })

            Teleporting:AddToggle("LoopTPToLoc", {
                Text = "Loop TP to Location",
                Default = false,
                Callback = function(loopTpLocation)
                    tbl8.LoopTpLocation = loopTpLocation

                    task.spawn(function()
                        while tbl8.LoopTpLocation and task.wait() do
                            local v22, v23 = tbl12.Char()

                            if v22 and v23 then
                                tbl12.Teleport(v23, tbl9.TeleportLocation.CFrame + Vector3.new(0, 10, 0))
                            end
                        end
                    end)
                end,
            })
        end

        do
            local Players2 = tbl15.Player:AddRightGroupbox("Players", "users")
            tbl12.CreatePlayerDropdown(Players2, "TeleportTargets", tbl7.SelectedTeleportPlayers, false, false)

            Players2:AddButton({
