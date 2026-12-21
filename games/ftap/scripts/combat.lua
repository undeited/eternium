                Text = "Teleport to Player",
                Func = function()
                    local _, localRootPart = tbl12.Char()
                    local _, targetRootPart = tbl12.Char(options.TeleportTargetsDropdown.Value)

                    if localRootPart and targetRootPart then
                        localRootPart.CFrame = targetRootPart.CFrame * CFrame.new(0, 0, 2)
                    end
                end,
            })
        end

        do
            local v22 = tbl15.Player:AddRightGroupbox("Look Event Figures", "person-standing")

            v22:AddDropdown("LookFigure", {
                Text = "Figure",
                Values = { "Sideways", "Upside Down" },
                Default = tbl7.LookFigures.Figure,
                Multi = false,
                Callback = function(figure)
                    tbl7.LookFigures.Figure = figure

                    if tbl7.LookFigures.Enabled then
                        tbl12.UpdateLookFigures(0)
                    end
                end,
            })

            v22:AddToggle("LookFigures", { Text = "Enabled", Default = false, Callback = tbl12.SetLookFigures })

            v22:AddToggle("LookFiguresPreview", {
                Text = "Show Locally",
                Default = false,
                Callback = function(preview)
                    tbl7.LookFigures.Preview = preview

                    if tbl7.LookFigures.Enabled then
                        tbl12.UpdateLookFigures(0)
                    end
                end,
            })
        end

        do
            local Animations = tbl15.Player:AddRightGroupbox("Animations", "audio-lines")

            local tbl16 = {
                Struggle = "rbxassetid://7047322890",
                Faint = "rbxassetid://181526230",
                ["Floor Faint"] = "rbxassetid://181525546",
                Levitate = "rbxassetid://313762630",
                Spinner = "rbxassetid://188632011",
                ["Spin Dance"] = "rbxassetid://429730430",
                ["Spin Dance 2"] = "rbxassetid://186934910",
                ["Float Sit"] = "rbxassetid://179224234",
                Scared = "rbxassetid://180612465",
                ["Floating Head"] = "rbxassetid://121572214",
                Crouch = "rbxassetid://182724289",
                ["Moving Dance"] = "rbxassetid://429703734",
                ["Bow Down"] = "rbxassetid://204292303",
                ["Sword Slam"] = "rbxassetid://204295235",
                Insane = "rbxassetid://33796059",
                ["Mega Insane"] = "rbxassetid://184574340",
                ["Sword Slice"] = "rbxassetid://35978879",
                ["Loop Head"] = "rbxassetid://35154961",
                ["Floor Crawl"] = "rbxassetid://282574440",
                ["Dino Walk"] = "rbxassetid://204328711",
                ["Weird Back"] = "rbxassetid://215384594",
                ["Moon Dance"] = "rbxassetid://45834924",
                ["Full Punch"] = "rbxassetid://204062532",
                ["Full Swing"] = "rbxassetid://218504594",
                ["Arm Turbine"] = "rbxassetid://259438880",
                ["Barrel Roll"] = "rbxassetid://136801964",
                ["Arm Detach"] = "rbxassetid://33169583",
                ["Insane Arms"] = "rbxassetid://27432691",
            }

            local tbl17 = {}

            for k, v22 in pairs(tbl16) do
                table.insert(tbl17, k)
                tbl7.AnimationWhitelist[v22:match("%d+")] = true
            end

            table.sort(tbl17)

            local AnimationToPlay = Animations:AddDropdown("AnimationToPlay", {
                Values = tbl17,
                Default = 1,
                Multi = false,
                Searchable = true,
                Text = "Animation to Play",
            })

            local AnimS = Animations:AddSlider("AnimS", { Text = "Animation Speed", Default = 1, Min = 0, Max = 100 })
            local v22 = nil
            local str5 = "Struggle"

            local function fn21()
                if v22 then
                    v22:Stop()
                    v22:Destroy()
                    v22 = nil
                end
            end

            local function fn22(arg)
                fn21()
                if not (toggles.AnimationToggle and toggles.AnimationToggle.Value) then
                    return
                end
                local character = localPlayer.Character
                if not character then
                    return
                end
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if not humanoid then
                    return
                end
                local animator = humanoid:FindFirstChildOfClass("Animator")
                if not animator then
                    return
                end
                local v23 = tbl16[arg]
                if not v23 then
                    return
                end
                local animation = Instance.new("Animation")
                animation.AnimationId = v23
                v22 = animator:LoadAnimation(animation)
                v22.Looped = true
                v22:Play()
                v22:AdjustSpeed(AnimS.Value)
                str5 = arg
            end

            local function fn23()
                if str5 then
                    fn22(str5)
                end
            end

            Animations:AddToggle("AnimationToggle", {
                Text = "Toggle Animation",
                Default = false,
                Callback = function(arg)
                    if not arg then
                        fn21()
                    else
                        fn23()
                    end
                end,
            })

            AnimS:OnChanged(function()
                if v22 then
                    v22:AdjustSpeed(AnimS.Value)
                end
            end)

            AnimationToPlay:OnChanged(function(arg)
                str5 = arg

                if toggles.AnimationToggle and toggles.AnimationToggle.Value then
                    fn22(AnimationToPlay.Value)
                end
            end)

            localPlayer.CharacterAdded:Connect(function()
                task.wait(1)

                if toggles.AnimationToggle and toggles.AnimationToggle.Value then
                    fn21()
                    fn22(AnimationToPlay.Value)
                end
            end)
        end
    end

    do
        local silentAim = {
            Enabled = false,
            Target = nil,
            Frame = 0,
            Targets = {},
            LastBuild = 0,
            LastTune = 0,
            Reach = 20,
            AimDistance = 20,
            RebuildFrames = 5,
            MaxCandidates = 5,
            PassChecked = false,
            LastGrab = 0,
            CameraTime = 0.25,
            Moving = false,
        }

        tbl7.CombatSilentAim = silentAim

        silentAim.Tune = function()
            local now = os.clock()

            if silentAim.LastTune > 0 and now - silentAim.LastTune < 2 then
                return
            end

            silentAim.LastTune = now

            local playerFactor = math.clamp((math.max(1, #Players:GetPlayers()) - 1) / 12, 0, 2)

            silentAim.AimDistance = silentAim.Reach
            silentAim.RebuildFrames = math.max(2, math.floor(5 - playerFactor * 2))
            silentAim.MaxCandidates = math.max(3, math.floor(5 + playerFactor * 3))
        end

        silentAim.CheckPass = function()
            if silentAim.PassChecked then
                return
            end

            silentAim.PassChecked = true

            task.spawn(function()
                local ok, owns = pcall(function()
                    return game:GetService("MarketplaceService"):UserOwnsGamePassAsync(localPlayer.UserId, 20837132)
                end)

                silentAim.Reach = ok and owns and 30 or 20
                silentAim.LastTune = 0
                silentAim.Tune()
            end)
        end

        silentAim.BuildTargets = function()
            local targets = {}

            for _, player in ipairs(Players:GetPlayers()) do
                local character = player ~= localPlayer and player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")

                if humanoid and humanoid.Health > 0 then
                    local parts = {}

                    for _, part in ipairs(character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            parts[#parts + 1] = part
                        end
                    end

                    if #parts > 0 then
                        targets[#targets + 1] = { Parts = parts, Character = character }
                    end
                end
            end

            silentAim.Targets = targets
            silentAim.LastBuild = os.clock()
        end

        silentAim.HasLineOfSight = function(origin, targetPosition, targetCharacter)
            local filter = {}

            if localPlayer.Character then
                filter[#filter + 1] = localPlayer.Character
            end

            if targetCharacter then
                filter[#filter + 1] = targetCharacter
            end

            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = filter
            params.IgnoreWater = true

            local ok, result = pcall(workspace.Raycast, workspace, origin, targetPosition - origin, params)

            return not ok or result == nil
        end

        silentAim.GetOrigin = function()
            local character = localPlayer.Character
            local part = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))

            if part and part:IsA("BasePart") then
                return part.Position
            end

            return nil
        end

        silentAim.Update = function()
            if not silentAim.Enabled then
                silentAim.Target = nil
                return
            end

            silentAim.Frame += 1

            if silentAim.Frame % silentAim.RebuildFrames ~= 0 then
                return
            end

            silentAim.Tune()

            if os.clock() - silentAim.LastBuild > 0.5 then
                silentAim.BuildTargets()
            end

            local origin = silentAim.GetOrigin()
            local camera = workspace.CurrentCamera
            local mouse = UserInputService:GetMouseLocation()

            silentAim.Target = nil

            if not (origin and camera and mouse) then
                return
            end

            local cameraPosition = camera.CFrame.Position
            local cameraLook = camera.CFrame.LookVector
            local candidates = {}

            for _, entry in ipairs(silentAim.Targets) do
                for _, part in ipairs(entry.Parts) do
                    if part.Parent then
                        local position = part.Position
                        local offset = position - cameraPosition

                        if offset.Magnitude <= silentAim.AimDistance and offset.Unit:Dot(cameraLook) > 0 then
                            local screen, onScreen = camera:WorldToViewportPoint(position)

                            if onScreen then
                                candidates[#candidates + 1] = {
                                    Position = position,
                                    Character = entry.Character,
                                    Distance = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude,
                                }
                            end
                        end
                    end
                end
            end

            table.sort(candidates, function(a, b)
                return a.Distance < b.Distance
            end)

            for index = 1, math.min(#candidates, silentAim.MaxCandidates) do
                local candidate = candidates[index]

                if silentAim.HasLineOfSight(origin, candidate.Position, candidate.Character) then
                    silentAim.Target = candidate.Position
                    return
                end
            end
        end

        silentAim.OnGrab = function(player)
            if not silentAim.Enabled or flag11 or silentAim.Moving or not player then
                return
            end

            local _, _, humanoid = tbl12.Char()
            local _, targetRoot, targetHumanoid = tbl12.Char(player)

            if not (humanoid and humanoid.Health > 0 and targetRoot and targetHumanoid and targetHumanoid.Health > 0) then
                return
            end

            if os.clock() - silentAim.LastGrab < 0.6 then
                return
            end

            silentAim.LastGrab = os.clock()
            silentAim.Moving = true

            task.spawn(function()
                local bindName = "EterniumSilentAimCamera"

                pcall(RunService.UnbindFromRenderStep, RunService, bindName)

                pcall(RunService.BindToRenderStep, RunService, bindName, Enum.RenderPriority.Camera.Value + 1, function()
                    local camera = workspace.CurrentCamera

                    if camera and targetRoot.Parent and silentAim.Enabled and not flag11 then
                        camera.CFrame = CFrame.lookAt(camera.CFrame.Position, targetRoot.Position)
                    end
                end)

                task.wait(silentAim.CameraTime)
                pcall(RunService.UnbindFromRenderStep, RunService, bindName)
                silentAim.Moving = false
            end)
        end

        silentAim.Hook = function()
            if silentAim.Patch or type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
                return
            end

            local patch = {}

            local function wrapper(self, ...)

                if
                    silentAim.Enabled
                        and silentAim.Target
                        and not flag11
                        and self == workspace
                        and getnamecallmethod() == "Raycast"
                        and not (checkcaller and checkcaller())
                        then
                    local arguments = table.pack(...)

                    if typeof(arguments[1]) == "Vector3" then
                        arguments[2] = (silentAim.Target - arguments[1]).Unit * silentAim.AimDistance

                        return patch.Original(self, table.unpack(arguments, 1, arguments.n))
                    end
                end

                return patch.Original(self, ...)
            end

            if newcclosure then
                wrapper = newcclosure(wrapper)
            end

            patch.Wrapper = wrapper

            local ok, original = pcall(hookmetamethod, game, "__namecall", wrapper)

            if ok and type(original) == "function" then
                patch.Original = original
                silentAim.Patch = patch
            end
        end

        silentAim.Unhook = function()
            local patch = silentAim.Patch

            if patch and getrawmetatable then
                local ok, result = pcall(getrawmetatable, game)

                if ok and result.__namecall == patch.Wrapper then
                    pcall(hookmetamethod, game, "__namecall", patch.Original)
                end
            end

            silentAim.Patch = nil
        end

        local SilentAimGroup = tbl15.Combat:AddRightGroupbox("Silent Aim", "crosshair")
        local SilentAimToggle

        SilentAimToggle = SilentAimGroup:AddToggle("CombatSilentAim", {
            Text = "Silent Aim",
            Default = false,
            Tooltip = "Redirects the game's raycasts toward the nearest player in line of sight and snaps your camera onto the player you grab",
            Disabled = not compat.IsSupported("Raycast Silent Aim"),
            DisabledTooltip = "Your executor doesn't support: " .. compat.MissingText("Raycast Silent Aim"),
            Callback = function(enabled)
                enabled = enabled and not flag11
                silentAim.Enabled = enabled
                silentAim.Target = nil

                if enabled then
                    silentAim.CheckPass()
                    silentAim.Hook()

                    if not silentAim.Patch then
                        silentAim.Enabled = false

                        lib:Notify({
                            Title = "Eternium",
                            Description = "Silent Aim isn't supported by your executor",
                            Time = 3,
                        })

                        task.defer(function()
                            SilentAimToggle:SetValue(false)
                        end)

                        return
                    end

                    silentAim.Tune()
                    silentAim.BuildTargets()
                end

                tbl12.SetRuntimeConnection("CombatSilentAim", RunService.RenderStepped, enabled, function()
                    pcall(silentAim.Update)
                end)
            end,
        })

        lib:OnUnload(function()
            silentAim.Enabled = false
            silentAim.Target = nil
            tbl7.CombatSilentAim = nil
            pcall(RunService.UnbindFromRenderStep, RunService, "EterniumSilentAimCamera")
            tbl12.SetRuntimeConnection("CombatSilentAim", RunService.RenderStepped, false)
            pcall(silentAim.Unhook)
        end)
    end

    do
        local Line = tbl15.Combat:AddRightGroupbox("Line", "spline")

        Line:AddSlider("ExtSpeedSlider", {
            Text = "Extend Speed",
            Default = 1,
            Min = 1,
            Max = 15,
            Rounding = 0,
            Compact = true,
            Callback = function(increaseLineDistance)
                tbl9.IncreaseLineDistance = increaseLineDistance
            end,
        })

        Line:AddToggle("ExtLineToggle", {
            Text = "Toggle Extend Line",
            Default = false,
            Callback = function(moreLineExtend)
                tbl8.MoreLineExtend = moreLineExtend
            end,
        })

        Line:AddDivider()

        Line:AddSlider("SupStrengthSlider", {
            Text = "Strength",
            Default = 300,
            Min = 300,
            Max = 5000,
            Rounding = 0,
            Compact = true,
            Callback = function(superStrength)
                tbl9.SuperStrength = superStrength
            end,
        })

        Line:AddToggle("SupStrength", {
            Text = "Super Strength",
            Default = false,
            Callback = function(superStrength)
                tbl8.SuperStrength = superStrength
            end,
        })
    end

    do
        local v20 = tbl15.Combat:AddRightTabbox("Server Lag")
        local Lines = v20:AddTab("Lines", "spline")

        Lines:AddToggle("LineLagToggle", {
            Text = "Line-Lag Server",
            Default = false,
            DisabledTooltip = "This function is currently being managed by another function.",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("LagServer", arg)

                if not arg then
                    task.wait(0.1)
                    tbl11.CreateGrabLine:FireServer()
                end
            end,
        })

        Lines:AddSlider("LineLagSSlider", {
            Text = "Lag Strength",
            Default = 1,
            Min = 1,
            Max = 11,
            Rounding = 0,
            Compact = true,
            Callback = function(lagLines)
                tbl9.LagLines = lagLines
            end,
        })

        Lines:AddDivider()

        Lines:AddToggle("CrazyLineToggle", {
            Text = "Crazy Line",
            Tooltip = "Spams lines on everybody on the server (you don't see it)",
            Default = false,
            Callback = function()
                task.spawn(function()
                    while toggles.CrazyLineToggle.Value do
                        for _, v21 in pairs(tbl7.PlayerList) do
                            if v21 ~= localPlayer then
                                local torso = tbl12.Char(v21)
                                torso = torso and torso:FindFirstChild("Torso")

                                if torso then
                                    tbl11.CreateGrabLine:FireServer(torso, CFrame.identity)
                                    fn20(options.SoftLagSlider.Value)
                                end
                            end
                        end
                    end
                end)
            end,
        })

        Lines:AddSlider("SoftLagSlider", {
            Text = "Speed (seconds)",
            Default = 0,
            Min = 0,
            Max = 0.5,
            Rounding = 2,
            Compact = true,
        })

        local Packets = v20:AddTab("Packets", "package")

        Packets:AddToggle("PacketLagToggle", {
            Text = "Packet-Lag Server",
            Default = false,
            Risky = true,
            Tooltip = "Only use if you know what you're doing!",
            Callback = function(packetLagServer)
                tbl8.PacketLagServer = packetLagServer
                local packet = tbl11.Packet
                if not packet then
                    return
                end

                task.spawn(function()
                    while tbl8.PacketLagServer do
                        local n36 = #tbl9.PacketPrefix
                        packet:FireServer(tbl9.PacketPrefix .. string.rep("0", math.floor(tbl9.Packets * 1000000) - n36))
                        fn20(tbl9.PacketDelay)
                    end
                end)
            end,
        })

        Packets:AddButton({
            Text = "Send One Packet",
            Risky = true,
            Tooltip = "Only use if you know what you're doing!",
            Func = function()
                local packet = tbl11.Packet
                if not packet then
                    return
                end
                local n36 = #tbl9.PacketPrefix
                packet:FireServer(tbl9.PacketPrefix .. string.rep("0", math.floor(tbl9.Packets * 1000000) - n36))
            end,
        })

        Packets:AddDivider()

        Packets:AddSlider("PacketLagSlider", {
            Text = "Packet Size",
            Default = 0.35,
            Min = 0.05,
            Max = 9.8,
            Rounding = 2,
            Compact = true,
            Suffix = " MB",
            Callback = function(packets)
                tbl9.Packets = packets
            end,
        })

        Packets:AddSlider("PacketLagSlider2", {
            Text = "Sending Delay",
            Default = 0.1,
            Min = 0,
            Max = 5,
            Rounding = 2,
            Compact = true,
            Suffix = " seconds",
            Callback = function(packetDelay)
                tbl9.PacketDelay = packetDelay
            end,
        })

        Packets:AddInput("CustomPacketPrefix", {
            Text = "Custom Prefix",
            Tooltip = "If exploiters have a packet detector, this prefix will show up for them if the detector shows the text",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl9.PacketPrefix = tostring(arg)
            end,
        })

        local Lobotomy = v20:AddTab("Lobotomy", "flask-conical")
        local v21 = nil

        v21 = Lobotomy:AddButton({
            Text = "Break Server (Lobotomy)",
            Tooltip = "This requires Gucci Anti-Grab to be on! Breaks the server's grabs, casinos, etc.",
            Func = function()
                if not tbl8.GucciAntiGrab then
                    return fn18("Turn on Gucci Anti-Grab in the Shield tab for this to work!", "Lobotomy")
                end
                local v22, v23, v24 = tbl12.Char()
                if not v23 or not v24 or v24.Health == 0 then
                    return fn18("Can't do lobotomy because of your character being unavailable!", "Lobotomy")
                end
                local loboStrength = tbl9.LoboStrength
                v21:SetDisabled(true)
                toggles.GucciAntiGrab:SetDisabled(true)
                fn18("This will take some time, please wait...", "Lobotomy")

                for i = 0, loboStrength * 45 do
                    if i % 5 == 0 then
                        task.wait()
                    end

                    tbl11.RagdollRemote:FireServer(v23, 0)
                end

                toggles.GucciAntiGrab:SetDisabled(false)
                toggles.GucciAntiGrab:SetValue(false)
                v24.Sit = true
                task.wait(0.1)
                v24.Sit = false
                fn18("Lobotomy has been done! Now you can't spawn anything, and when you grab someone, they get frozen in animation! Keep in mind that if you die, it will stop.", "Lobotomy")
                v21:SetDisabled(false)
            end,
        })

        Lobotomy:AddDivider()

        Lobotomy:AddSlider("LoboStrengthSl", {
            Text = "Length",
            Default = 500,
            Min = 450,
            Max = 1500,
            Rounding = 0,
            Compact = true,
            Callback = function(arg)
                tbl9.LoboStrength = arg / 3
            end,
        })
    end

    do
        local Grabs = tbl15.Combat:AddLeftGroupbox("Grabs", "hand-grab")

        Grabs:AddDropdown("GrabsDropdown", {
            Values = {
                "Invisible",
                "Kill",
                "Void",
                "Kick",
                "Spin",
                "Fling",
                "Teleport to Spawn",
                "Unstick",
                "Ragdoll",
                "Massless",
                "Infinite",
                "Noclip",
            },
            Multi = true,
            AllowNull = true,
            Searchable = true,
            Text = "Grabs",
            Tooltip = "What will you do to the things that you grab with a line",
            Callback = function(grabs)
                tbl7.Grabs = grabs
            end,
        })

        Grabs:AddToggle("ToggleGrabs", {
            Text = "Toggle Grabs",
            Default = false,
            Callback = function(grab)
                tbl8.Grab = grab
            end,
        })

        local v20 = Grabs:AddDependencyBox()
        v20:SetupDependencies({ { options.GrabsDropdown, "Unstick" } })
        v20:AddDivider()

        v20:AddDropdown("UnstickGrabDD", {
            Values = { "All Toys Near", "Only Sticked" },
            Default = 1,
            AllowNull = false,
            Multi = false,
            Searchable = true,
            Text = "Unstick Grab",
            Tooltip = "What toys to unstick from the player",
            Callback = function(unstickGrab)
                tbl9.UnstickGrab = unstickGrab
            end,
        })
    end

    do
        local Auras = tbl15.Combat:AddLeftGroupbox("Auras", "salad")

        Auras:AddDropdown("AurasDropdown", {
            Values = {
                "Kill",
                "Void",
                "Kick [Slow]",
                "Fling",
                "Sky",
                "Delete Limbs",
                "Teleport to Spawn",
                "Grab",
                "Anchor",
                "Unstick",
                "Ragdoll",
                "Banana Ragdoll",
                "Blob-Grab",
                "Blob-Kill",
                "Blob-Kick",
            },
            Multi = true,
            AllowNull = true,
            Searchable = true,
            Text = "Auras",
            Tooltip = "What will you do to the players that are near you at the selected distance",
            Callback = function(auras)
                tbl7.Auras = auras
            end,
        })

        Auras:AddSlider("AuraSlider", {
            Text = "Aura Distance",
            Default = 5,
            Min = 5,
            Max = 31,
            Rounding = 0,
            Compact = true,
            Callback = function(auraDistance)
                tbl9.AuraDistance = auraDistance
                tbl12.UpdateAuraVisualSettings()
            end,
        })

        Auras:AddToggle("ToggleAuras", {
            Text = "Toggle Auras",
            Default = false,
            Callback = function(arg)
                tbl12.SetRuntimeToggle("Aura", arg)
                tbl12.RefreshAuraVisuals()
            end,
        })

        Auras:AddToggle("AuraVisualizer", {
            Text = "Show Aura Radius",
            Default = false,
            Callback = function(auraVisualizer)
                tbl8.AuraVisualizer = auraVisualizer
                tbl12.RefreshAuraVisuals()
            end,
        }):AddColorPicker("AuraVisualColor", {
            Default = tbl7.AuraVisualSettings.AuraColor,
            Title = "Aura Color",
            Callback = function(auraColor)
                tbl7.AuraVisualSettings.AuraColor = auraColor
                tbl12.UpdateAuraVisualSettings()
            end,
        })

        Auras:AddToggle("ExcludeT", {
            Text = "Exclude Targets",
            Default = true,
            Callback = function(excludeTarget)
                tbl8.ExcludeTarget = excludeTarget
            end,
        })

        local v20 = Auras:AddDependencyBox()
        v20:SetupDependencies({ { options.AurasDropdown, "Delete Limbs" } })
        v20:AddDivider("Delete Limb Settings")

        v20:AddDropdown("BLAuraDropdown", {
            Values = { "Legs", "Arms", "All" },
            Default = 3,
            Multi = false,
            Searchable = true,
            Text = "Limbs to delete",
            Tooltip = "What limbs will you delete in the delete limbs aura",
            Callback = function(targetedLimbAura)
                tbl9.TargetedLimbAura = targetedLimbAura
            end,
        })
    end

    do
        local Troll = tbl15.Combat:AddRightGroupbox("Troll", "skull")
        tbl12.CreatePlayerDropdown(Troll, "FlingAuraTroll", tbl7.SelectedPlayersTroll, false)
        Troll:AddDivider()

        local trollToken = 0
        local trollConnections = {}

        local trollReturnCFrame = nil
        local trollAnchorPlayer = nil
        local trollLostSince = nil
        local trollLastHold = nil

        local TROLL_DEPTH = 15
        local TROLL_GRACE = 1.5
        local trollBusy = {}

        local function restoreTrollState()
            local character, myRoot, humanoid = tbl12.Char()

            if character and myRoot and humanoid and humanoid.Health > 0 and trollReturnCFrame then
                tbl12.Teleport(myRoot, trollReturnCFrame)
            end

            trollReturnCFrame = nil
            trollLostSince = nil
            trollLastHold = nil

            if humanoid and humanoid.PlatformStand then
                humanoid.PlatformStand = false
            end

            if character then
                tbl12.ToggleCollisions(character, true, true)
            end
        end

        Troll:AddToggle("FlingAuraTroll", {
            Text = "Fling Aura Troll",
            Default = false,
            Tooltip = "Noclips, freezes and only goes 15 studs directly below the selected player while they are standing on the ground. While they are airborne you stay hidden at your last underground position. Returns you to where you were when the target leaves. Runs the same fling as the Combat tab Fling aura on the selected target while they are within the Aura Distance of you and touching the ground",
            Callback = function(enabled)
                tbl8.FlingAuraTroll = enabled
                trollToken += 1
                local token = trollToken

                for _, connection in ipairs(trollConnections) do
                    connection:Disconnect()
                end

                table.clear(trollConnections)

                if not enabled then
                    pcall(restoreTrollState)
                    trollAnchorPlayer = nil
                    return
                end

                trollReturnCFrame = nil
                trollAnchorPlayer = nil
                trollLostSince = nil
                trollLastHold = nil

                local function validAnchor(player)
                    if not player or player.Parent ~= Players or not tbl7.SelectedPlayersTroll[player] then
                        return nil
                    end

                    if tbl12.IsProtectedPlayer(player) then
                        return nil
                    end

                    local _, root, humanoid = tbl12.Char(player)

                    if root and humanoid and humanoid.Health > 0 then
                        local map = game:GetService("Workspace"):FindFirstChild("Map")
                        local grounded = false

                        if map and (humanoid.FloorMaterial ~= Enum.Material.Air or math.abs(root.AssemblyLinearVelocity.Y) < 4) then
                            local params = RaycastParams.new()
                            params.FilterType = Enum.RaycastFilterType.Include
                            params.FilterDescendantsInstances = { map }
                            local result = game:GetService("Workspace"):Raycast(root.Position, Vector3.new(0, -5, 0), params)
                            grounded = result ~= nil and result.Instance:IsDescendantOf(map)
                        end

                        return root, grounded
                    end

                    return nil
                end

                local function getAnchor()
                    local root, grounded = validAnchor(trollAnchorPlayer)

                    if root then
                        return root, grounded
                    end

                    for player in pairs(tbl7.SelectedPlayersTroll) do
                        root, grounded = validAnchor(player)

                        if root then
                            trollAnchorPlayer = player
                            return root, grounded
                        end
                    end

                    return nil
                end

                local function holdUnder()
                    if flag11 or not tbl8.FlingAuraTroll or trollToken ~= token then
                        return
                    end

                    local myCharacter, myRoot, myHumanoid = tbl12.Char()

                    if not (myCharacter and myRoot and myHumanoid and myHumanoid.Health > 0) then
                        trollReturnCFrame = nil
                        trollLostSince = nil
                        trollLastHold = nil
                        return
                    end

                    local anchorRoot, anchorGrounded = getAnchor()

                    if not anchorRoot then
                        if trollReturnCFrame then
                            local now = os.clock()

                            if not trollLostSince then
                                trollLostSince = now
                            end

                            if now - trollLostSince >= TROLL_GRACE then
                                pcall(restoreTrollState)
                            elseif trollLastHold then
                                tbl12.ToggleCollisions(myCharacter, false, true)

                                if not myHumanoid.PlatformStand then
                                    myHumanoid.PlatformStand = true
                                end

                                tbl12.Teleport(myRoot, trollLastHold)
                            end
                        end

                        return
                    end

                    trollLostSince = nil

                    if not anchorGrounded then
                        if trollReturnCFrame and trollLastHold then
                            tbl12.ToggleCollisions(myCharacter, false, true)

                            if not myHumanoid.PlatformStand then
                                myHumanoid.PlatformStand = true
                            end

                            tbl12.Teleport(myRoot, trollLastHold)
                        end

                        return
                    end

                    if not trollReturnCFrame then
                        trollReturnCFrame = myRoot.CFrame
                    end

                    tbl12.ToggleCollisions(myCharacter, false, true)

                    if not myHumanoid.PlatformStand then
                        myHumanoid.PlatformStand = true
                    end

                    trollLastHold = anchorRoot.Position - Vector3.new(0, TROLL_DEPTH, 0)
                    tbl12.Teleport(myRoot, trollLastHold)
                end

                table.insert(trollConnections, RunService.Stepped:Connect(holdUnder))
                table.insert(trollConnections, RunService.Heartbeat:Connect(holdUnder))
                table.insert(trollConnections, RunService.RenderStepped:Connect(holdUnder))

                table.clear(trollBusy)

                local function flingTarget(player)
                    if trollBusy[player] then
                        return
                    end

                    trollBusy[player] = true

                    task.spawn(function()
                        pcall(function()
                            local _, root, humanoid = tbl12.Char(player)

                            if not (root and humanoid and humanoid.Health > 0) then
                                return
                            end

                            if not tbl12.SNO(root) then
                                return
                            end

                            if flag11 or not tbl8.FlingAuraTroll or trollToken ~= token then
                                return
                            end

                            local anchorRoot, grounded = getAnchor()

                            if not (anchorRoot and grounded and root.Parent) then
                                return
                            end

                            local _, myRoot = tbl12.Char()

                            if not myRoot then
                                return
                            end

                            root.Velocity = myRoot.CFrame.LookVector * 100 + Vector3.new(0, 25, 0)
                        end)

                        task.wait(0.03)
                        trollBusy[player] = nil
                    end)
                end

                task.spawn(function()
                    while not flag11 and tbl8.FlingAuraTroll and trollToken == token do
                        pcall(function()
                            local _, myRoot, myHumanoid = tbl12.Char()
                            local anchorRoot, grounded = getAnchor()

                            if not (myRoot and myHumanoid and myHumanoid.Health > 0 and anchorRoot and grounded and trollReturnCFrame) then
                                return
                            end

                            local auraDistance = tbl9.AuraDistance
                            local maxDistanceSquared = auraDistance * auraDistance

                            for player in pairs(tbl7.SelectedPlayersTroll) do
                                if not tbl12.IsProtectedPlayer(player) then
                                    local _, root, humanoid = tbl12.Char(player)

                                    if root and humanoid and humanoid.Health > 0 then
                                        local offset = myRoot.Position - root.Position

                                        if offset:Dot(offset) <= maxDistanceSquared then
                                            flingTarget(player)
                                        end
                                    end
                                end
                            end
                        end)

                        RunService.Heartbeat:Wait()
                    end

                    if trollToken == token then
                        for _, connection in ipairs(trollConnections) do
                            connection:Disconnect()
                        end

                        table.clear(trollConnections)
                        table.clear(trollBusy)
                        pcall(restoreTrollState)
                    end
                end)
            end,
        })
    end

    do
        local v20 = tbl15.Combat:AddLeftGroupbox("Toy Auras", "shapes")

        v20:AddDropdown("TAurasDropdown", {
            Values = { "Destroy", "Fling", "Teleport to Spawn", "Bounce", "Anchor" },
            Multi = true,
            AllowNull = true,
            Searchable = true,
            Text = "Auras",
            Tooltip = "What will you do to the toys that are near you",
            Callback = function(toyAuras)
                tbl7.ToyAuras = toyAuras
                tbl12.WakeRuntimeGate("ToyAuraEffects")
            end,
        })

        v20:AddSlider("ToyAuraDistance", {
            Text = "Aura Distance",
            Default = tbl9.ToyAuraDistance,
            Min = 5,
            Max = 31,
            Rounding = 0,
            Compact = true,
            Callback = function(toyAuraDistance)
                tbl9.ToyAuraDistance = toyAuraDistance
                tbl12.UpdateAuraVisualSettings()
            end,
        })

        v20:AddToggle("ToggleTAuras", {
            Text = "Toggle Toy Auras",
            Default = false,
            Callback = function(toyAuras)
                tbl8.ToyAuras = toyAuras
                tbl12.WakeRuntimeGate("ToyAuraEffects")
                tbl12.RefreshAuraVisuals()
            end,
        })

        v20:AddToggle("ToyAuraVisualizer", {
            Text = "Show Toy Aura Radius",
            Default = false,
            Callback = function(toyAuraVisualizer)
                tbl8.ToyAuraVisualizer = toyAuraVisualizer
                tbl12.RefreshAuraVisuals()
            end,
        }):AddColorPicker("ToyAuraVisualColor", {
            Default = tbl7.AuraVisualSettings.ToyAuraColor,
            Title = "Toy Aura Color",
            Callback = function(toyAuraColor)
                tbl7.AuraVisualSettings.ToyAuraColor = toyAuraColor
                tbl12.UpdateAuraVisualSettings()
            end,
        })
    end

    do
        local Antis = tbl15.Invincibility:AddLeftGroupbox("Antis", "brick-wall-shield")

        Antis:AddToggle("AntiGrab", {
            Text = "Anti Grab",
            Default = false,
            Tooltip = "The most default anti-grab",
            Callback = function(antiGrab)
                tbl8.AntiGrab = antiGrab
                tbl12.AntiGrab()
            end,
        })

        Antis:AddToggle("GucciAntiGrab", {
            Text = "[Gucci] Anti Grab",
            Default = false,
            Tooltip = "Can't be touched.",
            Callback = function(arg)
                tbl12.SetGucciAntiGrab(arg)
            end,
        })

        Antis:AddToggle("AntiBlobman", {
            Text = "Anti Blobman",
            Default = false,
            Tooltip = "People can't grab you using Blobman",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AntiBlobman", arg)
            end,
        })

        Antis:AddToggle("AntiInputLag", {
            Text = "Anti Network Ownership",
            Default = false,
            Tooltip = "Anti Blob-kill, etc.",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AntiInputLag", arg)
            end,
        })

        Antis:AddToggle("AntiExplosion", {
            Text = "Anti Explosion",
            Default = false,
            Tooltip = "Makes you not able to be exploded",
            Callback = function(antiExplosion)
                tbl8.AntiExplosion = antiExplosion
            end,
        })

        Antis:AddToggle("AntiBurn", {
            Text = "Anti Burn",
            Default = false,
            Tooltip = "Makes you not able to be burnt",
            Callback = function(antiBurn)
                tbl8.AntiBurn = antiBurn
            end,
        })

        Antis:AddToggle("AntiVoid", {
            Text = "Anti Void",
            Default = false,
            Tooltip = "Teleports you up if you go far down into the void",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AntiVoid", arg)
            end,
        })

        Antis:AddToggle("AntiKick", {
            Text = "Anti Kick",
            Default = false,
            Tooltip = "Default shuriken anti-kick",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AntiKick", arg)
                tbl12.WakeRuntimeGate("PCLDTracking")
            end,
        })

        Antis:AddToggle("AntiKick2", {
            Text = "[Break PCLD] Anti Kick",
            Default = false,
            Tooltip = "Unable to get kicked at all",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AntiKick2", arg)
            end,
        })

        Antis:AddToggle("AntiSticky", {
            Text = "Anti Sticky",
            Default = false,
            Tooltip = "Protects your character from sticky toys",
            Callback = function(antiSticky)
                tbl8.AntiSticky = antiSticky

                task.spawn(function()
                    while tbl8.AntiSticky and task.wait(0.1) do
                        local v20 = tbl12.Char()

                        if v20 then
                            for _, v21 in pairs(v20:QueryDescendants("BasePart")) do
                                for _, v22 in pairs(v21:GetConnectedParts()) do
                                    if not (v22.Name ~= "StickyPart" or v22:IsDescendantOf(v17) or v22:IsDescendantOf(workspace.PlotItems) and not localPlayer.InOwnedPlot.Value) then
                                        for _, child in pairs(v22:GetChildren()) do
                                            if child:IsA("TouchInterest") then
                                                child:Destroy()
                                            end
                                        end

                                        local parent2 = v22.Parent

                                        if parent2 then
                                            local v23 = tbl12.FindNicePart(parent2)

                                            if v23 then
                                                tbl12.Grab(v23)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end)
            end,
        })

        Antis:AddToggle("AntiSnowball", {
            Text = "Anti Snowball",
            Default = false,
            Tooltip = "Prevents you from getting snowballed",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AntiSnowball", arg)

                if not arg then
                    local v20 = tbl12.Char()
                    if not v20 then
                        return
                    end
                    tbl12.ToggleCollisions(v20, true)
                end
            end,
        })

        Antis:AddToggle("AntiBanana", {
            Text = "Anti Banana",
            Default = false,
            Tooltip = "Bananas won't touch you",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AntiBanana", arg)
            end,
        })

        Antis:AddToggle("AntiPaint", {
            Text = "Anti Paint",
            Default = false,
            Tooltip = "You won't get painted",
            Callback = function(antiPaint)
                tbl8.AntiPaint = antiPaint

                task.spawn(function()
                    local tbl16 = {}

                    local function fn21(descendant)
                        if descendant:IsA("BasePart") and descendant.Name == "PaintPlayerPart" then
                            descendant.CanTouch = not antiPaint

                            if antiPaint then
                                tbl16[descendant] = descendant:GetPropertyChangedSignal("CanTouch"):Connect(function()
                                    if not tbl8.AntiPaint then
                                        return
                                    end
                                    descendant.CanTouch = false
                                end)
                            end
                        end
                    end

                    for _, v20 in pairs(workspace:QueryDescendants("BasePart#PaintPlayerPart")) do
                        fn21(v20)
                    end

                    if antiPaint then
                        local connection = workspace.DescendantAdded:Connect(fn21)

                        repeat
                            task.wait()
                        until not tbl8.AntiPaint

                        connection:Disconnect()

                        for _, v20 in pairs(tbl16) do
                            v20:Disconnect()
                        end
                    end
                end)
            end,
        })

        Antis:AddToggle("AntiPoison", {
            Text = "Anti Poison",
            Default = false,
            Tooltip = "Poison parts won't kill you",
            Callback = function(arg)
                local hole = map:FindFirstChild("Hole")
                local poisonBigHole = hole and hole:FindFirstChild("PoisonBigHole")
                hole = hole and hole:FindFirstChild("PoisonSmallHole")

                for _, v20 in pairs({ poisonBigHole, hole }) do
                    if v20 then
                        local poisonHurtPart = v20:FindFirstChild("PoisonHurtPart")
                        local paintPlayerPart = v20:FindFirstChild("PaintPlayerPart")

                        if poisonHurtPart then
                            poisonHurtPart.CanTouch = not arg
                        end

                        if paintPlayerPart then
                            paintPlayerPart.CanTouch = not arg
                        end
                    end
                end
            end,
        })

        Antis:AddToggle("AntiLag", {
            Text = "Anti Lag",
            Default = false,
            Tooltip = "Anti Line-Lag & Sticky-Lag",
            Callback = function(arg)
                local enabled = not arg
                if enabled and tbl7.LookFigures.Enabled then
                    toggles.AntiLag:SetValue(true)
                    return
                end
                localPlayer.PlayerScripts.CharacterAndBeamMove.Enabled = enabled
                localPlayer.PlayerScripts.StickyPartsTouchDetection.Enabled = enabled
                tbl12.SetAntiShurikenLag(arg)

                if arg then
                    task.delay(1.5, function()
                        if flag11 or not toggles.AntiLag.Value then
                            return
                        end

                        for _, v20 in pairs(tbl7.PlayerList) do
                            local v21 = tbl12.Char(v20)

                            if v21 then
                                for _, child in pairs(v21:GetChildren()) do
                                    if child.Name == "GrabParts" then
                                        child:Destroy()
                                    end
                                end
                            end
                        end
                    end)
                end
            end,
        })

        Antis:AddToggle("AutoAntiLag", {
            Text = "Auto Anti Lag",
            Default = true,
            Tooltip = "Enables anti-lag for you if too low fps",
            Callback = function(autoAntiLag)
                tbl8.AutoAntiLag = autoAntiLag
            end,
        })

        Antis:AddToggle("AntiInvis", {
            Text = "Anti Invis",
            Default = false,
            Tooltip = "Makes any invisible players visible",
            Callback = function()
                task.spawn(function()
                    while toggles.AntiInvis and toggles.AntiInvis.Value do
                        for _, v20 in tbl7.PlayerList, nil, nil do
                            if v20 ~= localPlayer then
                                local v21, v22, v23 = tbl12.Char(v20)

                                if v22 then
                                    v22.Massless = false
                                end

                                if v23 and v23.Sit and v23.SeatPart then
                                    local seatPart = v23.SeatPart
                                    local seatWeld = seatPart:FindFirstChild("SeatWeld")

                                    if seatPart.Parent and seatWeld and not seatWeld.Enabled then
                                        seatWeld.Enabled = true
                                    end
                                end
                            end
                        end

                        task.wait(0.1)
                    end
                end)
            end,
        })

        Antis:AddToggle("AutoReset", {
            Text = "Auto Reset",
            Default = true,
            Tooltip = "Checks for kick frame and resets when needed",
            Callback = function(autoReset)
                tbl8.AutoReset = autoReset
            end,
        })

        Antis:AddToggle("LoopTP", {
            Text = "Loop TP",
            Default = false,
            Tooltip = "Teleports you infinitely so you're unable to be grabbed",
            Callback = function(loopTP)
                tbl8.LoopTP = loopTP

                task.spawn(function()
                    local v20
                    v20, v20 = tbl12.Char()
                    local cFrame2

                    if v20 then
                        cFrame2 = v20.CFrame
                    else
                        cFrame2 = CFrame.new(0, -5, 0)
                    end

                    while tbl8.LoopTP and fn20(0.04) do
                        local v21 = tbl12.Char()

                        if v21 then
                            local random = math.random
                            local cframe = CFrame.new(math.random(-1000, 1000), -7.35, random(-1000, 1000))
                            tbl12.PivotTo(v21, cframe)
                        end
                    end

                    local v21 = tbl12.Char()

                    if v21 then
                        tbl12.PivotTo(v21, cFrame2)
                    end
                end)
            end,
        })
    end

    do
        local Miscellaneous = tbl15.Invincibility:AddRightGroupbox("Miscellaneous", "bolt")

        Miscellaneous:AddToggle("DisblVoid", {
            Text = "Disable Void",
            Default = true,
            Tooltip = "Makes you not get killed in void",
            DisabledTooltip = "This function is currently being managed by another function.",
            Callback = function(destroyVoid)
                tbl8.DestroyVoid = destroyVoid

                if destroyVoid then
                    workspace.FallenPartsDestroyHeight = (0 / 0)
                else
                    workspace.FallenPartsDestroyHeight = -100
                end
            end,
        })

        Miscellaneous:AddToggle("WaterWalk", {
            Text = "Water Walk",
            Default = false,
            Tooltip = "Walk on water",
            Callback = function(arg)
                for _, child in pairs(alwaysHereTweenedObjects.Ocean.Object.ObjectModel:GetChildren()) do
                    local tbl16 = tbl7.WaterPartStates[child]

                    if arg and not tbl16 then
                        tbl16 = { child.CanCollide, child.Transparency }
                        tbl7.WaterPartStates[child] = tbl16
                    end

                    if arg then
                        child.CanCollide = true

                        if child.Transparency ~= 1 and tbl16[2] ~= 1 then
                            child.Transparency = 0.5
                        end
                    elseif tbl16 then
                        child.CanCollide = tbl16[1]
                        local transparency

                        if toggles.CustomWaterT and toggles.CustomWaterT.Value then
                            transparency = 1
                        else
                            transparency = tbl16[2]
                        end

                        child.Transparency = transparency

                        if not (toggles.CustomWaterT and toggles.CustomWaterT.Value) then
                            tbl7.WaterPartStates[child] = nil
                        end
                    end
                end
            end,
        })

        Miscellaneous:AddToggle("DeleteBarriers", {
            Text = "Noclip Barrier",
            Default = false,
            Callback = function(arg)
                local plots = workspace:FindFirstChild("Plots")
                if not plots then
                    return
                end

                for _, child in ipairs(plots:GetChildren()) do
                    local barrier = child:FindFirstChild("Barrier")

                    if barrier then
                        for _, child2 in ipairs(barrier:GetChildren()) do
                            if child2:IsA("BasePart") and child2.Name == "PlotBarrier" then
                                child2.CanCollide = not arg
                            end
                        end
                    end
                end
            end,
        })

        Miscellaneous:AddToggle("OtherInvCollisions", {
            Text = "Anti-Fling [Objects Noclip]",
            Default = false,
            Callback = function(arg)
                if arg then
                    task.spawn(function()
                        while task.wait(0.1) and toggles.OtherInvCollisions.Value and not flag11 do
                            for _, v20 in tbl12.Char():QueryDescendants("BasePart") do
                                PhysicsService:SetPartCollisionGroup(v20, "PlotPlayers")
                            end
                        end

                        for _, v20 in tbl12.Char():QueryDescendants("BasePart") do
                            local v21 = PhysicsService
                            local setPartCollisionGroup = v21.SetPartCollisionGroup
                            local str5

                            if not localPlayer.InOwnedPlot.Value then
                                str5 = "Players"
                            else
                                str5 = "PlotPlayers"
                            end

                            setPartCollisionGroup(v21, v20, str5)
                        end
                    end)
                end
            end,
        })

        local LastGrabbedLabel = Miscellaneous:AddLabel("LastGrabbedLabel", { Text = "Last person who grabbed you: nobody", DoesWrap = true })

        tbl12.UpdateLastGrabbedLabel = function()
            LastGrabbedLabel:SetVisible(tbl9.WhoGrabbed ~= nil)

            if tbl9.WhoGrabbed then
                LastGrabbedLabel:SetText("Last person who grabbed you: " .. tbl9.WhoGrabbed)
            end
        end
    end

    tbl12.UpdateLastGrabbedLabel()

    do
        local v20 = tbl15.Invincibility:AddLeftGroupbox("Counter-attack", "airplay")

        v20:AddDropdown("CADropdown", {
            Values = { "Grab", "Kill", "Void", "Delete Limbs", "Fling", "Teleport to Spawn", "Anchor" },
            Default = "Kill",
            Multi = false,
            Text = "Consequences",
            Tooltip = "What will you do when someone touches you and you have Counter Attack on",
            Callback = function(counterMethod)
                tbl9.CounterMethod = counterMethod
            end,
        })

        v20:AddToggle("CAToggle", {
            Text = "Counter Attack",
            Default = false,
            Tooltip = "People who touch you will have the selected consequences",
            Callback = function(counterAttack)
                tbl8.CounterAttack = counterAttack
            end,
        })

        local v21 = v20:AddDependencyBox()
        v21:SetupDependencies({ { options.CADropdown, "Delete Limbs" } })
        v21:AddDivider("Delete Limb Settings")

        v21:AddDropdown("deleteLimbsCounterBoxDropdown", {
            Values = { "Legs", "Arms", "All" },
            Default = 3,
            Multi = false,
            Searchable = true,
            Text = "Limbs to delete",
            Tooltip = "What limbs will you delete",
            Callback = function(targetedLimbCA)
                tbl9.TargetedLimbCA = targetedLimbCA
            end,
        })
    end

    do
        local Config = tbl15.Invincibility:AddRightGroupbox("Config", "settings")

        Config:AddSlider("AntiLagSens", {
            Text = "Auto Anti-Lag Sensitivity",
            Default = 3,
            Min = 1,
            Max = 20,
            Suffix = " FPS",
            Callback = function(antiLagSens)
                tbl9.AntiLagSens = antiLagSens
            end,
        })

        Config:AddDivider("Auto Reset")

        Config:AddToggle("AutoLeave", {
            Text = "Auto Leave",
            Default = true,
            Tooltip = "Leaves after four detected kick flags instead of continuing to reset",
            Callback = function(autoLeave)
                tbl8.AutoLeave = autoLeave
            end,
        })

        Config:AddDivider("Anti-Grabs")

        Config:AddDropdown("AGTDropdown", {
            Values = { "Normal", "No Ragdoll", "Anti-Kill", "Escapes Anything, but buggy" },
            Default = 1,
            Multi = false,
            Text = "Anti-Grab Type",
            Tooltip = "Type of default Anti-Grab",
            Callback = function(agType)
                tbl9.AGType = agType
            end,
        })

        Config:AddDropdown("GTDropdown", {
            Values = { "Blobman", "Tractor [Invisible]", "Train [Invisible]", "Sleigh [Invisible]" },
            Default = 1,
            Multi = false,
            Text = "Gucci Type",
            Tooltip = "What vehicle will you sit on during Gucci Anti Grab",
            Callback = function(arg)
                if arg == "Blobman" then
                    tbl9.GucciType = "CreatureBlobman"
                elseif arg == "Tractor [Invisible]" then
                    tbl9.GucciType = "TractorGreen"
                elseif arg == "Train [Invisible]" then
                    tbl9.GucciType = "Train"
                elseif arg == "Sleigh [Invisible]" then
                    tbl9.GucciType = "SantaSleigh"
                end
            end,
        })

        Config:AddDivider("Anti Net-Owner")

        Config:AddDropdown("AITDropdown", {
            Values = {
                "FoodHamburger",
                "InstrumentDrumBongos",
                "InstrumentBrassTrumpet",
                "InstrumentBrassBugle",
                "InstrumentVoiceMicrophone",
                "InstrumentWoodwindOcarina",
                "InstrumentGuitarUkulele",
                "InstrumentGuitarLyre",
                "InstrumentGuitarBanjo",
                "InstrumentGuitarAcoustic",
                "CupMugBrown",
                "CupMugWhite",
                "FoodBanana",
                "FoodBread",
                "FoodBroccoli",
                "FoodCakePink",
                "FoodCoconut",
                "FoodDippyEgg",
                "FoodDonut",
                "FoodFrenchFries",
                "FoodHotdog",
                "FoodMayonnaise",
                "FoodMeatStick",
                "FoodMushroomPoison",
                "FoodPizzaCheese",
                "FoodPizzaPepperoni",
                "FoodSodaCan",
                "PoopPile",
                "PoopPileSparkle",
            },
            Default = 1,
            Multi = false,
            Text = "Type",
            Tooltip = "What interactable item will you use when doing Anti Net-Owner",
            Callback = function(antiInputType)
                tbl9.AntiInputType = antiInputType
            end,
        })

        Config:AddSlider("AntiInpLagDel", {
            Text = "Grab & Drop Delay",
            Default = 0.05,
            Min = 0,
            Max = 0.3,
            Suffix = " sec",
            Rounding = 2,
            Callback = function(inputLgDelay)
                tbl9.InputLgDelay = inputLgDelay
            end,
        })

        Config:AddLabel("Below 0.05 can cause high ping")

        Config:AddSlider("ItemTransAK", {
            Text = "Item Transparency",
            Default = tbl9.AILTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Callback = function(ailTransparency)
                tbl9.AILTransparency = ailTransparency
            end,
        })

        Config:AddDivider("Anti-Kick")
        local antiKickSettings = tbl7.AntiKickSettings

        local AntiKickHL = Config:AddToggle("AntiKickHL", {
            Text = "Highlight",
            Default = antiKickSettings.Highlight,
            Tooltip = "Highlights the shuriken",
            Callback = function(highlight)
                antiKickSettings.Highlight = highlight
            end,
        })

        AntiKickHL:AddColorPicker("AKFill", {
            Default = antiKickSettings.HighlightFill,
            Title = "Fill Color",
            Callback = function(highlightFill)
                antiKickSettings.HighlightFill = highlightFill
            end,
        })

        AntiKickHL:AddColorPicker("AKOutline", {
            Default = antiKickSettings.HighlightOutl,
            Title = "Outline Color",
            Callback = function(highlightOutl)
                antiKickSettings.HighlightOutl = highlightOutl
            end,
        })

        tbl12.AddRainbowToggle(Config, "RGBAKFill", "RGB Fill", "AKFill")
        tbl12.AddRainbowToggle(Config, "RGBAKOutline", "RGB Outline", "AKOutline")

        Config:AddSlider("FillTransAK", {
            Text = "Fill Transparency",
            Default = antiKickSettings.HighlightFT,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Callback = function(highlightFT)
                antiKickSettings.HighlightFT = highlightFT
            end,
        })

        Config:AddSlider("OutlTransAK", {
            Text = "Outline Transparency",
            Default = antiKickSettings.HighlightOT,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Callback = function(highlightOT)
                antiKickSettings.HighlightOT = highlightOT
            end,
        })

        Config:AddSlider("ShurTransAK", {
            Text = "Shuriken Transparency",
            Default = antiKickSettings.Transparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Callback = function(transparency)
                antiKickSettings.Transparency = transparency
            end,
        })
    end

    do
        local selectedPlayers = tbl7.SelectedPlayers
        tbl12.CreatePlayerDropdown(tbl15.Target:AddLeftGroupbox("Target", "circle-user-round"), "Target", selectedPlayers)
    end

    do
        local Apply = tbl15.Target:AddLeftGroupbox("Apply", "dock")
        tbl12.CreateLoopToggle(Apply, "LoopApplyMethodTSel", "LoopApplyMethodT", false, false, tbl7.SelectedPlayers)
        tbl12.CreateLoopToggle(Apply, "LoopApplyMethodTServ", "LoopApplyMethodTServer", true, false, tbl7.SelectedPlayers)
        tbl12.CreateApplyButton(Apply, false, false, tbl7.SelectedPlayers)
        tbl12.CreateApplyButton(Apply, true, false, tbl7.SelectedPlayers)
    end

    do
        local v20 = tbl15.Target:AddRightGroupbox("Method Settings", "apple")

        v20:AddDropdown("MethodSettingsTargets", {
            Values = {
                "Kick",
                "Void",
                "Kill",
                "Bring",
                "Destroy Food",
                "Remove Gucci",
                "Remove Invisibility",
                "Delete Seatables",
            },
            Multi = true,
            AllowNull = true,
            Text = "Methods",
            Callback = function(targetMethods)
                tbl7.TargetMethods = targetMethods
            end,
        })

        local v21 = v20:AddDependencyBox()
        v21:SetupDependencies({ { options.MethodSettingsTargets, "Kick" } })
        v21:AddDivider("Kick Settings")

        v21:AddDropdown("NKDelayConf", {
            Values = { "Normal", "Faster but worse" },
            Multi = false,
            Default = 1,
            Text = "Delay Mode",
            Callback = function(nkDelayMode)
                tbl9.NKDelayMode = nkDelayMode
            end,
        })

        v21:AddToggle("RagdollNK", {
            Text = "Loop Ragdoll",
            Default = true,
            Callback = function(ragdollInNK)
                tbl8.RagdollInNK = ragdollInNK
            end,
        })

        v21:AddToggle("AntiKickRemoverNK", {
            Text = "Remove Anti-Kick",
            Default = true,
            Callback = function(deleteShurInNK)
                tbl8.DeleteShurInNK = deleteShurInNK
            end,
        })

        v21:AddToggle("EKIToggle", {
            Text = "Experimental Kick Improvements [BETA]",
            Risky = true,
            Default = tbl8.EKI,
            Tooltip = "Improves the kick, but can get very buggy! This also doesn't work on bad executors",
            DisabledTooltip = "Missing executor API: " .. compat.MissingText("Experimental Kick Improvements"),
            Disabled = not compat.IsSupported("Experimental Kick Improvements"),
            Callback = function(eki)
                tbl8.EKI = eki
            end,
        })

        v21:AddSlider("HeightNK", {
            Text = "Kick Height",
            Default = 15,
            Min = 0,
            Max = 28,
            Compact = true,
            Rounding = 0,
            Callback = function(nkOffset)
                tbl9.NKOffset = nkOffset
            end,
        })

        v21:AddButton({
            Text = "TP to Void Platform",
            Tooltip = "Teleports you to a platform where victim cant spawn anti-kick shurikens, though it affects you as well [Only works when you have Anti-Kick on and only works good on cheaters]",
            Func = function()
                local v22
                v22, v22 = tbl12.Char()

                if v22 then
                    tbl12.Teleport(v22, part3.CFrame + Vector3.new(0, 10, 0))
                end
            end,
        })

        v21:AddDivider("Kick Server Settings")

        v21:AddDropdown("KickServerMethod", {
            Values = { "Circle + Lag", "Void" },
            Multi = false,
            Default = 1,
            Text = "Kick Server Method",
            Callback = function(kickServerMethod)
                tbl9.KickServerMethod = kickServerMethod
            end,
        })

        local v22 = v20:AddDependencyBox()
        v22:SetupDependencies({ { options.MethodSettingsTargets, "Remove Gucci" } })
        v22:AddDivider("Remove-Gucci Settings")

        v22:AddToggle("RagdollInRG", {
            Text = "Break Player? [Inf Ragdoll]",
            Default = false,
            Tooltip = "This takes 1.5 seconds, use only if you have time!",
            Callback = function(ragdollInRG)
                tbl8.RagdollInRG = ragdollInRG
            end,
        })

        v22:AddButton({
            Text = "Fix Gucci Remover",
            Tooltip = "Fixes Remove Gucci bugs if it's not working",
            Func = function()
                for k in tbl7.SelectedPlayers, nil, nil do
                    local v23, v24 = tbl12.GetInventory(k)

                    if v23 then
                        for _, v25 in v23:GetChildren() do
                            local vehicleSeat = v25:FindFirstChildWhichIsA("VehicleSeat") or v25:FindFirstChildWhichIsA("Seat")

                            if vehicleSeat then
                                tbl12.ResetGucciSeat(vehicleSeat)
                            end
                        end

                        if v24 then
                            for _, v25 in v24:GetChildren() do
                                local vehicleSeat = v25:FindFirstChildWhichIsA("VehicleSeat") or v25:FindFirstChildWhichIsA("Seat")

                                if vehicleSeat then
                                    tbl12.ResetGucciSeat(vehicleSeat)
                                end
                            end
                        end
                    end
                end
            end,
        })
    end

    do
        local selectedPlayersBlob = tbl7.SelectedPlayersBlob
        tbl12.CreatePlayerDropdown(tbl15.Blobman:AddLeftGroupbox("Target", "circle-user-round"), "Blobman", selectedPlayersBlob)
    end

    do
        local Apply = tbl15.Blobman:AddLeftGroupbox("Apply", "dock")
        tbl12.CreateLoopToggle(Apply, "LoopApplyMethodSel", "LoopApplyMethod", false, true, tbl7.SelectedPlayersBlob)
        tbl12.CreateLoopToggle(Apply, "LoopApplyMethodServ", "LoopApplyMethodServer", true, true, tbl7.SelectedPlayersBlob)
        tbl12.CreateApplyButton(Apply, false, true, tbl7.SelectedPlayersBlob)
        tbl12.CreateApplyButton(Apply, true, true, tbl7.SelectedPlayersBlob)
    end

    do
        local Settings = tbl15.Blobman:AddRightGroupbox("Settings", "settings")

        local autoSeatToken = 0

        Settings:AddToggle("AutoSeatBlobman", {
            Text = "Auto Sit Blobman",
            Default = false,
            Callback = function(autoSeatBlobman)
                tbl8.AutoSeatBlobman = autoSeatBlobman
                autoSeatToken += 1
                local token = autoSeatToken

                if not autoSeatBlobman then
                    return
                end

                task.spawn(function()
                    while not flag11 and tbl8.AutoSeatBlobman and autoSeatToken == token and task.wait(0.1) do
                        pcall(tbl14.Sit)
                    end
                end)
            end,
        })

        Settings:AddToggle("FreezeBlob", { Text = "Freeze Blobman", Default = false, Callback = tbl14.SetFrozen })
    end

    do
        local v20 = tbl15.Blobman:AddRightGroupbox("Method Settings", "apple")

        v20:AddDropdown("MethodSettingsBlobs", {
            Values = { "Kick", "Kill", "Bring", "Grab", "Lock", "Follow", "Remove Gucci" },
            Default = 1,
            Multi = false,
            Text = "Blobman Method",
            Callback = function(blobMethod)
                tbl9.BlobMethod = blobMethod
            end,
        })

        v20:AddDivider()
        local v21 = v20:AddDependencyBox()
        v21:SetupDependencies({ { options.MethodSettingsBlobs, "Kick" } })

        v21:AddDropdown("KickSettingBlob", {
            Values = { "Grab-Drop", "Grab-Release" },
            Default = 1,
            Multi = false,
            Text = "Kick Method",
            Callback = function(arg)
                if arg == "Grab-Drop" then
                    tbl9.BKMethod = 1
                elseif arg == "Grab-Release" then
                    tbl9.BKMethod = 2
                end
            end,
        })

        v21:AddToggle("ShurikenDeleteBlob", {
            Text = "Remove Anti-Kick [Sticky]",
            Default = true,
            Callback = function(deleteShurInBlobK)
                tbl8.DeleteShurInBlobK = deleteShurInBlobK
            end,
        })

        local v22 = v21:AddDependencyBox()
        v22:SetupDependencies({ { options.KickSettingBlob, "Grab-Drop" } })

        v22:AddToggle("NetOwninKick", {
            Default = false,
            Text = "Net Owner Spam",
            Callback = function(networkOwnerInKick)
                tbl8.NetworkOwnerInKick = networkOwnerInKick
            end,
        })

        v21:AddDivider()
        v21:AddSlider("BlobKickX", { Text = "X Offset", Default = 0, Min = -5, Max = 5, Compact = true, Rounding = 1 })
        v21:AddSlider("BlobKickY", { Text = "Y Offset", Default = 25, Min = 10, Max = 40, Compact = true, Rounding = 1 })
        v21:AddSlider("BlobKickZ", { Text = "Z Offset", Default = 0, Min = -5, Max = 5, Compact = true, Rounding = 1 })
    end

    do
        local Barrier = tbl15.Toys:AddRightGroupbox("Barrier", "circle-slash")
        local flag12 = false
        local flag13 = false

        Barrier:AddToggle("BreakBarrierT", {
            Text = "Disable House Barrier",
            Default = false,
            Tooltip = "Disables the destruction of non-house toys inside houses and vice-versa",
            Callback = function(arg)
                flag12 = arg and not flag11
                if not flag12 or flag13 then
                    return
                end
                flag13 = true

                task.spawn(function()
                    local FoodHamburger = nil
                    local v20 = nil
                    local v21 = nil
                    local flag14 = false

                    local function fn21()
                        if v21 and v20 and v20.Parent and localPlayer.Character and v20:IsDescendantOf(localPlayer.Character) then
                            tbl12.Teleport(v20, v21)
                        end

                        v21 = nil
                        v20 = nil

                        if flag14 then
                            tbl7.States.Owning = false
                            flag14 = false
                        end

                        if FoodHamburger then
                            tbl7.ToyAuraReserved[FoodHamburger] = nil
                            tbl12.DestroyToy(FoodHamburger)
                            FoodHamburger = nil
                        end
                    end

                    local ok, result = pcall(function()
                        if tbl12.IsBarrierBroken() then
                            if flag12 then
                                fn18("Barrier is already broken!")

                                if toggles.DeleteBarriers then
                                    toggles.DeleteBarriers:SetValue(true)
                                end
                            end

                            return
                        end

                        while true do
                            if flag12 and task.wait() then
                                local v22, v23, v24 = tbl12.Char()

                                if not (v23 and v24 and v24.Health > 0) or tbl7.States.Owning then
                                    continue
                                else
                                    local function fn22()
                                        return flag12 and localPlayer.Character == v22 and v23.Parent and v24.Health > 0
                                    end

                                    FoodHamburger = tbl12.SpawnToy("FoodHamburger", nil, 4, true)

                                    if not FoodHamburger then
                                        continue
                                    else
                                        local holdPart = FoodHamburger:WaitForChild("HoldPart", 0.35)
                                        local holdItemRemoteFunction = holdPart and holdPart:WaitForChild("HoldItemRemoteFunction", 0.35)
                                        local rigidConstraint = holdItemRemoteFunction and holdPart:WaitForChild("RigidConstraint", 0.35)

                                        if not (fn22() and holdItemRemoteFunction and rigidConstraint) then
                                            fn21()
                                            continue
                                        else
                                            while fn22() and tbl7.States.Owning do
                                                task.wait()
                                            end

                                            if not fn22() then
                                                fn21()
                                                break
                                            else
                                                local cFrame2 = v23.CFrame
                                                v20 = v23
                                                v21 = cFrame2
                                                flag14 = true
                                                tbl7.States.Owning = true
                                                tbl12.Teleport(v23, workspace.Waypoints.BlueHouse)
                                                local now2 = os.clock()

                                                while true do
                                                    task.wait()
                                                    if not (not fn22() or localPlayer.InPlot.Value or os.clock() - now2 > 0.7) then
                                                        continue
                                                    end
                                                    break
                                                end

                                                if not fn22() or not localPlayer.InPlot.Value then
                                                    fn21()
                                                    continue
                                                else
                                                    local v25 = FoodHamburger

                                                    task.spawn(function()
                                                        if fn22() and v25.Parent and holdItemRemoteFunction.Parent then
                                                            pcall(function()
                                                                holdItemRemoteFunction:InvokeServer(v25, v22)
                                                            end)
                                                        end
                                                    end)

                                                    local now3 = os.clock()

                                                    while true do
                                                        task.wait()
                                                        if not (not fn22() or not rigidConstraint.Parent or rigidConstraint.Attachment1 or os.clock() - now3 > 0.7) then
                                                            continue
                                                        end
                                                        break
                                                    end

                                                    if not fn22() or not rigidConstraint.Parent or not rigidConstraint.Attachment1 then
                                                        fn21()
                                                        continue
                                                    else
                                                        tbl12.DestroyToy(FoodHamburger)
                                                        tbl7.ToyAuraReserved[FoodHamburger] = nil
                                                        FoodHamburger = nil
                                                        task.wait(0.5)
                                                        fn21()

                                                        if not fn22() then
                                                            break
                                                        else
                                                            task.wait(1)

                                                            if flag12 and tbl12.IsBarrierBroken() then
                                                                if flag12 then
                                                                    fn18("Barrier has been broken!")

                                                                    if toggles.DeleteBarriers then
                                                                        toggles.DeleteBarriers:SetValue(true)
                                                                    end
                                                                end

                                                                break
                                                            else
                                                                continue
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end

                            break
                        end
                    end)

                    fn21()
                    flag13 = false

                    if not ok then
                    end
                end)
            end,
        })

        Barrier:AddLabel("BarrierStatus", { Text = "Current barrier status: Active" })
    end

    do
        local Effects = tbl15.Toys:AddRightGroupbox("Effects", "flask-conical")
        tbl12.CreatePlayerDropdown(Effects, "Toy Effects", tbl7.SelectedPlayersEffect)
        Effects:AddDivider("Method")

        Effects:AddDropdown("MethodSettingsTEf", {
            Values = { "Oven", "Microwave", "Campfire", "Banana", "Delete Limbs", "Fling" },
            Multi = true,
            AllowNull = true,
            Text = "Effects",
            Callback = function(toyEffects)
                tbl7.ToyEffects = toyEffects

                if not toyEffects.Fling then
                    tbl12.ClearFling()
                end
            end,
        })

        tbl12.CreateLoopToggle(Effects, "LoopApplyMethodEFSel", "LoopApplyMethodEF", false, false, tbl7.SelectedPlayersEffect, tbl12.ProcessToyEffects)
        tbl12.CreateLoopToggle(Effects, "LoopApplyMethodEFServ", "LoopApplyMethodEFServer", true, false, tbl7.SelectedPlayersEffect, tbl12.ProcessToyEffects)
        tbl12.CreateApplyButton(Effects, false, false, tbl7.SelectedPlayersEffect, tbl12.ProcessToyEffects)
        tbl12.CreateApplyButton(Effects, true, false, tbl7.SelectedPlayersEffect, tbl12.ProcessToyEffects)
        local v20 = Effects:AddDependencyBox()
        v20:SetupDependencies({ { options.MethodSettingsTEf, "Delete Limbs" } })
        v20:AddDivider("Delete Limb Settings")

        v20:AddDropdown("BLTEDropdown", {
            Values = { "Legs", "Arms", "All" },
            Default = 3,
            Multi = false,
            Searchable = true,
            Text = "Limbs to delete",
            Tooltip = "What limbs will you delete in the delete limbs toy effect",
            Callback = function(targetedLimbTE)
                tbl9.TargetedLimbTE = targetedLimbTE
            end,
        })

        local v21 = Effects:AddDependencyBox()
        v21:SetupDependencies({ { options.MethodSettingsTEf, "Fling" } })
        v21:AddDivider("Fling Settings")

        v21:AddDropdown("FlingMethod", {
            Values = { "PalletLightBrown", "YouDecoy", "GlassBoxGray", "TableWoodTwoLegs", "TableWoodFourLegsBrown", "TableSmallLabTable", "NormalShelves", "" },
            Default = "PalletLightBrown",
            Multi = false,
            Text = "Fling Method",
            Callback = function(method)
                if tbl7.FlingState.Method ~= method then
                    tbl12.ClearFling()
                end

                tbl7.FlingState.Method = method
            end,
        })
    end

    do
        local v20 = tbl15.Toys:AddLeftGroupbox("Toys Aura", "tornado")
        local toysAuraSettings = tbl7.ToysAuraSettings

        local function fn21(arg, arg2, arg3)
            v20:AddToggle(arg, {
                Text = arg2,
                Default = toysAuraSettings[arg3],
                Callback = function(arg4)
                    toysAuraSettings[arg3] = arg4

                    if arg3 == "Enabled" then
                        tbl12.SetToysAuraConnection(arg4)
                        tbl12.WakeRuntimeGate("ToyAuraEffects")
                    end
                end,
            })
        end

        local function fn22(arg, arg2, arg3, min, max, rounding, arg4)
            local v21 = v20
            local addSlider = v21.AddSlider
            local tbl16 = { Text = arg2 }
            local v22

            if arg4 then
                v22 = toysAuraSettings[arg3][arg4]
            else
                v22 = toysAuraSettings[arg3]
            end

            tbl16.Default = v22
            tbl16.Min = min
            tbl16.Max = max
            tbl16.Compact = true
            tbl16.Rounding = rounding

            tbl16.Callback = function(arg5)
                if not arg4 then
                    toysAuraSettings[arg3] = arg5
                    return
                end
                local v23 = toysAuraSettings[arg3]
                local x

                if arg4 == "X" then
                    x = arg5
                else
                    x = v23.X
                end

                local y

                if arg4 == "Y" then
                    y = arg5
                else
                    y = v23.Y
                end

                if arg4 ~= "Z" then
                    arg5 = v23.Z
                end

                local v24 = toysAuraSettings
                local v25 = arg3
                local cframe

                if arg3 == "Offset" then
                    cframe = CFrame.new(x, y, arg5)
                else
                    cframe = Vector3.new(x, y, arg5)
                end

                v24[v25] = cframe
            end

            addSlider(v21, arg, tbl16)
        end

        fn21("ToggleToysAura", "Enabled", "Enabled")

        v20:AddDropdown("ShapesDropdown", {
            Values = tbl13.ShapeNames,
            Default = table.find(tbl13.ShapeNames, toysAuraSettings.Shape) or 1,
            Multi = false,
            Searchable = true,
            Text = "Shape",
            Callback = function(shape)
                toysAuraSettings.Shape = shape
            end,
        })

        v20:AddDivider("Grabbing")

        v20:AddDropdown("GrabTypeDropdown", {
            Values = { "Aura", "Grab", "None" },
            Default = table.find({ "Aura", "Grab", "None" }, toysAuraSettings.OwnType) or 1,
            Multi = false,
            Searchable = true,
            Text = "Grab Type",
            Callback = function(ownType)
                toysAuraSettings.OwnType = ownType
                tbl12.WakeRuntimeGate("ToyAuraEffects")
            end,
        })

        local ToysAuraLimitEnabled = v20:AddToggle("ToysAuraLimitEnabled", {
            Text = "Limit Toys",
            Default = toysAuraSettings.LimitEnabled,
            Callback = function(limitEnabled)
                toysAuraSettings.LimitEnabled = limitEnabled
                tbl13.TrimModels()
            end,
        })

        local v21 = v20:AddDependencyBox()
        v21:SetupDependencies({ { ToysAuraLimitEnabled, true } })

        v21:AddSlider("ToysAuraLimit", {
            Text = "Toys Limit",
            Default = toysAuraSettings.Limit,
            Min = 1,
            Max = 100,
            Rounding = 0,
            Compact = true,
            Callback = function(limit)
                toysAuraSettings.Limit = limit
                tbl13.TrimModels()
            end,
        })

        v20:AddToggle("ToysAuraOwnInventory", {
            Text = "Only Your Inventory",
            Default = toysAuraSettings.OwnInventoryOnly,
            Callback = function(ownInventoryOnly)
                toysAuraSettings.OwnInventoryOnly = ownInventoryOnly

                if ownInventoryOnly then
                    for i = #toysAuraSettings.Models, 1, -1 do
                        local v22 = toysAuraSettings.Models[i]

                        if v22 and not v22:IsDescendantOf(v17) then
                            tbl13.RemoveModel(v22, true)
                        end
                    end
                end
            end,
        })

        v20:AddButton({
            Text = "Grab All Toys",
            Func = function()
                task.spawn(function()
                    local v22 = pairs
                    local tbl16

                    if toysAuraSettings.OwnInventoryOnly then
                        tbl16 = { v17 }
                    else
                        tbl16 = tbl7.Inventories
                    end

                    for _, v23 in v22(tbl16) do
                        for _, child in pairs(v23:GetChildren()) do
                            if child:IsA("Model") and child.Name ~= "ShurikenRSC" then
                                tbl13.AddModel(child, true, 0.25)
                            end
                        end

                        task.wait()
                    end
                end)
            end,
        })

        v20:AddButton({
            Text = "Release Toys",
            Func = function()
                tbl13.ClearModels(true)
            end,
        })

        fn21("ToysAuraFaceCenter", "Face Center", "FaceCenter")
        v20:AddDivider("Shape Movement")
        fn21("AutoMoveTA", "Auto Move", "AutoMove")
        fn22("AutoMoveSp", "Move Speed", "MoveSpeed", 0.1, 25, 1)
        fn21("AutoRotateTA", "Auto Rotate", "AutoRotate")
        fn22("AutoRotateSp", "Rotate Speed", "RotationSpeed", 0.1, 20, 1)
        fn21("ToysAuraBob", "Bob", "Bob")
        fn22("ToysAuraBobHeight", "Bob Height", "BobHeight", 0, 50, 1)
        fn22("ToysAuraBobSpeed", "Bob Speed", "BobSpeed", 0.1, 12, 1)
        v20:AddDivider("Shape Size")
        fn22("ToysAuraRadius", "Radius", "Radius", 5, 200, 0)
        fn22("ToysAuraHeight", "Height", "Height", 0, 200, 0)
        fn22("ToysAuraSpread", "Spread", "Spacing", 0.25, 3, 2)
        fn22("ToysAuraRows", "Rows", "Rows", 1, 20, 0)
        fn22("ToysAuraRotations", "Turns", "Rotations", 0, 12, 1)
        v20:AddDivider("Position")

        v20:AddDropdown("PositionTypeDropdown", {
            Values = { "You", "Players", "Custom Pos" },
            Default = table.find({ "You", "Players", "Custom Pos" }, toysAuraSettings.PosType) or 1,
            Multi = false,
            Searchable = true,
            Text = "Position Type",
            Callback = function(posType)
                toysAuraSettings.PosType = posType
            end,
        })

        local v22 = v20:AddDependencyBox()
        v22:SetupDependencies({ { options.PositionTypeDropdown, "Players" } })

        tbl12.CreatePlayerDropdown(v22, "TAPDD", tbl7.SelectedToysAuraPlayers, false, false, function(selectedTAPlayer)
            tbl9.SelectedTAPlayer = selectedTAPlayer
        end)

        v20:AddButton({
            Text = "Set Custom Position",
            Func = function()
                local v23
                v23, v23 = tbl12.Char()

                if v23 then
                    toysAuraSettings.CustomPos = CFrame.new(v23.Position)
                end
            end,
        })

        v20:AddDivider("Offset")
        fn22("ToysAuraXO", "X Offset", "Offset", -100, 100, 0, "X")
        fn22("ToysAuraYO", "Y Offset", "Offset", -100, 100, 0, "Y")
        fn22("ToysAuraZO", "Z Offset", "Offset", -100, 100, 0, "Z")
        v20:AddDivider("Rotation")
        fn22("ToysAuraXR", "X Rotation", "Rotation", -180, 180, 0, "X")
        fn22("ToysAuraYR", "Y Rotation", "Rotation", -180, 180, 0, "Y")
        fn22("ToysAuraZR", "Z Rotation", "Rotation", -180, 180, 0, "Z")
    end

    do
        local Explosions = tbl15.Toys:AddRightGroupbox("Explosions", "bomb")
        tbl12.CreatePlayerDropdown(Explosions, "Explosions", tbl7.SelectedPlayersExp)
        Explosions:AddDivider()

        Explosions:AddDropdown("ExplosionType", {
            Values = { "BombMissile", "BombDarkMatter", "BombBalloon", "BallSnowball", "FireworkMissile" },
            Default = nil,
            ExcludeLocalPlayer = true,
            Multi = false,
            AllowNull = true,
            Searchable = true,
            Text = "Explosion Type",
            Callback = function(explosionMethod)
                tbl9.ExplosionMethod = explosionMethod
            end,
        })

        Explosions:AddSlider("missilesToFire", {
            Text = "How much to fire at once?",
            Default = 1,
            Min = 1,
            Max = 17,
            Rounding = 0,
            Callback = function(missilesToFire)
                tbl9.MissilesToFire = missilesToFire
            end,
        })

        Explosions:AddLabel("Only go above 8 if you have \"Raised Toys Limit\" gamepass!", true)
        Explosions:AddDivider()

        Explosions:AddToggle("AutoExpTarget", {
            Text = "Auto Explode Target",
            Default = false,
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AutoExplodeTarget", arg)
                tbl12.WakeRuntimeGate("AutoExplodeLoop")
            end,
        })

        Explosions:AddToggle("AutoExpServer", {
            Text = "Loop Apply to Server",
            Default = false,
            Tooltip = "Keeps exploding all players in the server",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AutoExplodeServer", arg)
                tbl12.WakeRuntimeGate("AutoExplodeLoop")
            end,
        })
    end

    do
        local anchorSettings = tbl7.AnchorSettings
        local v20 = tbl15.Toys:AddLeftGroupbox("Anchor System", "anchor")

        v20:AddLabel("Fill Color"):AddColorPicker("AnchorFill", {
            Default = anchorSettings.FillColor,
            Title = "Fill Color",
            Callback = function(fillColor)
                anchorSettings.FillColor = fillColor
                tbl12.UpdateAnchorColors()
            end,
        })

        v20:AddLabel("Outline Color"):AddColorPicker("AnchorOutline", {
            Default = anchorSettings.OutlineColor,
            Title = "Outline Color",
            Callback = function(outlineColor)
                anchorSettings.OutlineColor = outlineColor
                tbl12.UpdateAnchorColors()
            end,
        })

        v20:AddButton({
            Text = "Release All",
            Func = function()
                tbl12.ClearAnchors()
            end,
        })
    end

    do
        local v20 = tbl15.Toys:AddLeftGroupbox("Object Groups", "group")
        local flag12 = false

        local function fn21(arg, arg2)
            local v21 = tbl7.ObjectGroups[tbl9.ObjectGroup]
            if flag12 or flag11 or not v21 then
                return
            end
            v21[arg] = arg2
            tbl12.UpdateObjectGroup(v21)
        end

        local function fn22()
            local v21 = tbl7.ObjectGroups[tbl9.ObjectGroup]
            flag12 = true

            for k, v22 in pairs({ GroupNoclip = "Noclip", GroupHighlight = "Highlight" }) do
                if toggles[k] then
                    toggles[k]:SetDisabled(not v21)
                    local v23 = toggles[k]
                    local setValue = v23.SetValue
                    local flag13

                    if v21 then
                        flag13 = v21[v22]
                    else
                        flag13 = false
                    end

                    setValue(v23, flag13)
                end
            end

            if options.GroupFill then
                local groupFill = options.GroupFill
                local setValue = groupFill.SetValue
                local fillColor

                if v21 then
                    fillColor = v21.FillColor
                else
                    fillColor = tbl7.AnchorSettings.FillColor
                end

                setValue(groupFill, fillColor)
            end

            if options.GroupOutline then
                local groupOutline = options.GroupOutline
                local setValue = groupOutline.SetValue
                local outlineColor

                if v21 then
                    outlineColor = v21.OutlineColor
                else
                    outlineColor = tbl7.AnchorSettings.OutlineColor
                end

                setValue(groupOutline, outlineColor)
            end

            flag12 = false
        end

        v20:AddDropdown("ObjectGroup", {
            Text = "Group",
            Values = {},
            Multi = false,
            AllowNull = true,
            Callback = function(objectGroup)
                tbl9.ObjectGroup = objectGroup
                local v21 = tbl7.ObjectGroups[objectGroup]
                local objects = 0

                if v21 then
                    for k in pairs(v21.Members) do
                        objects += 1
                    end
                end

                if tbl9.ObjectGroupLabel then
                    tbl9.ObjectGroupLabel:SetText("Objects: " .. objects)
                end

                fn22()
            end,
        })

        tbl9.ObjectGroupLabel = v20:AddLabel("Objects: 0", true)
        v20:AddButton({ Text = "Create Group", Func = tbl12.CreateObjectGroup })

        v20:AddToggle("GroupNoclip", {
            Text = "Noclip Toys",
            Default = false,
            Callback = function(arg)
                fn21("Noclip", arg)
            end,
        })

        v20:AddToggle("GroupHighlight", {
            Text = "Highlight Group",
            Default = false,
            Callback = function(arg)
                fn21("Highlight", arg)
            end,
        }):AddColorPicker("GroupFill", {
            Title = "Fill Color",
            Default = tbl7.AnchorSettings.FillColor,
            Callback = function(arg)
                fn21("FillColor", arg)
            end,
        }):AddColorPicker("GroupOutline", {
            Title = "Outline Color",
            Default = tbl7.AnchorSettings.OutlineColor,
            Callback = function(arg)
                fn21("OutlineColor", arg)
            end,
        })

        fn22()
        v20:AddDivider()
        v20:AddButton({ Text = "Add Object", Func = tbl12.AddObjectToGroup })

        v20:AddButton({
            Text = "Remove Object",
            Func = function()
                local v21 = tbl12.GetObjectTarget()

                if v21 then
                    tbl12.RemoveObjectFromGroup(v21)
                end
            end,
        })

        v20:AddDivider()

        v20:AddButton({
            Text = "Anchor / Release Group",
            Func = function()
                local v21 = tbl7.ObjectGroups[tbl9.ObjectGroup]

                if v21 and v21.Leader then
                    tbl12.SetAnchored(v21.Leader.Target, not v21.Anchored)
                end
            end,
        })

        v20:AddButton({
            Text = "Delete Group",
            Func = function()
                tbl12.DeleteObjectGroup(tbl9.ObjectGroup)
            end,
        })
    end

    do
        local Experimental = tbl15.Toys:AddRightGroupbox("Experimental", "flask-conical")
        Experimental:AddDivider("Anchored Parts")
        local n36 = 1
        local enabled = false
        local n37 = 0
        local obj = setmetatable({}, { __mode = "k" })
        local brokenPartHighlight = tbl7.BrokenPartHighlight

        Experimental:AddToggle("BreakPartAffectsYou", {
            Text = "Affects you",
            Default = false,
            Callback = function(enabled2)
                enabled = enabled2

                for k in obj, nil, nil do
                    if k.Parent then
                        k.Enabled = enabled2
                    else
                        obj[k] = nil
                    end
                end
            end,
        })

        local HighlightBrokenParts = Experimental:AddToggle("HighlightBrokenParts", {
            Text = "Highlight Broken Parts",
            Default = false,
            Callback = tbl12.SetBrokenPartHighlights,
        })

        HighlightBrokenParts:AddColorPicker("BrokenPartFill", {
            Default = brokenPartHighlight.FillColor,
            Transparency = brokenPartHighlight.FillTransparency,
            Title = "Fill Color",
            Callback = function(fillColor)
                local brokenPartFill = options.BrokenPartFill
                brokenPartHighlight.FillColor = fillColor
                brokenPartHighlight.FillTransparency = brokenPartFill and brokenPartFill.Transparency or brokenPartHighlight.FillTransparency
                tbl12.SetBrokenPartHighlights(tbl8.HighlightBrokenParts)
            end,
        })

        HighlightBrokenParts:AddColorPicker("BrokenPartOutline", {
            Default = brokenPartHighlight.OutlineColor,
            Transparency = brokenPartHighlight.OutlineTransparency,
            Title = "Outline Color",
            Callback = function(outlineColor)
                local brokenPartOutline = options.BrokenPartOutline
                brokenPartHighlight.OutlineColor = outlineColor
                brokenPartHighlight.OutlineTransparency = brokenPartOutline and brokenPartOutline.Transparency or brokenPartHighlight.OutlineTransparency
                tbl12.SetBrokenPartHighlights(tbl8.HighlightBrokenParts)
            end,
        })

        local function fn21(arg)
            local v20 = arg or tbl12.GetTarget()
            if not v20 or not v20:IsA("BasePart") then
                return
            end
            local cframe

            if n36 == 1 then
                cframe = CFrame.new(1e15, 1e15, 1e15)
            else
                cframe = CFrame.new(0, -2.3e9, 0)
            end

            local NinjaShuriken = tbl12.SpawnToy("NinjaShuriken")
            local stickyPart = NinjaShuriken and NinjaShuriken:WaitForChild("StickyPart", 0.5)
            local stickyWeld = stickyPart and stickyPart:WaitForChild("StickyWeld", 0.5)
            if not stickyWeld then
                return tbl12.DestroyToy(NinjaShuriken)
            end

            if not tbl12.SNO(stickyPart) then
                return tbl12.DestroyToy(NinjaShuriken)
            end
            tbl12.TrackBrokenPart(v20, stickyWeld)
            n37 += 1
            local str5 = "BreakPartAffectsYou" .. n37

            tbl12.SetRuntimeConnection(str5, stickyWeld:GetPropertyChangedSignal("Enabled"), true, function()
                if stickyWeld.Enabled ~= enabled then
                    stickyWeld.Enabled = enabled
                end
            end)

            tbl12.SetRuntimeConnection(str5 .. "Cleanup", stickyWeld.Destroying, true, function()
                obj[stickyWeld] = nil
                tbl12.UntrackBrokenPart(v20, stickyWeld)
                tbl12.SetRuntimeConnection(str5, nil, false)
                tbl12.SetRuntimeConnection(str5 .. "Cleanup", nil, false)
            end)

            local v21 = enabled
            obj[stickyWeld] = true
            stickyWeld.Enabled = v21
            tbl11.StickyPartEvent:FireServer(stickyPart, v20, cframe)
        end

        local v20 = nil

        Experimental:AddButton({
            Text = "Create Button",
            Func = function()
                v20 = lib:AddDraggableButton("Break Part", function()
                    fn21()
                end)
            end,
        }):AddButton({
            Text = "Remove Button",
            Func = function()
                if v20 and v20.Button then
                    v20:Destroy()
                end
            end,
        })

        Experimental:AddButton({
            Text = "Break Spawn",
            Func = function()
                local v21 = nil

                for _, v22 in map.BaseGround:GetChildren() do
                    if v22:IsA("BasePart") then
                        if (v22.Position - Vector3.new(107.5, -101.35, 43.375)).Magnitude <= 0.1 then
                            v21 = v22
                            break
                        else
                            v21 = nil
                        end
                    else
                        v21 = nil
                    end
                end

                if v21 then
                    fn21(v21)
                end
            end,
        })

        Experimental:AddDropdown("BreakMethod", {
            Values = { "Non-collidable part", "Kickable part" },
            Default = 1,
            Multi = false,
            Searchable = true,
            Text = "Break Method",
            Callback = function(arg)
                local n38

                if arg == "Non-collidable part" then
                    n38 = 1
                else
                    n38 = 2
                end

                n36 = n38
            end,
        })

        Experimental:AddLabel("Fix part: delete the shuriken that was spawned from your inventory!", true)
        Experimental:AddDivider("Flying Parts")

        Experimental:AddDropdown("WhichToBreak", {
            Values = {
                "InnerUFO",
                "OuterUFO",
                "CaveCart",
                "Train",
                "Flying Rock 1",
                "Flying Rock 2",
                "Flying Rock 3",
                "Flying Rock 4",
            },
            Default = nil,
            Multi = false,
            AllowNull = true,
            Searchable = true,
            Text = "Which to Break",
        })

        Experimental:AddButton({
            Text = "Break",
            Func = function()
                local value = options.WhichToBreak.Value
                local v21 = tbl7.BreakParts[value]

                if v21 then
                    local v22 = v21()

                    if v22 then
                        for _, child in pairs(v22:GetChildren()) do
                            if child:IsA("BasePart") then
                                tbl12.BlackHole(child.AssemblyRootPart)
                                break
                            end
                        end

                        if v22.Parent:FindFirstChild("FollowThisPart") then
                            v22.Parent:FindFirstChild("FollowThisPart").AlignPosition.Enabled = false
                            v22.Parent:FindFirstChild("FollowThisPart").AlignOrientation.Enabled = false
                        end
                    else
                    end
                else
                end
            end,
        })

        Experimental:AddDivider("Misc")
        Experimental:AddButton({ Text = "Destroy Train", Func = tbl12.DestroyTrain })

        Experimental:AddButton({
            Text = "Make Tsunami",
            Func = function()
                local cframe = CFrame.new
                tbl12.BlackHole(workspace.Map.AlwaysHereTweenedObjects.Ocean.Object.ObjectModel:GetChildren()[22], cframe(4294967296, 2147483648, 2147483648))
            end,
        })
    end

    do
        local Misc = tbl15.Toys:AddLeftGroupbox("Misc", "funnel")

        Misc:AddDropdown("CoconutFormsDropdown", {
            Values = tbl7.CoconutForms.Names,
            Multi = true,
            AllowNull = true,
            Text = "Forms",
            Callback = function(selected)
                local coconutForms = tbl7.CoconutForms

                for i = #coconutForms.Order, 1, -1 do
                    if not selected[coconutForms.Order[i]] then
                        table.remove(coconutForms.Order, i)
                    end
                end

                for _, v20 in coconutForms.Names, nil, nil do
                    if selected[v20] and not table.find(coconutForms.Order, v20) then
                        coconutForms.Order[#coconutForms.Order + 1] = v20
                    end
                end

                coconutForms.Selected = selected
                tbl12.RefreshCoconutForms()
            end,
        })

        Misc:AddToggle("CoconutFormsToggle", { Text = "Coconut Forms", Callback = tbl12.SetCoconutForms })

        Misc:AddSlider("CoconutFormsTransparency", {
            Text = "Transparency",
            Default = tbl7.CoconutForms.Transparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = tbl12.SetCoconutTransparency,
        })

        local v20 = Misc:AddDependencyBox()
        v20:SetupDependencies({ { options.CoconutFormsDropdown, "Penis" } })

        v20:AddSlider("CoconutShaftLength", {
            Text = "Penis Shaft Length",
            Default = tbl7.CoconutForms.ShaftLength,
            Min = 2,
            Max = 11,
            Rounding = 0,
            Compact = true,
            Callback = tbl12.SetCoconutShaftLength,
        })

        v20:AddSlider("CoconutShaftSpacing", {
            Text = "Penis Shaft Spacing",
            Default = tbl7.CoconutForms.ShaftSpacing,
            Min = 0.9,
            Max = 3,
            Rounding = 2,
            Compact = true,
            Callback = function(shaftSpacing)
                tbl7.CoconutForms.ShaftSpacing = shaftSpacing
                tbl12.RefreshCoconutForms()
            end,
        })

        local v21 = Misc:AddDependencyBox()
        v21:SetupDependencies({ { options.CoconutFormsDropdown, "Wings" } })

        v21:AddSlider("CoconutWingsSpacing", {
            Text = "Wings Spacing",
            Default = tbl7.CoconutForms.WingSpacing,
            Min = 0.9,
            Max = 3,
            Rounding = 2,
            Compact = true,
            Callback = function(wingSpacing)
                tbl7.CoconutForms.WingSpacing = wingSpacing
            end,
        })

        local v22 = Misc:AddDependencyBox()
        v22:SetupDependencies({ { options.CoconutFormsDropdown, "Cape" } })

        v22:AddDropdown("CoconutCapeMode", {
            Text = "Cape Layout",
            Values = { "2x3", "4x3" },
            Default = tbl7.CoconutForms.CapeMode,
            Multi = false,
            Callback = function(capeMode)
                tbl7.CoconutForms.CapeMode = capeMode
                tbl12.RefreshCoconutForms()
            end,
        })

        local v23 = Misc:AddDependencyBox()
        v23:SetupDependencies({ { options.CoconutFormsDropdown, "67" } })

        v23:AddSlider("Coconut67Spacing", {
            Text = "67 Spacing",
            Default = tbl7.CoconutForms.Spacing67,
            Min = 0,
            Max = 3,
            Rounding = 2,
            Compact = true,
            Callback = function(spacing67)
                tbl7.CoconutForms.Spacing67 = spacing67
                tbl12.RefreshCoconutForms()
            end,
        })

        v23:AddDropdown("Coconut67Display", {
            Values = { "Show to Front", "Show to Back" },
            Default = tbl7.CoconutForms.Display67,
            Multi = false,
            Text = "67 Direction",
            Callback = function(display67)
                tbl7.CoconutForms.Display67 = display67
                tbl12.RefreshCoconutForms()
            end,
        })

        Misc:AddLabel("CoconutFormsLimit", { Text = "0/13 coconuts used", DoesWrap = true })
        Misc:AddDivider()

        Misc:AddToggle("DestroyAllHoldables", {
            Text = "Break All Holdables",
            Callback = function(breakAllHoldables)
                tbl8.BreakAllHoldables = breakAllHoldables

                while tbl8.BreakAllHoldables do
                    if tbl12.Char() then
                        for _, v24 in tbl7.Inventories, nil, nil do
                            for _, v25 in v24:GetChildren() do
                                if v25:IsA("Model") and v25:FindFirstChild("HoldPart") then
                                    tbl12.BreakHoldable(v25)
                                end
                            end

                            task.wait()
                        end
                    end

                    task.wait()
                end
            end,
        })

        Misc:AddButton({
            Text = "Destroy All Toys",
            Func = function()
                if tbl7.States.DestroyingToys then
                    return
                end
                tbl7.States.DestroyingToys = true

                local menuToys = ReplicatedStorage:FindFirstChild("MenuToys")
                local destroyRemote = menuToys and menuToys:FindFirstChild("DestroyToy")

                if not (destroyRemote and destroyRemote:IsA("RemoteEvent")) then
                    destroyRemote = nil
                end

                local ownFolder = workspace:FindFirstChild(localPlayer.Name .. "SpawnedInToys")
                local toys = {}
                local legacy = {}
                local protectedNames = {}

                if tbl8.AntiKick == true then
                    for _, name in ipairs({
                        "NinjaShuriken",
                        "ShurikenRSC",
                        "FoodHamburger",
                        "InstrumentDrumBongos",
                        "InstrumentBrassTrumpet",
                        "InstrumentBrassBugle",
                        "InstrumentVoiceMicrophone",
                        "InstrumentWoodwindOcarina",
                        "InstrumentGuitarUkulele",
                        "InstrumentGuitarLyre",
                        "InstrumentGuitarBanjo",
                        "InstrumentGuitarAcoustic",
                        "CupMugBrown",
                        "CupMugWhite",
                        "FoodBanana",
                        "FoodBread",
                        "FoodBroccoli",
                        "FoodCakePink",
                        "FoodCoconut",
                        "FoodDippyEgg",
                        "FoodDonut",
                        "FoodFrenchFries",
                        "FoodHotdog",
                        "FoodMayonnaise",
                        "FoodMeatStick",
                        "FoodMushroomPoison",
                        "FoodPizzaCheese",
                        "FoodPizzaPepperoni",
                        "FoodSodaCan",
                        "PoopPile",
                        "PoopPileSparkle",
                    }) do
                        protectedNames[name] = true
                    end
                end

                if tbl8.AntiGrab == true then
                    for _, name in ipairs({ "CreatureBlobman", "TractorGreen", "Train", "SantaSleigh" }) do
                        protectedNames[name] = true
                    end
                end

                local hasProtection = next(protectedNames) ~= nil
                local protectedPrefixes = tbl8.AntiGrab == true and { "Tractor", "Train", "Sleigh", "SantaSleigh" } or {}

                local function isProtectedName(name)
                    if protectedNames[name] then
                        return true
                    end

                    for _, prefix in ipairs(protectedPrefixes) do
                        if string.sub(name, 1, #prefix) == prefix then
                            return true
                        end
                    end

                    return false
                end

                local function isProtected(object)
                    if not hasProtection then
                        return false
                    end

                    local current = object

                    while current and current ~= ownFolder and current ~= workspace do
                        if isProtectedName(current.Name) then
                            return true
                        end

                        current = current.Parent
                    end

                    return false
                end

                if ownFolder then
                    for _, object in ipairs(ownFolder:GetDescendants()) do
                        if object:IsA("Model") and not isProtected(object) then
                            toys[#toys + 1] = object
                        end
                    end
                end

                local _, ownPlotFolder = tbl12.GetInventory(localPlayer)
                if ownPlotFolder then
                    for _, child in pairs(ownPlotFolder:GetChildren()) do
                        if child:IsA("Model") and not isProtected(child) then
                            legacy[#legacy + 1] = child
                        end
                    end
                end

                local total = #toys + #legacy

                local v24 = lib:Notify({
                    Title = "Eternium",
                    Description = "Destroyed 0/" .. total .. " toys",
                    Persist = true,
                    SoundId = n34,
                    BigIcon = "rbxassetid://79685990879972",
                    Volume = n35,
                    IconColor = Color3.new(1, 1, 1),
                })

                local done = 0

                for _, toy in ipairs(toys) do
                    if toy.Parent then
                        pcall(function()
                            if destroyRemote then
                                destroyRemote:FireServer(toy)
                            else
                                toy:Destroy()
                            end
                        end)
                    end

                    done += 1
                    v24:ChangeDescription("Destroyed " .. done .. "/" .. total .. " toys")
                end

                for _, toy in ipairs(legacy) do
                    tbl12.DestroyObject(toy)
                    done += 1
                    v24:ChangeDescription("Destroyed " .. done .. "/" .. total .. " toys")
                end

                while tbl9.DestroyThread and not flag11 do
                    RunService.Heartbeat:Wait()
                end

                tbl7.States.DestroyingToys = false

                task.delay(0.25, function()
                    v24:Destroy()
                end)
            end,
        })
    end

    do
        local espConfig = tbl7.ESPConfig

        local function fn21(arg, arg2, arg3)
            espConfig[arg][arg2] = arg3
            tbl12.UpdateESP(arg)
        end

        local esp = tbl15.Visual:AddLeftTabbox("ESP")
        local Toggles = esp:AddTab("Toggles", "toggle-right")

        Toggles:AddToggle("PlrESPT", {
            Text = "Player ESP",
            Default = false,
            Callback = function(playerESP)
                tbl8.PlayerESP = playerESP
                tbl12.UpdateESP("Player")

                if playerESP then
                    tbl12.RefreshESP("Player")
                end
            end,
        })

        toggles.PlrESPT:AddColorPicker("HighlightFill", {
            Default = espConfig.Player.FillColor,
            Title = "Fill Color",
            Callback = function(arg)
                fn21("Player", "FillColor", arg)
            end,
        })

        toggles.PlrESPT:AddColorPicker("HighlightOutline", {
            Default = espConfig.Player.OutlineColor,
            Title = "Outline Color",
            Callback = function(arg)
                fn21("Player", "OutlineColor", arg)
            end,
        })

        toggles.PlrESPT:AddColorPicker("NameEspFill", {
            Default = espConfig.Player.NameColor,
            Title = "Name Color",
            Callback = function(arg)
                fn21("Player", "NameColor", arg)
            end,
        })

        toggles.PlrESPT:AddColorPicker("NameOutline", {
            Default = espConfig.Player.NameOutlineColor,
            Title = "Name Outline",
            Callback = function(arg)
                fn21("Player", "NameOutlineColor", arg)
            end,
        })

        Toggles:AddToggle("PCLDESPT", {
            Text = "Server ESP [PCLD]",
            Default = false,
            Callback = function(arg)
                tbl12.SetRuntimeToggle("PCLDESP", arg)
                tbl12.WakeRuntimeGate("PCLDTracking")
                tbl12.SetSmoothPCLDConnection()
                tbl12.UpdateESP("Server")

                if arg then
                    tbl12.RefreshESP("Server")
                    task.defer(tbl12.SnapPCLDESP)
                end
            end,
        })

        toggles.PCLDESPT:AddColorPicker("PCLDFill", {
            Default = espConfig.Server.FillColor,
            Title = "Fill Color",
            Callback = function(arg)
                fn21("Server", "FillColor", arg)
            end,
        })

        toggles.PCLDESPT:AddColorPicker("PCLDOutline", {
            Default = espConfig.Server.OutlineColor,
            Title = "Outline Color",
            Callback = function(arg)
                fn21("Server", "OutlineColor", arg)
            end,
        })

        toggles.PCLDESPT:AddColorPicker("PCLDNameEspFill", {
            Default = espConfig.Server.NameColor,
            Title = "Name Color",
            Callback = function(arg)
                fn21("Server", "NameColor", arg)
            end,
        })

        toggles.PCLDESPT:AddColorPicker("PCLDNameOutline", {
            Default = espConfig.Server.NameOutlineColor,
            Title = "Name Outline",
            Callback = function(arg)
                fn21("Server", "NameOutlineColor", arg)
            end,
        })

        Toggles:AddToggle("StickyESPT", {
            Text = "Sticky ESP",
            Default = false,
            Callback = function(stickyESP)
                tbl8.StickyESP = stickyESP
                tbl12.UpdateESP("Sticky")

                if stickyESP then
                    tbl12.RefreshESP("Sticky")
                end
            end,
        })

        toggles.StickyESPT:AddColorPicker("StickyFill", {
            Default = espConfig.Sticky.FillColor,
            Title = "Fill Color",
            Callback = function(arg)
                fn21("Sticky", "FillColor", arg)
            end,
        })

        toggles.StickyESPT:AddColorPicker("StickyOutline", {
            Default = espConfig.Sticky.OutlineColor,
            Title = "Outline Color",
            Callback = function(arg)
                fn21("Sticky", "OutlineColor", arg)
            end,
        })

        Toggles:AddToggle("BlackholeESPT", {
            Text = "Blackhole ESP",
            Default = false,
            Callback = function(blackholeESP)
                tbl8.BlackholeESP = blackholeESP
                tbl12.UpdateESP("Blackhole")
            end,
        })

        toggles.BlackholeESPT:AddColorPicker("BlackholeFill", {
            Default = espConfig.Blackhole.FillColor,
            Title = "Fill Color",
            Callback = function(arg)
                fn21("Blackhole", "FillColor", arg)
            end,
        })

        toggles.BlackholeESPT:AddColorPicker("BlackholeOutline", {
            Default = espConfig.Blackhole.OutlineColor,
            Title = "Outline Color",
            Callback = function(arg)
                fn21("Blackhole", "OutlineColor", arg)
            end,
        })

        toggles.BlackholeESPT:AddColorPicker("BlackholeNameFill", {
            Default = espConfig.Blackhole.NameColor,
            Title = "Name Color",
            Callback = function(arg)
                fn21("Blackhole", "NameColor", arg)
            end,
        })

        toggles.BlackholeESPT:AddColorPicker("BlackholeNameOutline", {
            Default = espConfig.Blackhole.NameOutlineColor,
            Title = "Name Outline",
            Callback = function(arg)
                fn21("Blackhole", "NameOutlineColor", arg)
            end,
        })

        local Config = esp:AddTab("Config", "settings")

        Config:AddDropdown("EspConfDD", {
            Values = { "Player ESP", "Server ESP", "Sticky ESP", "Blackhole ESP" },
            Default = 1,
            Multi = false,
            Text = "Select which to configure",
        })

        Config:AddDivider()
        local v20 = Config:AddDependencyBox()
        v20:SetupDependencies({ { options.EspConfDD, "Player ESP" } })
        v20:AddDivider("Highlight")

        v20:AddToggle("PlayerHighlightEnabled", {
            Text = "Enabled",
            Default = espConfig.Player.HighlightEnabled,
            Callback = function(arg)
                fn21("Player", "HighlightEnabled", arg)
            end,
        })

        v20:AddSlider("PlayerFillTrans", {
            Text = "Fill Transparency",
            Default = espConfig.Player.FillTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Player", "FillTransparency", arg)
            end,
        })

        v20:AddSlider("PlayerOutlTrans", {
            Text = "Outline Transparency",
            Default = espConfig.Player.OutlineTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Player", "OutlineTransparency", arg)
            end,
        })

        tbl12.AddRainbowToggle(v20, "PlayerFillRainbow", "Rainbow Fill", "HighlightFill")
        tbl12.AddRainbowToggle(v20, "PlayerOutlineRainbow", "Rainbow Outline", "HighlightOutline")
        local v21 = Config:AddDependencyBox()
        v21:SetupDependencies({ { options.EspConfDD, "Player ESP" } })
        v21:AddDivider("Name")

        v21:AddToggle("NameESPEnabled", {
            Text = "Enabled",
            Default = true,
            Callback = function(arg)
                fn21("Player", "NameEnabled", arg)
            end,
        })

        v21:AddDropdown("FFNameESP", {
            Values = tbl7.ESPFonts,
            Default = 2,
            Multi = false,
            Text = "Font Face",
            Callback = function(arg)
                local value = toggles.BoldToggleFF and toggles.BoldToggleFF.Value
                local v22 = fn21
                local str5

                if value then
                    str5 = "|Bold"
                else
                    str5 = ""
                end

                v22("Player", "NameFont", arg .. str5)
            end,
        })

        v21:AddToggle("BoldToggleFF", {
            Text = "Bold?",
            Default = true,
            Callback = function(arg)
                local value

                if options.FFNameESP then
                    value = options.FFNameESP.Value
                else
                    value = "Arial"
                end

                local v22 = fn21
                local str5

                if arg then
                    str5 = "|Bold"
                else
                    str5 = ""
                end

                v22("Player", "NameFont", value .. str5)
            end,
        })

        v21:AddToggle("NameShowIconToggle", {
            Text = "Show Icon",
            Default = espConfig.Player.NameShowIcon,
            Callback = function(arg)
                fn21("Player", "NameShowIcon", arg)
            end,
        })

        tbl12.AddRainbowToggle(v21, "NameFillRainbow", "Rainbow Name", "NameEspFill")
