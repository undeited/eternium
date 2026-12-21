        tbl12.AddRainbowToggle(v21, "NameOutlineRainbow", "Rainbow Outline", "NameOutline")

        v21:AddSlider("NameOutlTrans", {
            Text = "Outline Transparency",
            Default = espConfig.Player.NameOutlineTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Player", "NameOutlineTransparency", arg)
            end,
        })

        v21:AddSlider("NameESize", {
            Text = "Size",
            Default = espConfig.Player.NameSize,
            Min = 3,
            Max = 30,
            Rounding = 0,
            Compact = true,
            Callback = function(arg)
                fn21("Player", "NameSize", arg)
            end,
        })

        v21:AddSlider("NameYOffsetSlider", {
            Text = "Vertical Offset",
            Default = espConfig.Player.NameYOffset,
            Min = 0,
            Max = 5,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Player", "NameYOffset", arg)
            end,
        })

        local v22 = Config:AddDependencyBox()
        v22:SetupDependencies({ { options.EspConfDD, "Server ESP" } })

        v22:AddToggle("SmoothPCLD", {
            Text = "Smooth Movement",
            Default = true,
            Callback = function(smoothPCLD)
                tbl8.SmoothPCLD = smoothPCLD
                tbl12.SetSmoothPCLDConnection()

                if not smoothPCLD then
                    tbl12.SnapPCLDESP()
                end
            end,
        })

        v22:AddDivider("Highlight")

        v22:AddSlider("PCLDFillTrans", {
            Text = "Fill Transparency",
            Default = espConfig.Server.FillTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Server", "FillTransparency", arg)
            end,
        })

        v22:AddSlider("PCLDOutlTrans", {
            Text = "Outline Transparency",
            Default = espConfig.Server.OutlineTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Server", "OutlineTransparency", arg)
            end,
        })

        v22:AddSlider("PCLDOutlThick", {
            Text = "Outline Thickness",
            Default = espConfig.Server.OutlineThickness,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Server", "OutlineThickness", arg)
            end,
        })

        tbl12.AddRainbowToggle(v22, "PCLDFillRainbow", "Rainbow Fill", "PCLDFill")
        tbl12.AddRainbowToggle(v22, "PCLDOutlineRainbow", "Rainbow Outline", "PCLDOutline")
        v22:AddDivider("Owner Name")

        v22:AddToggle("PCLDNameEnabled", {
            Text = "Enabled",
            Default = espConfig.Server.NameEnabled,
            Callback = function(arg)
                fn21("Server", "NameEnabled", arg)
            end,
        })

        v22:AddDropdown("FFPCLDNameESP", {
            Values = tbl7.ESPFonts,
            Default = 2,
            Multi = false,
            Text = "Font Face",
            Callback = function(arg)
                local value = toggles.BoldTogglePCLDFF and toggles.BoldTogglePCLDFF.Value
                local v23 = fn21
                local str5

                if value then
                    str5 = "|Bold"
                else
                    str5 = ""
                end

                v23("Server", "NameFont", arg .. str5)
            end,
        })

        v22:AddToggle("BoldTogglePCLDFF", {
            Text = "Bold?",
            Default = false,
            Callback = function(arg)
                local value

                if options.FFPCLDNameESP then
                    value = options.FFPCLDNameESP.Value
                else
                    value = "Arial"
                end

                local v23 = fn21
                local str5

                if arg then
                    str5 = "|Bold"
                else
                    str5 = ""
                end

                v23("Server", "NameFont", value .. str5)
            end,
        })

        tbl12.AddRainbowToggle(v22, "PCLDNameFillRainbow", "Rainbow Name", "PCLDNameEspFill")
        tbl12.AddRainbowToggle(v22, "PCLDNameOutlineRainbow", "Rainbow Outline", "PCLDNameOutline")

        v22:AddSlider("PCLDNameOutlTrans", {
            Text = "Name Outline Transparency",
            Default = espConfig.Server.NameOutlineTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Server", "NameOutlineTransparency", arg)
            end,
        })

        v22:AddSlider("PCLDOwnerDistance", {
            Text = "Show When Away",
            Default = espConfig.Server.NameDistance,
            Min = 5,
            Max = 100,
            Rounding = 0,
            Compact = true,
            Callback = function(arg)
                fn21("Server", "NameDistance", arg)
            end,
        })

        v22:AddSlider("PCLDNameSize", {
            Text = "Name Size",
            Default = espConfig.Server.NameSize,
            Min = 6,
            Max = 30,
            Rounding = 0,
            Compact = true,
            Callback = function(arg)
                fn21("Server", "NameSize", arg)
            end,
        })

        v22:AddSlider("PCLDNameYOffset", {
            Text = "Name Offset",
            Default = espConfig.Server.NameYOffset,
            Min = 0,
            Max = 8,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Server", "NameYOffset", arg)
            end,
        })

        local v23 = Config:AddDependencyBox()
        v23:SetupDependencies({ { options.EspConfDD, "Sticky ESP" } })

        v23:AddSlider("StickyFillTrans", {
            Text = "Fill Transparency",
            Default = espConfig.Sticky.FillTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Sticky", "FillTransparency", arg)
            end,
        })

        v23:AddSlider("StickyOutlTrans", {
            Text = "Outline Transparency",
            Default = espConfig.Sticky.OutlineTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Sticky", "OutlineTransparency", arg)
            end,
        })

        v23:AddSlider("StickyOutlThick", {
            Text = "Outline Thickness",
            Default = espConfig.Sticky.OutlineThickness,
            Min = 1,
            Max = 10,
            Rounding = 0,
            Compact = true,
            Callback = function(arg)
                fn21("Sticky", "OutlineThickness", arg)
            end,
        })

        tbl12.AddRainbowToggle(v23, "StickyFillRainbow", "Rainbow Fill", "StickyFill")
        tbl12.AddRainbowToggle(v23, "StickyOutlineRainbow", "Rainbow Outline", "StickyOutline")
        local v24 = Config:AddDependencyBox()
        v24:SetupDependencies({ { options.EspConfDD, "Blackhole ESP" } })
        v24:AddDivider("Highlight")

        v24:AddSlider("BlackholeFillTrans", {
            Text = "Fill Transparency",
            Default = espConfig.Blackhole.FillTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Blackhole", "FillTransparency", arg)
            end,
        })

        v24:AddSlider("BlackholeOutlTrans", {
            Text = "Outline Transparency",
            Default = espConfig.Blackhole.OutlineTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Blackhole", "OutlineTransparency", arg)
            end,
        })

        tbl12.AddRainbowToggle(v24, "BlackholeFillRainbow", "Rainbow Fill", "BlackholeFill")
        tbl12.AddRainbowToggle(v24, "BlackholeOutlineRainbow", "Rainbow Outline", "BlackholeOutline")
        v24:AddDivider("Text")

        v24:AddDropdown("FFBHESP", {
            Values = tbl7.ESPFonts,
            Default = 2,
            Multi = false,
            Text = "Font Face",
            Callback = function(arg)
                local value = toggles.BoldToggleFF2 and toggles.BoldToggleFF2.Value
                local v25 = fn21
                local str5

                if value then
                    str5 = "|Bold"
                else
                    str5 = ""
                end

                v25("Blackhole", "NameFont", arg .. str5)
            end,
        })

        v24:AddToggle("BoldToggleFF2", {
            Text = "Bold?",
            Default = false,
            Callback = function(arg)
                local value

                if options.FFBHESP then
                    value = options.FFBHESP.Value
                else
                    value = "Arial"
                end

                local v25 = fn21
                local str5

                if arg then
                    str5 = "|Bold"
                else
                    str5 = ""
                end

                v25("Blackhole", "NameFont", value .. str5)
            end,
        })
    end

    do
        local ViewPlayerBox = tbl15.Visual:AddRightGroupbox("View Player", "eye")
        local selectedViewPlayers = {}
        local viewToken = 0
        local savedCamera

        tbl12.CreatePlayerDropdown(ViewPlayerBox, "ViewPlayer", selectedViewPlayers, false, false, nil, "Player")

        local function restoreOwnCamera()
            pcall(function()
                local _, _, ownHumanoid = tbl12.Char()

                if ownHumanoid then
                    currentCamera.CameraSubject = ownHumanoid
                end
            end)
        end

        local function revertViewCamera()
            restoreOwnCamera()

            if savedCamera then
                local saved = savedCamera
                savedCamera = nil

                pcall(function()
                    localPlayer.CameraMode = saved.Mode
                    localPlayer.CameraMaxZoomDistance = saved.Max
                    localPlayer.CameraMinZoomDistance = saved.Min
                end)
            end
        end

        local function applyViewCamera(token)
            if not savedCamera then
                pcall(function()
                    savedCamera = {
                        Mode = localPlayer.CameraMode,
                        Max = localPlayer.CameraMaxZoomDistance,
                        Min = localPlayer.CameraMinZoomDistance,
                    }
                end)
            end

            pcall(function()
                localPlayer.CameraMode = Enum.CameraMode.Classic
                localPlayer.CameraMaxZoomDistance = math.huge
                localPlayer.CameraMinZoomDistance = 20
            end)

            task.delay(0.15, function()
                if viewToken == token and savedCamera then
                    pcall(function()
                        localPlayer.CameraMinZoomDistance = 0.5
                    end)
                end
            end)
        end

        ViewPlayerBox:AddToggle("ViewPlayerToggle", {
            Text = "View Player",
            Default = false,
            Callback = function(enabled)
                viewToken = viewToken + 1
                local token = viewToken

                if not enabled then
                    if savedCamera then
                        revertViewCamera()
                    end

                    return
                end

                task.spawn(function()
                    local active = false

                    while viewToken == token and not flag11 do
                        local target = options.ViewPlayerDropdown and options.ViewPlayerDropdown.Value
                        local humanoid

                        if typeof(target) == "Instance" and target.Parent == Players then
                            local _, _, targetHumanoid = tbl12.Char(target)
                            humanoid = targetHumanoid
                        end

                        if humanoid then
                            if not active then
                                active = true
                                applyViewCamera(token)
                            end

                            currentCamera.CameraSubject = humanoid
                        elseif active then
                            active = false
                            revertViewCamera()
                        end

                        task.wait()
                    end
                end)
            end,
        })
    end

    do
        local Camera = tbl15.Visual:AddRightGroupbox("Camera", "camera")

        Camera:AddToggle("DisableBlurT", {
            Text = "Disable Ragdoll Blur",
            Default = false,
            Callback = function(arg)
                local blur = currentCamera.Blur

                if blur then
                    blur.Enabled = not arg
                end
            end,
        })

        Camera:AddDivider()

        Camera:AddToggle("ThirdpersonT", {
            Text = "Third Person",
            Default = false,
            Callback = function(arg)
                if arg then
                    localPlayer.CameraMode = "Classic"
                    localPlayer.CameraMaxZoomDistance = "inf"
                    localPlayer.CameraMinZoomDistance = 20
                    localPlayer.CameraMinZoomDistance = 0.5
                else
                    localPlayer.CameraMode = "LockFirstPerson"
                end
            end,
        })

        Camera:AddToggle("CameraNoclip", { Text = "Camera Noclip", Default = false, Callback = tbl12.SetCameraNoclip })

        Camera:AddSlider("FOVsl", {
            Text = "FOV",
            Default = 70,
            Min = 30,
            Max = 120,
            Callback = function(arg)
                tbl12.SetFOV(arg, false)
            end,
        })

        Camera:AddDivider()

        local function fn21(localTransparencyModifier)
            if not localTransparencyModifier then
                return
            end
            local v20 = tbl12.Char()
            if not (v20 and v20:FindFirstChild("Head")) then
                return
            end

            if (currentCamera.CFrame.Position - currentCamera.Focus.Position).Magnitude > 1.5 then
                localTransparencyModifier = 0
            end

            for _, child in ipairs(v20:GetChildren()) do
                if child:IsA("BasePart") and child.Name ~= "Head" and child.Name ~= "HumanoidRootPart" and child.Name ~= "Torso" then
                    child.LocalTransparencyModifier = localTransparencyModifier
                end
            end
        end

        local function fn22()
            fn21(options.RFPTransparency.Value)
        end

        Camera:AddToggle("RealisticFirstPersonT", {
            Text = "Realistic First Person",
            Default = false,
            Callback = function(arg)
                tbl12.SetRuntimeConnection("RealisticFirstPerson", RunService.RenderStepped, arg, fn22)

                if arg then
                    fn22()
                else
                    fn21(1)
                end
            end,
        })

        Camera:AddSlider("RFPTransparency", {
            Text = "Limb Transparency",
            Default = 0.3,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Callback = function()
                if toggles.RealisticFirstPersonT.Value then
                    fn22()
                end
            end,
        })
    end

    do
        local Graphics = tbl15.Visual:AddRightGroupbox("Graphics", "file-image")
        local n36 = 0
        local n37 = 0.004
        local n38 = 128

        local function fn21(arg)
            if os.clock() - arg < n37 then
                return arg
            end
            RunService.Heartbeat:Wait()
            return os.clock()
        end

        local function fn22(arg)
            local now2 = os.clock()

            for i = #tbl7.WaterParts, 1, -1 do
                if arg ~= n36 then
                    return false
                end
                local v20 = tbl7.WaterParts[i]
                local v21 = v20[1]
                local transparency = v20[2]

                if v21 and v21.Parent then
                    local value = toggles.WaterWalk and toggles.WaterWalk.Value

                    if value and transparency ~= 1 then
                        transparency = 0.5
                    end

                    v21.Transparency = transparency

                    if not value and tbl7.WaterPartStates[v21] then
                        v21.CanCollide = tbl7.WaterPartStates[v21][1]
                        tbl7.WaterPartStates[v21] = nil
                    end
                end

                tbl7.WaterParts[i] = nil
                now2 = fn21(now2)
            end

            for i = #tbl7.WaterRegions, 1, -1 do
                if arg ~= n36 then
                    return false
                end
                terrain:FillRegion(tbl7.WaterRegions[i], 4, Enum.Material.Air)
                tbl7.WaterRegions[i] = nil
                now2 = fn21(now2)
            end

            table.clear(tbl7.WaterRegions)
            table.clear(tbl7.WaterParts)
            return true
        end

        local function fn23(arg, arg2, arg3, arg4)
            local v20 = Region3.new(arg, arg2):ExpandToGrid(4)
            local n39 = v20.CFrame.Position - v20.Size / 2
            local n40 = v20.CFrame.Position + v20.Size / 2
            local x = n39.X

            while x < n40.X do
                local n41 = math.min(x + n38, n40.X)
                local y = n39.Y
                local exitTo = nil

                while true do
                    if not (y < n40.Y) then
                        exitTo = 1
                        break
                    else
                        local n42 = math.min(y + n38, n40.Y)
                        local z = n39.Z
                        local exitTo2 = nil

                        while true do
                            if not (z < n40.Z) then
                                exitTo2 = 1
                                break
                            else
                                if arg3 == n36 then
                                    local n43 = math.min(z + n38, n40.Z)
                                    local v21 = Region3.new(Vector3.new(x, y, z), Vector3.new(n41, n42, n43))
                                    tbl7.WaterRegions[#tbl7.WaterRegions + 1] = v21
                                    terrain:FillRegion(v21, 4, Enum.Material.Water)
                                    arg4 = fn21(arg4)
                                    z = n43
                                    continue
                                end

                                break
                            end
                        end

                        if exitTo2 == 1 then
                            y = n42
                            continue
                        end
                        break
                    end
                end

                if exitTo == 1 then
                    x = n41
                    continue
                end
                return arg4, false
            end

            return arg4, true
        end

        local function fn24(arg)
            n36 += 1
            local v20 = n36

            task.spawn(function()
                if not fn22(v20) or not arg then
                    return
                end
                local objectModel = workspace.Map.AlwaysHereTweenedObjects.Ocean.Object.ObjectModel
                local vector = Vector3.new(0, tbl9.WaterYOffset, 0)
                local tbl16 = {}

                for _, v21 in ipairs(objectModel:QueryDescendants("BasePart")) do
                    local tbl17 = tbl7.WaterPartStates[v21]

                    if not tbl17 then
                        if v21.Transparency == 1 then
                            continue
                        end
                        tbl17 = { v21.CanCollide, v21.Transparency }
                        tbl7.WaterPartStates[v21] = tbl17
                    end

                    if tbl17[2] ~= 1 then
                        tbl16[#tbl16 + 1] = { v21, tbl17[2], v21.Position - v21.Size / 2 + vector, v21.Position + v21.Size / 2 + vector }
                    end
                end

                for _, v21 in ipairs(tbl16) do
                    local v22 = v21[1]

                    if v22.Parent then
                        tbl7.WaterParts[#tbl7.WaterParts + 1] = { v22, v21[2] }
                        v22.Transparency = 1
                    end
                end

                local now2 = os.clock()

                for _, v21 in ipairs(tbl16) do
                    if v20 ~= n36 then
                        return
                    end
                    local v22, v23 = fn23(v21[3], v21[4], v20, now2)
                    if not v23 then
                        return
                    end
                    now2 = v22
                end
            end)
        end

        local tbl16 = {}

        local function fn25(arg, humanoid)
            if tbl16.Humanoid ~= humanoid or not arg then
                if tbl16.Connection then
                    tbl16.Connection:Disconnect()
                end

                if tbl16.Humanoid and tbl16.Humanoid.Parent and tbl16.Enabled ~= nil then
                    tbl16.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, tbl16.Enabled)
                end

                table.clear(tbl16)
            end

            if not arg or not humanoid then
                return
            end

            if not tbl16.Humanoid then
                tbl16.Humanoid = humanoid
                tbl16.Enabled = humanoid:GetStateEnabled(Enum.HumanoidStateType.Swimming)

                tbl16.Connection = humanoid.StateChanged:Connect(function(old, new)
                    if new == Enum.HumanoidStateType.Swimming and tbl8.NonSwimmableWater and toggles.CustomWaterT.Value then
                        humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
                    end
                end)
            end

            humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
            local swimming = Enum.HumanoidStateType.Swimming

            if humanoid:GetState() == swimming then
                humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
            end
        end

        tbl12.RestoreWaterSettings = function()
            fn24(false)
            fn25(false)

            for k, waterPartState in pairs(tbl7.WaterPartStates) do
                if k.Parent then
                    local v20 = waterPartState[2]
                    k.CanCollide = waterPartState[1]
                    k.Transparency = v20
                end
            end

            table.clear(tbl7.WaterPartStates)

            for k, waterSetting in pairs(tbl7.WaterSettings) do
                terrain[k] = waterSetting
            end
        end

        Graphics:AddDivider("Water")

        Graphics:AddToggle("CustomWaterT", {
            Text = "Realistic Water",
            Default = false,
            Callback = function(arg)
                fn24(arg)
                local v20, v21, v22 = tbl12.Char()
                fn25(arg and tbl8.NonSwimmableWater, v22)
            end,
        }):AddColorPicker("CustomWaterP", {
            Text = "Water Color",
            Default = tbl7.WaterSettings.WaterColor,
            Callback = function(waterColor)
                terrain.WaterColor = waterColor
            end,
        })

        local v20 = Graphics:AddDependencyBox()
        v20:SetupDependencies({ { toggles.CustomWaterT, true } })

        v20:AddToggle("NonSwimmableWater", {
            Text = "Non-Swimmable Water",
            Tooltip = "Makes your character fall through Terrain water instead of swimming",
            Callback = function(nonSwimmableWater)
                tbl8.NonSwimmableWater = nonSwimmableWater
                local v21, v22, v23 = tbl12.Char()
                fn25(nonSwimmableWater and toggles.CustomWaterT.Value, v23)
            end,
        })

        v20:AddSlider("WaterWaveSize", {
            Text = "Wave Size",
            Default = math.round(tbl7.WaterSettings.WaterWaveSize * 100) / 100,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(waterWaveSize)
                terrain.WaterWaveSize = waterWaveSize
            end,
        })

        v20:AddSlider("WaterWaveSpeed", {
            Text = "Wave Speed",
            Default = math.round(tbl7.WaterSettings.WaterWaveSpeed * 10) / 10,
            Min = 0,
            Max = 100,
            Rounding = 1,
            Compact = true,
            Callback = function(waterWaveSpeed)
                terrain.WaterWaveSpeed = waterWaveSpeed
            end,
        })

        v20:AddSlider("WaterTransparency", {
            Text = "Transparency",
            Default = math.round(tbl7.WaterSettings.WaterTransparency * 100) / 100,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(waterTransparency)
                terrain.WaterTransparency = waterTransparency
            end,
        })

        v20:AddSlider("WaterReflectance", {
            Text = "Reflectance",
            Default = math.round(tbl7.WaterSettings.WaterReflectance * 100) / 100,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(waterReflectance)
                terrain.WaterReflectance = waterReflectance
            end,
        })

        localPlayer.CharacterAdded:Connect(function(character)
            if flag11 or not tbl8.NonSwimmableWater or not toggles.CustomWaterT.Value then
                return
            end
            local humanoid = character:WaitForChild("Humanoid", 5)

            if humanoid then
                fn25(true, humanoid)
            end
        end)

        Graphics:AddDivider("Shaders")

        local tbl17 = {
            Lighting = {
                Ambient = Lighting.Ambient,
                Brightness = Lighting.Brightness,
                ColorShift_Bottom = Lighting.ColorShift_Bottom,
                ColorShift_Top = Lighting.ColorShift_Top,
                ExposureCompensation = Lighting.ExposureCompensation,
                FogColor = Lighting.FogColor,
                FogEnd = Lighting.FogEnd,
                FogStart = Lighting.FogStart,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                ShadowSoftness = Lighting.ShadowSoftness,
            },
            Settings = {
                Brightness = 2.14,
                Exposure = 0.24,
                BloomIntensity = 0.1,
                Saturation = 0.05,
                TintColor = Color3.fromRGB(255, 224, 219),
            },
            Effects = {},
        }

        local function fn26()
            for _, child in ipairs(Lighting:GetChildren()) do
                if child:GetAttribute("RSC") then
                    child:Destroy()
                end
            end

            table.clear(tbl17.Effects)
        end

        Graphics:AddToggle("ShadersT", {
            Text = "Shaders",
            Default = false,
            Callback = function(shaders)
                tbl8.Shaders = shaders
                fn26()

                if shaders then
                    local settings_ = tbl17.Settings

                    for k in pairs(tbl17.Lighting) do
                        tbl17.Lighting[k] = Lighting[k]
                    end

                    Lighting.Brightness = settings_.Brightness
                    Lighting.ColorShift_Bottom = Color3.fromRGB(11, 0, 20)
                    Lighting.ColorShift_Top = Color3.fromRGB(240, 127, 14)
                    Lighting.OutdoorAmbient = Color3.fromRGB(34, 0, 49)
                    Lighting.FogColor = Color3.fromRGB(94, 76, 106)
                    Lighting.FogEnd = 1000
                    Lighting.FogStart = 0
                    Lighting.ExposureCompensation = settings_.Exposure
                    Lighting.ShadowSoftness = 0
                    Lighting.Ambient = Color3.fromRGB(59, 33, 27)

                    for _, v21 in ipairs({
                        { "BloomEffect", { Intensity = settings_.BloomIntensity, Threshold = 0, Size = 100 } },
                        { "BlurEffect", { Size = 2 } },
                        { "ColorCorrectionEffect", { Saturation = settings_.Saturation, TintColor = settings_.TintColor } },
                        { "SunRaysEffect", { Intensity = 0.05 } },
                    }) do
                        local instance = Instance.new(v21[1])
                        instance.Name = "RSC"
                        instance:SetAttribute("RSC", true)

                        for k, v22 in pairs(v21[2]) do
                            instance[k] = v22
                        end

                        instance.Parent = Lighting
                        tbl17.Effects[v21[1]] = instance
                    end
                else
                    for k, v21 in pairs(tbl17.Lighting) do
                        Lighting[k] = v21
                    end
                end
            end,
        }):AddColorPicker("ShaderTintColor", {
            Default = tbl17.Settings.TintColor,
            Title = "Tint Color",
            Callback = function(tintColor)
                tbl17.Settings.TintColor = tintColor
                local colorCorrectionEffect = tbl17.Effects.ColorCorrectionEffect

                if colorCorrectionEffect and colorCorrectionEffect.Parent then
                    colorCorrectionEffect.TintColor = tintColor
                end
            end,
        })

        local v21 = Graphics:AddDependencyBox()
        v21:SetupDependencies({ { toggles.ShadersT, true } })

        v21:AddSlider("ShaderBrightness", {
            Text = "Brightness",
            Default = tbl17.Settings.Brightness,
            Min = 0,
            Max = 5,
            Rounding = 2,
            Compact = true,
            Callback = function(brightness)
                tbl17.Settings.Brightness = brightness

                if tbl8.Shaders then
                    Lighting.Brightness = brightness
                end
            end,
        })

        v21:AddSlider("ShaderExposure", {
            Text = "Exposure",
            Default = tbl17.Settings.Exposure,
            Min = -3,
            Max = 3,
            Rounding = 2,
            Compact = true,
            Callback = function(exposure)
                tbl17.Settings.Exposure = exposure

                if tbl8.Shaders then
                    Lighting.ExposureCompensation = exposure
                end
            end,
        })

        v21:AddSlider("ShaderBloomIntensity", {
            Text = "Bloom Intensity",
            Default = tbl17.Settings.BloomIntensity,
            Min = 0,
            Max = 3,
            Rounding = 2,
            Compact = true,
            Callback = function(bloomIntensity)
                tbl17.Settings.BloomIntensity = bloomIntensity
                local bloomEffect = tbl17.Effects.BloomEffect

                if bloomEffect and bloomEffect.Parent then
                    bloomEffect.Intensity = bloomIntensity
                end
            end,
        })

        v21:AddSlider("ShaderSaturation", {
            Text = "Saturation",
            Default = tbl17.Settings.Saturation,
            Min = -1,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(saturation)
                tbl17.Settings.Saturation = saturation
                local colorCorrectionEffect = tbl17.Effects.ColorCorrectionEffect

                if colorCorrectionEffect and colorCorrectionEffect.Parent then
                    colorCorrectionEffect.Saturation = saturation
                end
            end,
        })

        Graphics:AddDivider("Particles")
        local particleSettings = tbl7.ParticleSettings

        local function fn27(arg, arg2)
            particleSettings[arg] = arg2

            if particleSettings.Enabled then
                tbl12.UpdateParticles(arg)
            end
        end

        Graphics:AddToggle("ParticlesT", { Text = "Particles", Default = false, Callback = tbl12.SetParticlesEnabled }):AddColorPicker("ParticlesCo", {
            Default = particleSettings.Color,
            Title = "Color",
            Callback = function(arg)
                fn27("Color", arg)
            end,
        })

        local v22 = Graphics:AddDependencyBox()
        v22:SetupDependencies({ { toggles.ParticlesT, true } })

        v22:AddDropdown("ParticlesDropdown", {
            Values = { "Circles", "Snowflakes", "Moonlight", "Custom" },
            Multi = false,
            Default = "Circles",
            Searchable = true,
            Text = "Texture",
            Callback = function(arg)
                if arg == "Moonlight" then
                    fn27("Texture", "rbxassetid://79685990879972")
                elseif arg == "Snowflakes" then
                    fn27("Texture", "rbxassetid://14443362047")
                elseif arg == "Circles" then
                    fn27("Texture", "rbxassetid://242109931")
                elseif arg == "Custom" and tbl9.CustomParticle then
                    fn27("Texture", tbl9.CustomParticle)
                end
            end,
        })

        local v23 = v22:AddDependencyBox()
        v23:SetupDependencies({ { options.ParticlesDropdown, "Custom" } })

        v23:AddInput("customParticleBoxInput", {
            Text = "Custom Image ID/Link",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl12.ResolveAssetInput(arg, "ParticleTexture", "image", function(customParticle)
                    tbl9.CustomParticle = customParticle

                    if options.ParticlesDropdown.Value == "Custom" then
                        fn27("Texture", customParticle or "rbxassetid://242109931")
                    end
                end)
            end,
        })

        v22:AddSlider("PDensity", {
            Text = "Density (Count)",
            Default = particleSettings.Count,
            Min = 100,
            Max = 5000,
            Compact = true,
            Callback = function(arg)
                fn27("Count", arg)
            end,
        })

        v22:AddSlider("PSize", {
            Text = "Size",
            Default = particleSettings.ParticleSize,
            Min = 0.1,
            Max = 5,
            Rounding = 1,
            Compact = true,
            Callback = function(arg)
                fn27("ParticleSize", arg)
            end,
        })

        v22:AddSlider("PMaxSp", {
            Text = "Max Speed",
            Default = particleSettings.SpeedMax,
            Min = 0,
            Max = 10,
            Rounding = 1,
            Compact = true,
            Callback = function(arg)
                fn27("SpeedMax", arg)
            end,
        })

        v22:AddSlider("PBoxSize", {
            Text = "Box Size",
            Default = particleSettings.BoxSize,
            Min = 50,
            Max = 2000,
            Compact = true,
            Callback = function(arg)
                fn27("BoxSize", arg)
            end,
        })

        Graphics:AddDivider("Boost FPS")
        Graphics:AddToggle("BoostFPS", { Text = "Boost FPS", Default = false, Callback = tbl12.SetBoostFPS })

        Graphics:AddDropdown("BoostFPSOptions", {
            Text = "Disable",
            Values = { "Materials", "Textures", "Reflections", "Shadows" },
            Default = { "Materials", "Textures", "Reflections", "Shadows" },
            Multi = true,
            AllowNull = true,
            Callback = tbl12.SetBoostFPSOptions,
        })
    end

    do
        local Character = tbl15.Visual:AddRightGroupbox("Character", "person-standing")

        Character:AddToggle("ForcefieldChar", {
            Text = "Highlight Your Character",
            Default = false,
            Callback = tbl12.SetCharacterHighlight,
        }):AddColorPicker("ForcefieldColor", {
            Default = tbl9.ForcefieldColor,
            Title = "Highlight Color",
            Callback = function(forcefieldColor)
                tbl9.ForcefieldColor = forcefieldColor
                tbl12.UpdateCharacterHighlight()
            end,
        })

        tbl12.AddRainbowToggle(Character, "RGBForcefieldChar", "RGB Highlight", "ForcefieldColor")

        Character:AddDropdown("CharacterHighlightAffect", {
            Text = "Affect",
            Values = { "Character", "Coconut Forms", "China Hat", "Anti Kick" },
            Default = { "Character", "Coconut Forms", "China Hat", "Anti Kick" },
            Multi = true,
            AllowNull = true,
            Callback = function(characterHighlightAffects)
                tbl7.CharacterHighlightAffects = characterHighlightAffects
                tbl12.SetCharacterHighlight(tbl8.ForcefieldChar)
            end,
        })

        Character:AddDivider("China Hat")

        Character:AddToggle("ChinaHat", { Text = "China Hat", Default = false, Callback = tbl12.SetChinaHat }):AddColorPicker("ChinaHatColor", {
            Default = tbl9.ChinaHatColor,
            Title = "Hat Color",
            Callback = function(chinaHatColor)
                tbl9.ChinaHatColor = chinaHatColor
                tbl12.UpdateChinaHat()
            end,
        })

        tbl12.AddRainbowToggle(Character, "RGBChinaHat", "RGB China Hat", "ChinaHatColor")
    end

    do
        local v20 = tbl15.Visual:AddLeftTabbox("Game Tweaks")
        local v21 = v20:AddTab("Lines", "spline")
        local tbl16 = {}

        for k in tbl7.LineTypes, nil, nil do
            table.insert(tbl16, k)
        end

        v21:AddDropdown("CustomLineDropdown", {
            Values = tbl16,
            Multi = false,
            Default = 1,
            Searchable = true,
            Text = "Line Texture",
            Callback = function(customLine)
                tbl9.CustomLine = customLine
            end,
        })

        v21:AddToggle("EnableCL", {
            Text = "Toggle Custom Line",
            Default = false,
            Callback = function(customLine)
                tbl8.CustomLine = customLine
            end,
        })

        v21:AddDivider()

        v21:AddToggle("GObjectInfo", {
            Text = "Grabbed Object Information",
            Default = false,
            Tooltip = "Shows you info about the object you're currently grabbing, what should I add in this?",
            Callback = function(goi)
                tbl8.GOI = goi
            end,
        })

        local v22 = v20:AddTab("Crosshair", "crosshair")

        v22:AddToggle("CustomCrosshair", { Text = "Custom Crosshair", Default = false, Callback = tbl12.SetCustomCrosshair }):AddColorPicker("CustomCrosshairColor", {
            Default = tbl9.CustomCrosshairColor,
            Title = "Crosshair Color",
            Callback = function(customCrosshairColor)
                tbl9.CustomCrosshairColor = customCrosshairColor
                tbl12.UpdateCustomCrosshair()
            end,
        })

        v22:AddInput("CustomCrosshairImage", {
            Text = "Image Link/ID",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl12.ResolveAssetInput(arg, "CrosshairImage", "image", function(customCrosshairImage)
                    tbl9.CustomCrosshairImage = customCrosshairImage
                    tbl12.UpdateCustomCrosshair()
                end)
            end,
        })

        v22:AddSlider("CustomCrosshairSize", {
            Text = "Crosshair Size",
            Default = tbl9.CustomCrosshairSize,
            Min = 8,
            Max = 128,
            Rounding = 0,
            Suffix = " px",
            Compact = true,
            Callback = function(customCrosshairSize)
                tbl9.CustomCrosshairSize = customCrosshairSize
                tbl12.UpdateCustomCrosshair()
            end,
        })

        local v23 = v20:AddTab("Blackhole", "image")

        tbl12.UpdateBlackHoleImage = function()
            local flag12 = tbl8.CustomBlackHole and tbl9.CustomBlackhole ~= nil

            for _, v24 in workspace:GetChildren() do
                if not (v24.Name ~= "BlackHoleKick" and v24.Name ~= "StayedBH") then
                    local hole = v24:FindFirstChild("Hole")
                    local billboardGui = hole and hole:FindFirstChild("BillboardGui")
                    local large = billboardGui and billboardGui:FindFirstChild("Large")
                    billboardGui = billboardGui and billboardGui:FindFirstChild("Small")

                    if hole and large and large:IsA("ImageLabel") then
                        local customBlackhole

                        if flag12 then
                            customBlackhole = tbl9.CustomBlackhole
                        else
                            customBlackhole = "rbxassetid://9920612764"
                        end

                        large.Image = customBlackhole
                        local customBHColor

                        if flag12 then
                            customBHColor = tbl9.CustomBHColor
                        else
                            customBHColor = Color3.new(0, 0, 0)
                        end

                        large.ImageColor3 = customBHColor
                        local transparency

                        if flag12 then
                            transparency = 1
                        else
                            transparency = 0
                        end

                        hole.Transparency = transparency

                        if billboardGui then
                            billboardGui.Visible = not flag12
                        end
                    end
                end
            end
        end

        v23:AddDivider("Blackhole Sound")

        v23:AddInput("BlackholeSoundLink", {
            Text = "Sound ID/MP3 Link",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl12.ResolveAssetInput(arg, "BlackholeSound", "sound", function(customBlackholeSound)
                    tbl9.CustomBlackholeSound = customBlackholeSound
                end)
            end,
        })

        v23:AddToggle("EnableCBHS", {
            Text = "Toggle Custom Sound",
            Default = false,
            Callback = function(customBlackholeSound)
                tbl8.CustomBlackholeSound = customBlackholeSound
            end,
        })

        v23:AddDivider("Blackhole Image")

        v23:AddInput("BlackholeLink", {
            Text = "Image Link/ID",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl12.ResolveAssetInput(arg, "BlackholeImage", "image", function(customBlackhole)
                    tbl9.CustomBlackhole = customBlackhole
                    tbl12.UpdateBlackHoleImage()
                end)
            end,
        })

        v23:AddToggle("EnableCBH", {
            Text = "Toggle Custom Image",
            Default = false,
            Callback = function(customBlackHole)
                tbl8.CustomBlackHole = customBlackHole
                tbl12.UpdateBlackHoleImage()
            end,
        })

        v23:AddDivider("Misc")

        v23:AddLabel("Blackhole Color"):AddColorPicker("BHColorPicker", {
            Default = Color3.new(1, 1, 1),
            Title = "Blackhole Color",
            Callback = function(customBHColor)
                tbl9.CustomBHColor = customBHColor

                for _, v24 in workspace:GetChildren() do
                    if not (v24.Name ~= "BlackHoleKick" and v24.Name ~= "StayedBH") then
                        local hole = v24:WaitForChild("Hole", 0.25)

                        if hole then
                            local billboardGui = hole:WaitForChild("BillboardGui", 1.5)

                            if billboardGui then
                                local large = billboardGui:WaitForChild("Large", 1.5)
                                local small = billboardGui:WaitForChild("Small", 1.5)

                                if large and large:IsA("ImageLabel") then
                                    large.ImageColor3 = customBHColor
                                end

                                if small and small:IsA("ImageLabel") then
                                    small.ImageColor3 = customBHColor
                                end
                            end
                        end
                    end
                end
            end,
        })

        v23:AddToggle("EnableBHStaying", {
            Text = "Toggle Blackhole Staying",
            Default = false,
            Tooltip = "Makes blackholes not disappear after spinning, until you turn this off.",
            Callback = function(blackholeStaying)
                tbl8.BlackholeStaying = blackholeStaying
            end,
        })

        local v24 = v20:AddTab("Ambience", "volume-2")
        local mapNoises = map:FindFirstChild("MapNoises")
        local tbl17 = {}

        local tbl18 = {
            {
                "MuteAmbience",
                "Mute Ambience",
                function(arg)
                    return mapNoises and arg:IsDescendantOf(mapNoises)
                end,
            },
            {
                "MuteBoomboxes",
                "Mute Boomboxes & Jukeboxes",
                function(arg)
                    return arg.Name ~= "SineWave" and arg.Parent and arg.Parent.Name == "Speaker"
                end,
            },
            {
                "MuteScreams",
                "Mute Screams",
                function(arg)
                    return arg.Name == "Scream" and arg.Parent and arg.Parent.Name == "HumanoidRootPart"
                end,
                true,
            },
            {
                "MuteExplosions",
                "Mute Explosions",
                function(arg)
                    local parent2 = arg.Parent
                    return parent2 and parent2:IsA("BasePart") and parent2.Name == "Part" and parent2.Parent == workspace
                end,
            },
            {
                "MuteSoundwaves",
                "Mute Soundwaves",
                function(arg)
                    return arg.Name == "SineWave"
                end,
                true,
            },
            {
                "MuteRhythmMakers",
                "Mute Rhythm Makers",
                function(arg)
                    return arg.Name:lower():match("^sound[1-8]$") ~= nil
                end,
                true,
            },
            {
                "MuteInstruments",
                "Mute Instruments",
                function(arg)
                    return arg.Parent and arg.Parent.Name == "MusicPart"
                end,
                true,
            },
        }

        local function fn21(arg)
            for _, v25 in tbl18, nil, nil do
                local v26 = toggles[v25[1]]
                if v26 and v26.Value and v25[3](arg) then
                    return v25
                end
            end

            return false
        end

        local function fn22(arg)
            if not arg:IsA("Sound") then
                return
            end
            local v25 = fn21(arg)
            local v26 = tbl17[arg]

            if v25 then
                if not v26 then
                    local tbl19 = { arg.Volume }
                    tbl17[arg] = tbl19

                    if v25[4] then
                        tbl19[2] = arg:GetPropertyChangedSignal("Volume"):Connect(function()
                            if fn21(arg) and arg.Volume ~= 0 then
                                arg.Volume = 0
                            end
                        end)
                    end
                end

                arg.Volume = 0
            elseif v26 then
                tbl17[arg] = nil

                if v26[2] then
                    v26[2]:Disconnect()
                end

                if arg.Parent then
                    arg.Volume = v26[1]
                end
            end
        end

        local function fn23(arg)
            local flag12 = false

            for _, v25 in tbl18, nil, nil do
                flag12 = flag12 or toggles[v25[1]].Value
            end

            tbl12.SetRuntimeConnection("MutedSounds", workspace.DescendantAdded, flag12, fn22)

            for k in tbl17, nil, nil do
                fn22(k)
            end

            if arg then
                for _, v25 in workspace:QueryDescendants("Sound") do
                    fn22(v25)
                end
            end
        end

        tbl12.ClearMutedSounds = function()
            tbl12.SetRuntimeConnection("MutedSounds", nil, false)

            for k, v25 in tbl17, nil, nil do
                if v25[2] then
                    v25[2]:Disconnect()
                end

                if k.Parent then
                    k.Volume = v25[1]
                end
            end

            table.clear(tbl17)
        end

        for _, v25 in tbl18, nil, nil do
            v24:AddToggle(v25[1], {
                Text = v25[2],
                Default = false,
                Callback = function(arg)
                    fn23(arg)
                end,
            })
        end
    end

    do
        local Sky = tbl15.Visual:AddLeftGroupbox("Sky", "cloudy")
        local sky = Lighting:FindFirstChildOfClass("Sky")
        local flag12 = not sky
        local tbl16 = { Created = flag12, ClockTime = Lighting.ClockTime }

        if flag12 then
            sky = Instance.new("Sky")
            sky.Name = "EterniumSky"
            sky.Parent = Lighting
        end

        tbl16.Instance = sky
        tbl16.SunAngularSize = sky.SunAngularSize
        tbl16.SkyboxBk = sky.SkyboxBk
        tbl16.SkyboxDn = sky.SkyboxDn
        tbl16.SkyboxFt = sky.SkyboxFt
        tbl16.SkyboxLf = sky.SkyboxLf
        tbl16.SkyboxRt = sky.SkyboxRt
        tbl16.SkyboxUp = sky.SkyboxUp

        local function fn21()
            if sky and sky.Parent == Lighting then
                return sky
            end
            sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
            local v20 = sky
            local name

            if sky.Name ~= "Sky" then
                name = sky.Name
            else
                name = "EterniumSky"
            end

            v20.Name = name
            sky.Parent = Lighting
            return sky
        end

        local function fn22(arg)
            local v20 = fn21()

            local tbl17 = arg and { SkyboxBk = arg, SkyboxDn = arg, SkyboxFt = arg, SkyboxLf = arg, SkyboxRt = arg, SkyboxUp = arg } or {
                SkyboxBk = tbl16.SkyboxBk,
                SkyboxDn = tbl16.SkyboxDn,
                SkyboxFt = tbl16.SkyboxFt,
                SkyboxLf = tbl16.SkyboxLf,
                SkyboxRt = tbl16.SkyboxRt,
                SkyboxUp = tbl16.SkyboxUp,
            }

            for k, v21 in pairs(tbl17) do
                v20[k] = v21
            end
        end

        Sky:AddDivider("Skybox")

        Sky:AddToggle("CustomSkyboxT", {
            Text = "Custom Skybox",
            Default = false,
            Callback = function(arg)
                if arg and tbl9.SkyboxImage then
                    fn22(tbl9.SkyboxImage)
                else
                    fn22()
                end
            end,
        })

        Sky:AddInput("SkyboxLink", {
            Text = "Skybox Link/Image ID",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl12.ResolveAssetInput(arg, "SkyboxImage", "image", function(skyboxImage)
                    tbl9.SkyboxImage = skyboxImage

                    if toggles.CustomSkyboxT.Value then
                        fn22(skyboxImage)
                    end
                end)
            end,
        })

        Sky:AddDivider("Sun")

        Sky:AddSlider("TimeOfDay", {
            Text = "Time of Day",
            Default = Lighting.ClockTime,
            Min = 0,
            Max = 23,
            Rounding = 0,
            Callback = function(clockTime)
                Lighting.ClockTime = clockTime
            end,
        })

        Sky:AddSlider("SunSize", {
            Text = "Sun Size",
            Default = sky.SunAngularSize,
            Min = 0,
            Max = 60,
            Rounding = 0,
            Callback = function(sunAngularSize)
                fn21().SunAngularSize = sunAngularSize
            end,
        })

        Sky:AddDivider("Clouds")
        local clouds = terrain:FindFirstChildOfClass("Clouds")
        tbl16.CloudsCreated = not clouds
        clouds = clouds or Instance.new("Clouds")
        clouds.Parent = terrain
        tbl16.Clouds = clouds
        tbl16.CloudColor = clouds.Color
        tbl16.CloudDensity = clouds.Density
        tbl16.CloudCover = clouds.Cover
        tbl16.CloudsEnabled = clouds.Enabled

        Sky:AddLabel("Clouds Color"):AddColorPicker("CloudColor", {
            Default = clouds.Color,
            Title = "Color",
            Callback = function(color)
                clouds.Color = color
            end,
        })

        Sky:AddSlider("CloudsDensity", {
            Text = "Clouds Density",
            Default = math.round(tbl16.CloudDensity * 1000) / 1000,
            Min = 0,
            Max = 1,
            Rounding = 3,
            Callback = function(density)
                clouds.Density = density
            end,
        })

        Sky:AddSlider("CloudsCover", {
            Text = "Clouds Cover",
            Default = math.round(tbl16.CloudCover * 1000) / 1000,
            Min = 0,
            Max = 1,
            Rounding = 3,
            Callback = function(cover)
                clouds.Cover = cover
            end,
        })

        Sky:AddToggle("CloudsEnabled", {
            Text = "Enable Clouds",
            Default = clouds.Enabled,
            Callback = function(enabled)
                clouds.Enabled = enabled
            end,
        })

        tbl12.AddRainbowToggle(Sky, "RGBClouds", "RGB Clouds", "CloudColor")

        tbl12.RestoreSkySettings = function()
            Lighting.ClockTime = tbl16.ClockTime

            if tbl16.Created then
                if tbl16.Instance.Parent then
                    tbl16.Instance:Destroy()
                end
            elseif tbl16.Instance.Parent then
                sky = tbl16.Instance
                sky.SunAngularSize = tbl16.SunAngularSize
                fn22()
            end

            if tbl16.CloudsCreated then
                if clouds.Parent then
                    clouds:Destroy()
                end
            elseif clouds.Parent then
                clouds.Color = tbl16.CloudColor
                clouds.Density = tbl16.CloudDensity
                clouds.Cover = tbl16.CloudCover
                clouds.Enabled = tbl16.CloudsEnabled
            end
        end
    end

    tbl12.GetTarget = function()
        if not lib.IsMobile and mouse then
            return mouse.Target
        end
        local viewportSize = currentCamera.ViewportSize
        local v20 = currentCamera:ViewportPointToRay(viewportSize.X / 2, viewportSize.Y / 2)
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        local v21 = tbl12.Char()

        if v21 then
            raycastParams.FilterDescendantsInstances = { v21 }
        end

        local hit = workspace:Raycast(v20.Origin, v20.Direction * 1000, raycastParams)
        return hit and hit.Instance
    end

    tbl12.GetHit = function()
        if not lib.IsMobile and mouse then
            return mouse.Hit
        end
        local viewportSize = currentCamera.ViewportSize
        local v20 = currentCamera:ViewportPointToRay(viewportSize.X / 2, viewportSize.Y / 2)
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        local v21 = tbl12.Char()

        if v21 then
            raycastParams.FilterDescendantsInstances = { v21 }
        end

        local hit = workspace:Raycast(v20.Origin, v20.Direction * 1000, raycastParams)
        local cframe

        if hit then
            cframe = CFrame.new(hit.Position)
        else
            cframe = CFrame.new(v20.Origin + v20.Direction * 1000)
        end

        return cframe
    end

    tbl12.AddKeybind = function(arg, arg2, arg3, arg4, arg5, arg6)
        if arg5 == "Toggle" then
            tbl7.ToggleStates[arg3] = false
        end

        tbl7.RegisteredKeybinds[arg3] = function()
            if arg5 == "Toggle" then
                tbl7.ToggleStates[arg3] = not tbl7.ToggleStates[arg3]
                arg6(tbl7.ToggleStates[arg3])
            else
                arg6(true)
            end
        end

        table.insert(tbl7.KeybindNames, arg3)
    end

    tbl12.AddMobileButton = function(arg, position)
        if not tbl7.RegisteredKeybinds[arg] or tbl7.ActiveDraggableButtons[arg] then
            return
        end

        local v20 = lib:AddDraggableButton(arg, function()
            local v20 = tbl7.RegisteredKeybinds[arg]

            if v20 then
                v20()
            end
        end)

        if typeof(position) == "UDim2" then
            v20.Button.Position = position
        end

        tbl7.ActiveDraggableButtons[arg] = v20
        return v20
    end

    tbl12.RemoveMobileButton = function(arg)
        local v20 = tbl7.ActiveDraggableButtons[arg]
        if not v20 then
            return
        end
        v20:Destroy()
        tbl7.ActiveDraggableButtons[arg] = nil
    end

    do
        local Gamepasses = tbl15.Misc:AddLeftTabbox("Gamepasses")
        local Gamepasses2 = Gamepasses:AddTab("Toggles", "dollar-sign")
        local tbl16 = { Enabled = false }

        Gamepasses2:AddToggle("FartherReach", {
            Text = "Further Reach Line",
            Default = false,
            Tooltip = "Increases your reach",
            Callback = function(arg)
                local flag12 = arg and not flag11
                if tbl16.Enabled == flag12 then
                    return
                end

                if flag12 then
                    local gamepassEvents = ReplicatedStorage:FindFirstChild("GamepassEvents")
                    local menuToys = ReplicatedStorage:FindFirstChild("MenuToys")
                    local furtherReachBoughtNotifier = gamepassEvents and gamepassEvents:FindFirstChild("FurtherReachBoughtNotifier")
                    local limitedTimeToyEvent = menuToys and menuToys:FindFirstChild("LimitedTimeToyEvent")
                    local fartherReach = localPlayer:FindFirstChild("FartherReach")
                    if not (furtherReachBoughtNotifier and furtherReachBoughtNotifier:IsA("RemoteEvent") and limitedTimeToyEvent and limitedTimeToyEvent:IsA("RemoteEvent")) or fartherReach and not fartherReach:IsA("BoolValue") then
                        toggles.FartherReach:SetValue(false)
                        return fn18("Further Reach is unavailable: required game objects are missing or invalid.")
                    end
                    local v20 = tbl16
                    local v21 = tbl16
                    local v22 = tbl16
                    local v23 = tbl16
                    tbl16.Enabled = true
                    v20.Notifier = furtherReachBoughtNotifier
                    v21.Event = limitedTimeToyEvent
                    v22.Events = gamepassEvents
                    v23.Toys = menuToys
                    local v24 = tbl16
                    local v25 = tbl16
                    local boolValue = fartherReach or Instance.new("BoolValue")
                    fartherReach = fartherReach and fartherReach.Value
                    v24.Line = boolValue
                    v25.LineValue = fartherReach
                    local line = tbl16.Line
                    local line2 = tbl16.Line
                    local v26 = localPlayer
                    tbl16.Line.Name = "FartherReach"
                    line.Value = true
                    line2.Parent = v26
                    furtherReachBoughtNotifier.Parent = workspace
                    limitedTimeToyEvent.Name = "FurtherReachBoughtNotifier"
                    limitedTimeToyEvent.Parent = gamepassEvents
                    local connection = nil

                    local function fn21(character)
                        if not connection.Connected or flag11 then
                            return
                        end
                        local grabbingScript = character and character:WaitForChild("GrabbingScript", 5)
                        if not (connection.Connected and not flag11 and character == localPlayer.Character and grabbingScript and grabbingScript.Parent == character and grabbingScript:IsA("LocalScript")) then
                            return
                        end

                        if tbl16.Script then
                            tbl16.Script:Disconnect()
                        end

                        local function fn22()
                            if connection.Connected and not flag11 and character == localPlayer.Character and grabbingScript.Parent == character and grabbingScript.Enabled and limitedTimeToyEvent.Parent then
                                limitedTimeToyEvent:FireServer()
                            end
                        end

                        grabbingScript.Enabled = false
                        grabbingScript.Enabled = true

                        tbl16.Script = grabbingScript:GetPropertyChangedSignal("Enabled"):Connect(function()
                            if grabbingScript.Enabled then
                                task.delay(1, fn22)
                            end
                        end)

                        task.delay(1, fn22)
                    end

                    connection = localPlayer.CharacterAdded:Connect(fn21)
                    tbl16.Connection = connection
                    task.spawn(fn21, localPlayer.Character)
                else
                    tbl16.Enabled = false

                    if tbl16.Connection then
                        tbl16.Connection:Disconnect()
                    end

                    if tbl16.Script then
                        tbl16.Script:Disconnect()
                    end

                    if tbl16.Line and tbl16.Line.Parent then
                        if tbl16.LineValue == nil then
                            tbl16.Line:Destroy()
                        else
                            tbl16.Line.Value = tbl16.LineValue
                        end
                    end

                    if tbl16.Event and tbl16.Event.Parent and tbl16.Toys.Parent then
                        local event = tbl16.Event
                        local toys = tbl16.Toys
                        tbl16.Event.Name = "LimitedTimeToyEvent"
                        event.Parent = toys
                    end

                    if tbl16.Notifier and tbl16.Notifier.Parent and tbl16.Events.Parent then
                        tbl16.Notifier.Parent = tbl16.Events
                    end

                    local v20 = tbl16
                    local v21 = tbl16
                    local v22 = tbl16
                    local v23 = tbl16
                    tbl16.Connection = nil
                    v20.Script = nil
                    v21.Line = nil
                    v22.Event = nil
                    v23.Notifier = nil
                    local grabbingScript = localPlayer.Character and localPlayer.Character:FindFirstChild("GrabbingScript")

                    if grabbingScript and grabbingScript:IsA("LocalScript") then
                        grabbingScript.Enabled = false
                        grabbingScript.Enabled = true
                    end
                end

                local grabParts = workspace:FindFirstChild("GrabParts")

                if grabParts then
                    grabParts:Destroy()
                end
            end,
        })

        Gamepasses2:AddToggle("GradientLineT", {
            Text = "Gradient Line",
            Default = false,
            Tooltip = "Changes the color of your line to the selected gradient in Config",
            Callback = function(gradientLine)
                tbl8.GradientLine = gradientLine

                task.spawn(function()
                    local gradients = tbl7.Gradients

                    while task.wait(0.5) and tbl8.GradientLine and not flag11 do
                        local updateLineColorsEvent = ReplicatedStorage.DataEvents.UpdateLineColorsEvent
                        local fireServer = updateLineColorsEvent.FireServer
                        local colorSequence = ColorSequence.new
                        local tbl17 = {}
                        local v20 = ColorSequenceKeypoint.new(0, gradients.Color1)
                        local v21 = ColorSequenceKeypoint.new(0.125, gradients.Color2)
                        local v22 = ColorSequenceKeypoint.new(0.25, gradients.Color3)
                        local v23 = ColorSequenceKeypoint.new(0.375, gradients.Color4)
                        local v24 = ColorSequenceKeypoint.new(0.5, gradients.Color5)
                        local v25 = ColorSequenceKeypoint.new(0.625, gradients.Color6)
                        local v26 = ColorSequenceKeypoint.new(0.75, gradients.Color7)
                        local v27 = ColorSequenceKeypoint.new(0.875, gradients.Color8)
                        local new = ColorSequenceKeypoint.new
                        local dotColor = gradients.DotColor
                        tbl17[1] = v20
                        tbl17[2] = v21
                        tbl17[3] = v22
                        tbl17[4] = v23
                        tbl17[5] = v24
                        tbl17[6] = v25
                        tbl17[7] = v26
                        tbl17[8] = v27

                        do
                            local values = table.pack(new(1, dotColor))
                            table.move(values, 1, values.n, 9, tbl17)
                        end

                        local color1 = gradients.Color1
                        local color2 = gradients.Color2
                        local color3 = gradients.Color3
                        local color4 = gradients.Color4
                        local color5 = gradients.Color5
                        local color6 = gradients.Color6
                        local color7 = gradients.Color7
                        local color8 = gradients.Color8
                        local dotColor2 = gradients.DotColor
                        fireServer(updateLineColorsEvent, colorSequence(tbl17), color1, color2, color3, color4, color5, color6, color7, color8, dotColor2)
                    end
                end)
            end,
        })

        Gamepasses2:AddToggle("FasterEscapeT", {
            Text = "Faster Escape",
            Default = false,
            Tooltip = "Allows you to escape in 3 seconds instead of 12",
            Callback = function(fasterEscape)
                tbl8.FasterEscape = fasterEscape
            end,
        })

        local Config = Gamepasses:AddTab("Config", "settings")

        Config:AddSlider("FastEscapeSlider", {
            Text = "Faster Escape",
            Default = 3,
            Min = 0,
            Max = 12,
            Rounding = 0,
            Compact = true,
            Callback = function(fasterEscape)
                tbl9.FasterEscape = fasterEscape
            end,
        })

        Config:AddDivider()

        Config:AddLabel("Line Color 1"):AddColorPicker("LineC1", {
            Default = tbl7.Gradients.Color1,
            Title = "Line Color 1",
            Callback = function(color1)
                tbl7.Gradients.Color1 = color1
            end,
        })

        Config:AddLabel("Line Color 2"):AddColorPicker("LineC2", {
            Default = tbl7.Gradients.Color2,
            Title = "Line Color 2",
            Callback = function(color2)
                tbl7.Gradients.Color2 = color2
            end,
        })

        Config:AddLabel("Line Color 3"):AddColorPicker("LineC3", {
            Default = tbl7.Gradients.Color3,
            Title = "Line Color 3",
            Callback = function(color3)
                tbl7.Gradients.Color3 = color3
            end,
        })

        Config:AddLabel("Line Color 4"):AddColorPicker("LineC4", {
            Default = tbl7.Gradients.Color4,
            Title = "Line Color 4",
            Callback = function(color4)
                tbl7.Gradients.Color4 = color4
            end,
        })

        Config:AddLabel("Line Color 5"):AddColorPicker("LineC5", {
            Default = tbl7.Gradients.Color5,
            Title = "Line Color 5",
            Callback = function(color5)
                tbl7.Gradients.Color5 = color5
            end,
        })

        Config:AddLabel("Line Color 6"):AddColorPicker("LineC6", {
            Default = tbl7.Gradients.Color6,
            Title = "Line Color 6",
            Callback = function(color6)
                tbl7.Gradients.Color6 = color6
            end,
        })

        Config:AddLabel("Line Color 7"):AddColorPicker("LineC7", {
            Default = tbl7.Gradients.Color7,
            Title = "Line Color 7",
            Callback = function(color7)
                tbl7.Gradients.Color7 = color7
            end,
        })

        Config:AddLabel("Line Color 8"):AddColorPicker("LineC8", {
            Default = tbl7.Gradients.Color8,
            Title = "Line Color 8",
            Callback = function(color8)
                tbl7.Gradients.Color8 = color8
            end,
        })

        Config:AddLabel("Dot Color"):AddColorPicker("Dot Color", {
            Default = tbl7.Gradients.DotColor,
            Title = "Dot Color",
            Callback = function(dotColor)
                tbl7.Gradients.DotColor = dotColor
            end,
        })
    end

    do
        local v20 = tbl15.Misc:AddRightGroupbox("Sound Spam", "volume-2")

        v20:AddDropdown("SoundsToSpam", {
            Values = {
                "Hello",
                "Hi",
                "Hey",
                "Oi",
                "Yo",
                "Heyo",
                "Ayo",
                "UwU",
                "OwO",
                "🙂",
                "😄",
                "Hooray",
                "Yay",
                "Weee",
                ":]",
                "<:",
                ":>",
                "Fun",
                "Mountain",
                "Yodel",
                "Yodeling",
                "Sing",
                "Oof",
                "Ouch",
                "Dead",
                "Ded",
                "Kill",
                "D:",
                "Ow",
                "D,:",
                "Oops",
                "Oop",
                "😦",
                "Cry",
                "Crying",
                "Weep",
                "Weeping",
                ":[",
                ";-;",
                "😢",
                "Hmm",
                "What?",
                "?",
                "Uhh",
                "Huh",
                "Ree",
                "Lol",
                "XD",
                "Haha",
                "imao",
                "Ha",
                ">:)",
                ">:D",
                "Tehe",
                "Hehe",
                "Fling",
                "Flung",
                "Kick",
                "Punch",
                "Fight",
                "Karate",
                "Hit",
                "Aaa",
                "Ahh",
                "Monke",
                "Banana",
                "Monkey",
                "Ooo",
                "Ooh",
                "Spooky",
                "Ghost",
                "Spooked",
                "Spook",
                "Spooks",
                "Grr",
                "Growl",
                "Growling",
                "Growled",
                "Mad",
                "Annoy",
                "Annoying",
                "Annoyed",
                "Ew",
                "Poo",
                "Stinky",
                "Gross",
                "Disgusting",
                "Stench",
                "Om",
                "Nom",
                "Eat",
                "Eating",
                "Ate",
                "Yum",
                "Yummy",
                "1",
                "One",
                "2",
                "Two",
                "3",
                "Three",
                "4",
                "Four",
                "5",
                "Five",
                "Shh",
                "Shush",
                "Hush",
                "Quiet",
                "Silence",
                "Dad",
                "Daddy",
                "Dada",
                "Papa",
                "Father",
                "Mama",
                "Mom",
                "Mum",
                "Mommy",
                "Mother",
                "Gun",
                "Pistol",
                "Shoot",
                "Pew",
                "Shot",
                "Bullet",
                "Grab",
                "Grabbed",
                "Grabbing",
                "Hold",
                "Drink",
                "Drinks",
                "Drinking",
                "Drank",
                "Slurp",
                "Lick",
                "Soda",
                "Burp",
                "Belch",
                "Yeehaw",
                "Bird",
                "Birdy",
                "Birdie",
                "Birds",
                "Birb",
                "Chicken",
                "Fly",
                "Flying",
                "Flew",
                "Cough",
                "Sneeze",
                "Ahem",
            },
            Default = nil,
            ExcludeLocalPlayer = true,
            Multi = true,
            AllowNull = true,
            Searchable = true,
            Text = "Sounds to spam",
            Callback = function(sounds)
                tbl7.Sounds = sounds
            end,
        })

        v20:AddDivider()

        v20:AddSlider("SoundSpamS", {
            Text = "Delay",
            Default = 0.1,
            Min = 0,
            Max = 2,
            Rounding = 2,
            Compact = true,
            Callback = function(soundsExternalDelay)
                tbl9.SoundsExternalDelay = soundsExternalDelay
            end,
        })

        v20:AddToggle("SoundSpamT", {
            Text = "Sound Spam",
            Default = false,
            Callback = function(arg)
                tbl12.SetRuntimeToggle("SoundSpam", arg)
            end,
        })
    end

    do
        local Auto = tbl15.Misc:AddLeftGroupbox("Auto", "bot")

        Auto:AddToggle("autohouse", {
            Text = "Auto-House Teleport",
            Default = false,
            Tooltip = "Teleports you to the house you own at a small amount of time left",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AutoHouse", arg)
            end,
        })

        Auto:AddToggle("AutoSlotsT", {
            Text = "Auto-Slots",
            Default = false,
            Tooltip = "Makes you claim the casino automatically",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AutoSlot", arg)
            end,
        })
    end

    do
        local Plots = tbl15.Misc:AddLeftGroupbox("Plots", "table")

        Plots:AddDropdown("SelectedPlotDropdown", {
            Values = { "Green House", "Yellow House", "Purple House", "Blue House", "Chinese House" },
            Text = "Select Plot",
            Default = nil,
            AllowNull = true,
            Callback = function(arg)
                tbl9.SelectedPlot = ({
                    ["Green House"] = "Plot1",
                    ["Yellow House"] = "Plot2",
                    ["Purple House"] = "Plot3",
                    ["Blue House"] = "Plot4",
                    ["Chinese House"] = "Plot5",
                })[arg]
            end,
        })

        Plots:AddToggle("AutoClaimPlot", {
            Text = "Auto-Claim Plot",
            Default = false,
            Tooltip = "Automatically claims the plot you select if possible",
            Callback = function(autoClaimPlot)
                tbl8.AutoClaimPlot = autoClaimPlot

                task.spawn(function()
                    while tbl8.AutoClaimPlot and task.wait(0.1) do
                        if tbl9.SelectedPlot then
                            tbl12.ClaimPlot(tbl9.SelectedPlot)
                        end
                    end
                end)
            end,
        })

        Plots:AddButton({
            Text = "Break Plot Area",
            Tooltip = "Breaks the plot's area, making the game think that the players inside the plot are outside",
            Callback = function()
                tbl12.BreakPlot(workspace.Plots:FindFirstChild(tbl9.SelectedPlot))
            end,
        })

        Plots:AddButton({
            Text = "Fix Plot Area",
            Tooltip = "Fixes the plot area that was broken by using the button above",
            Callback = function()
                local v20 = tbl7.BrokenPlots[tbl9.SelectedPlot]

                if v20 then
                    tbl12.DestroyToy(v20)
                end
            end,
        })

        Plots:AddButton({
            Text = "Fling All Toys in Plot",
            Tooltip = "Flings all toys in the selected plot if possible",
            Callback = function()
                tbl12.DestroyPlot(tbl9.SelectedPlot)
            end,
        })
    end

    tbl15.Misc:AddLeftGroupbox("Cheaters", "drama"):AddButton({
        Text = "Find Cheaters",
        Func = function()
            local tbl16 = {}

            for _, v20 in tbl7.PlayerList, nil, nil do
                if v20 ~= localPlayer and not tbl12.IsScriptUser(v20) and not tbl7.ImmunePlayers[v20] then
                    local v21, v22, v23 = tbl12.Char(v20)
                    local fn21, ragdollTouchedHitbox, firePlayerPart, v24, v25

                    if v23 then
                        local seatPart = v23.SeatPart

                        if seatPart then
                            local seatWeld = seatPart:FindFirstChild("SeatWeld")

                            if not seatWeld or not seatWeld.Enabled then
                                tbl16[v20] = "Has Gucci"
                            elseif v22 then
                                fn21 = function(arg)
                                    if not arg or not arg.Parent then
                                        return
                                    end

                                    for _, v26 in arg:GetConnectedParts() do
                                        if v26.Name == "StickyPart" then
                                            return true
                                        end
                                    end
                                end

                                ragdollTouchedHitbox = v22:FindFirstChild("RagdollTouchedHitbox")
                                firePlayerPart = v22:FindFirstChild("FirePlayerPart")
                                v24 = fn21(v22) or fn21(ragdollTouchedHitbox)
                                v25 = v24 or fn21(firePlayerPart)

                                if v25 then
                                    tbl16[v20] = "Shuriken in HRP"
                                end
                            end
                        elseif v22 then
                            fn21 = function(arg)
                                if not arg or not arg.Parent then
                                    return
                                end

                                for _, v26 in arg:GetConnectedParts() do
                                    if v26.Name == "StickyPart" then
                                        return true
                                    end
                                end
                            end

                            ragdollTouchedHitbox = v22:FindFirstChild("RagdollTouchedHitbox")
                            firePlayerPart = v22:FindFirstChild("FirePlayerPart")
                            v24 = fn21(v22) or fn21(ragdollTouchedHitbox)
                            v25 = v24 or fn21(firePlayerPart)

                            if v25 then
                                tbl16[v20] = "Shuriken in HRP"
                            end
                        end
                    elseif v22 then
                        fn21 = function(arg)
                            if not arg or not arg.Parent then
                                return
                            end

                            for _, v26 in arg:GetConnectedParts() do
                                if v26.Name == "StickyPart" then
                                    return true
                                end
                            end
                        end

                        ragdollTouchedHitbox = v22:FindFirstChild("RagdollTouchedHitbox")
                        firePlayerPart = v22:FindFirstChild("FirePlayerPart")
                        v24 = fn21(v22) or fn21(ragdollTouchedHitbox)
                        v25 = v24 or fn21(firePlayerPart)

                        if v25 then
                            tbl16[v20] = "Shuriken in HRP"
                        end
                    end
                end
            end

            if not next(tbl16) then
                return fn18("Cheaters not found!")
            end
            local str5 = "Cheaters Found\n\n"

            for k, v20 in pairs(tbl16) do
                str5 ..= ("[%*]\n%*\n\n"):format(tbl12.FormatPlayer(k), v20)
            end

            fn18(str5:sub(1, -3))
        end,
    })

    do
        local RunService = game:GetService("RunService")
        local PlayersService = game:GetService("Players")

        local Crash = tbl15.Misc:AddLeftGroupbox("Crash", "zap")

        local DataEvents = ReplicatedStorage:FindFirstChild("DataEvents")
        local UpdateTexturesChoice = DataEvents and DataEvents:FindFirstChild("UpdateTexturesChoice")
        local DataRemoteEvent = DataEvents and DataEvents:FindFirstChild("DataRemoteEvent")

        local BigPayload = string.rep("A", 5_000_000)

        local function FlingEverything()
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and not obj.Anchored then
                    pcall(function()
                        obj:SetNetworkOwner(localPlayer)
                        obj.AssemblyLinearVelocity = Vector3.new(
                            math.random(-1e6, 1e6),
                            math.random(-1e6, 1e6),
                            math.random(-1e6, 1e6)
                        )
                        obj.AssemblyAngularVelocity = Vector3.new(
                            math.random(-1e5, 1e5),
                            math.random(-1e5, 1e5),
                            math.random(-1e5, 1e5)
                        )
                    end)
                end
            end

            for _, plr in ipairs(PlayersService:GetPlayers()) do
                local char = plr.Character
                if char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        pcall(function()
                            hrp:SetNetworkOwner(localPlayer)
                            hrp.AssemblyLinearVelocity = Vector3.new(
                                math.random(-2e6, 2e6),
                                math.random(-2e6, 2e6),
                                math.random(-2e6, 2e6)
                            )
                            hrp.AssemblyAngularVelocity = Vector3.new(
                                math.random(-5e5, 5e5),
                                math.random(-5e5, 5e5),
                                math.random(-5e5, 5e5)
                            )
                        end)
                    end
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        pcall(function()
                            hum:ChangeState(Enum.HumanoidStateType.Freefall)
                            hum.PlatformStand = true
                        end)
                    end
                end
            end
        end

        local function RemoteSpam()
            if UpdateTexturesChoice then
                for _ = 1, 3 do
                    pcall(function()
                        UpdateTexturesChoice:FireServer(BigPayload)
                    end)
                end
            end
            if DataRemoteEvent then
                for _ = 1, 1_000_000 do
                    pcall(function()
                        DataRemoteEvent:FireServer()
                    end)
                end
            end
        end

        local Crashing = false
        local function CrashServer()
            if Crashing then
                return
            end
            Crashing = true

            local FlingConn
            FlingConn = RunService.Heartbeat:Connect(FlingEverything)

            task.spawn(RemoteSpam)

            task.delay(30, function()
                if FlingConn then
                    FlingConn:Disconnect()
                end
                Crashing = false
            end)
        end

        Crash:AddButton({
            Text = "Crash",
            Tooltip = "Flings every unanchored part and player while spamming remotes for 30 seconds",
            Callback = function()
                CrashServer()
            end,
        })
    end

    do
        local Whitelist = tbl15.Lists:AddLeftGroupbox("Whitelist", "shield-check")
        local v20 = tbl12.CreatePlayerDropdown(Whitelist, "Whitelist", tbl7.Whitelisted)

        local tbl16 = {}
        local friendStatusChanged = nil

        pcall(function()
            friendStatusChanged = localPlayer.FriendStatusChanged
        end)

        local function fn21(arg, arg2)
            if flag11 or not tbl8.AutoWhitelistFriends or arg == localPlayer or arg.Parent ~= Players or tbl12.IsProtectedPlayer(arg) then
                return
            end
            local flag12 = v20.Value[arg] == true

            if arg2 then
                if flag12 then
                    return
                end
                tbl16[arg.UserId] = true
            else
                if not tbl16[arg.UserId] then
                    return
                end
                tbl16[arg.UserId] = nil
                if not flag12 then
                    return
                end
            end

            local tbl17 = {}

            for k, v21 in v20.Value, nil, nil do
                if k ~= arg then
                    tbl17[k] = v21
                end
            end

            if arg2 then
                tbl17[arg] = true
            end

            v20:SetValue(tbl17)
        end

        local function fn22(arg)
            if arg == localPlayer or arg.Parent ~= Players or not tbl8.AutoWhitelistFriends then
                return
            end
            local ok, result = pcall(localPlayer.IsFriendsWith, localPlayer, arg.UserId)

            if ok then
                fn21(arg, result)
            end
        end

        Whitelist:AddDivider("Settings")

        Whitelist:AddToggle("AutoWhitelistFriends", {
            Text = "Auto Whitelist Friends",
            Default = false,
            Tooltip = "Adds your friends to the whitelist",
            Callback = function(autoWhitelistFriends)
                if tbl8.AutoWhitelistFriends == autoWhitelistFriends then
                    return
                end
                tbl8.AutoWhitelistFriends = autoWhitelistFriends
                tbl12.SetRuntimeConnection("AutoWhitelistFriends", Players.PlayerAdded, autoWhitelistFriends, fn22)

                if friendStatusChanged then
                    pcall(tbl12.SetRuntimeConnection, "AutoWhitelistStatus", friendStatusChanged, autoWhitelistFriends, function(arg, arg2)
                        if arg2 == Enum.FriendStatus.Friend or arg2 == Enum.FriendStatus.NotFriend then
                            fn21(arg, arg2 == Enum.FriendStatus.Friend)
                        end
                    end)
                end

                if not autoWhitelistFriends then
                    return
                end

                task.spawn(function()
                    for _, v21 in Players:GetPlayers() do
                        if flag11 or not tbl8.AutoWhitelistFriends then
                            return
                        end
                        fn22(v21)
                    end
                end)
            end,
        })

        Whitelist:AddToggle("WhitelistToggle", {
            Text = "Toggle Whitelist",
            Default = false,
            Tooltip = "Prevents server-wide features from affecting people in the list above",
            Callback = function(whitelistedBypass)
                tbl8.WhitelistedBypass = whitelistedBypass
            end,
        })
    end

    toggles.WhitelistToggle:SetValue(true)
    toggles.AutoWhitelistFriends:SetValue(true)

    do
        local Immunity = tbl15.Lists:AddRightGroupbox("Immunity", "shield-user")
        local immunityDropdown = tbl12.CreatePlayerDropdown(Immunity, "Immunity", tbl7.ImmunePlayers)

        Immunity:AddDivider("Modes")

        Immunity:AddToggle("ImmunityAGToggle", {
            Text = "Give Anti-Grab",
            Default = false,
            Tooltip = "Makes sure that selected players will not get grabbed",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("ImmunityAntiGrab", arg)
                tbl12.WakeRuntimeGate("ImmunityPosition")
            end,
        })

        Immunity:AddToggle("ImmunityAKToggle", {
            Text = "Give Anti-Kick",
            Default = false,
            Tooltip = "Makes sure that selected players will not get kicked",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("ImmunityAntiKick", arg)
            end,
        })

        Immunity:AddToggle("ImmunityAEToggle", {
            Text = "Give Anti-Explosion",
            Default = false,
            Tooltip = "Restores selected players if an explosion moves them",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("ImmunityAntiExplosion", arg)
                tbl12.WakeRuntimeGate("ImmunityPosition")
            end,
        })
    end

    do
        local Menu = tbl15.Settings:AddLeftGroupbox("Menu", "wrench")
        Menu:AddDivider("Mouse")

        Menu:AddToggle("UnlockMouse", {
            Text = "Unlock Mouse",
            Default = false,
            Callback = function(modal)
                textButton.Modal = modal
                UserInputService.MouseIconEnabled = modal
            end,
        })

        Menu:AddToggle("MouseLockT", {
            Default = false,
            Text = "Mouse-Lock",
            Callback = function(arg)
                local shiftLockKey = tbl9.ShiftLockKey
                local playerModule = localPlayer.PlayerScripts:FindFirstChild("PlayerModule")
                if not playerModule then
                    return
                end
                local cameraModule = playerModule:FindFirstChild("CameraModule")
                if not cameraModule then
                    return
                end
                local mouseLockController = cameraModule:FindFirstChild("MouseLockController")
                if not mouseLockController then
                    return
                end
                local boundKeys = mouseLockController:FindFirstChild("BoundKeys")

                if not boundKeys then
                    boundKeys = Instance.new("StringValue")
                    boundKeys.Name = "BoundKeys"
                    boundKeys.Parent = mouseLockController
                end

                local value

                if arg then
                    value = shiftLockKey
                else
                    value = ""
                end

                boundKeys.Value = value
            end,
        })
    end

    do
        local Network = tbl15.Settings:AddRightGroupbox("Network", "radio-tower")

        Network:AddToggle("PositionPrediction", {
            Text = "Position Prediction",
            Default = false,
            Tooltip = "Predicts the next server position of the target before teleporting to them and trying to grab them. This can cause issues if target's movement sequence isn't linear",
            Callback = function(positionPrediction)
                tbl8.PositionPrediction = positionPrediction
            end,
        })

        Network:AddToggle("DirectGrab", {
            Text = "Direct Grab CFrame",
            Default = false,
            Tooltip = "Changes the position of the second argument to use direct part position instead of your head's LookAt CFrame. This can either help or just reduce your grab distance",
            Callback = function(directGrab)
                tbl8.DirectGrab = directGrab
            end,
        })
    end

    do
        local Display = tbl15.Settings:AddLeftGroupbox("Display", "monitor")
        Display:AddDivider("Cursor")

        Display:AddToggle("ShowCustomCursor", {
            Text = "Custom Cursor",
            Default = true,
            Callback = function(showCustomCursor)
                lib.ShowCustomCursor = showCustomCursor
            end,
        }):AddColorPicker("CursorIconColor", {
            Default = tbl9.CursorIconColor,
            Title = "Cursor Color",
            Callback = tbl12.SetCursorIconColor,
        })

        Display:AddInput("CursorImage", {
            Text = "Image Link/ID",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl12.ResolveAssetInput(arg, "CursorIcon", "image", function(cursorIcon)
                    tbl9.CursorIcon = cursorIcon

                    if cursorIcon then
                        lib:ChangeCursorIcon(cursorIcon)
                        lib:ChangeCursorIconSize(UDim2.fromOffset(tbl9.CursorIconSize, tbl9.CursorIconSize))
                    else
                        lib:ResetCursorIcon()
                    end
                end)
            end,
        })

        Display:AddSlider("CursorIconSize", {
            Text = "Custom Cursor Size",
            Default = tbl9.CursorIconSize,
            Min = 8,
            Max = 64,
            Rounding = 0,
            Suffix = " px",
            Compact = true,
            Callback = function(cursorIconSize)
                tbl9.CursorIconSize = cursorIconSize
                lib:ChangeCursorIconSize(UDim2.fromOffset(cursorIconSize, cursorIconSize))
            end,
        })

        Display:AddButton({
            Text = "Reset to Default",
            Func = function()
                options.CursorImage:SetValue("")
                options.CursorIconSize:SetValue(20)
                options.CursorIconColor:SetValue(Color3.new(1, 1, 1))
                lib:ResetCursorIcon()
            end,
        })

        Display:AddDivider("Scale")

        Display:AddDropdown("DPIDropdown", {
            Values = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" },
            Default = "100%",
            Text = "UI Scale",
            Callback = function(arg)
                local str5 = arg:gsub("%%", "")
                local num = tonumber(str5)
                lib:SetDPIScale(num)
            end,
        })

        Display:AddSlider("UICornerSlider", {
            Text = "Corner Radius",
            Default = lib.CornerRadius,
            Min = 0,
            Max = 20,
            Rounding = 0,
            Callback = function(arg)
                v19:SetCornerRadius(arg)
            end,
        })
    end

    do
        local Notifications = tbl15.Settings:AddRightGroupbox("Notifications", "bell-ring")

        local tbl16 = {
            Default = 97643101798871,
            Pop = 124815381429574,
            ["Bubble Pop"] = 106994752352532,
            Steam = 18317665126,
            Loaded = 71450094482101,
        }

        Notifications:AddToggle("NotificationMaster", {
            Text = "Master Switch",
            Default = true,
            Tooltip = "Enables or disables every Eternium notification",
            Callback = function(enabled)
                tbl7.NotificationSettings.Enabled = enabled
            end,
        })

        Notifications:AddDropdown("NotificationReceivers", {
            Text = "Event Notifications",
            Values = { "Kicked Player", "Player Left", "Player Rejoined" },
            Default = { "Kicked Player", "Player Left", "Player Rejoined" },
            Multi = true,
            AllowNull = true,
            Callback = function(arg)
                for k in pairs(tbl7.NotificationSettings.Events) do
                    tbl7.NotificationSettings.Events[k] = arg[k] == true
                end
            end,
        })

        Notifications:AddDivider("Appearance")

        Notifications:AddDropdown("NotifDropdown", {
            Text = "Presets",
            Values = { "Default", "Pop", "Steam", "Bubble Pop", "Loaded" },
            Default = "Default",
            Multi = false,
            Callback = function(arg)
                if tbl16[arg] then
                    options.CustomNotificationSound:SetValue(tbl16[arg])
                    fn18("Successfully set sound!")
                end
            end,
        })

        Notifications:AddInput("CustomNotificationSound", {
            Text = "Sound ID/MP3 Link",
            Placeholder = "Roblox sound ID or direct .mp3 link",
            Default = "97643101798871",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl9.CustomNotificationSound = tostring(arg or "")

                tbl12.ResolveAssetInput(tbl9.CustomNotificationSound, "NotificationSound", "sound", function(arg2, arg3)
                    n34 = arg2 or 97643101798871

                    if arg3 then
                        fn18("Successfully loaded notification MP3!")
                    end
                end, 97643101798871, true)
            end,
        })

        Notifications:AddDropdown("NotificationSide", {
            Values = { "Left", "Right" },
            Default = "Right",
            Text = "Notification Side",
            Callback = function(arg)
                lib:SetNotifySide(arg)
            end,
        })

        Notifications:AddSlider("NotifVolumeSlider", {
            Text = "Volume",
            Default = n35,
            Min = 0,
            Max = 10,
            Rounding = 1,
            Callback = function(arg)
                n35 = arg
            end,
        })

        Notifications:AddButton({
            Text = "Test Notification",
            Func = function()
                fn18("This is how your notifications currently look.", "Notification Test", nil, nil, true)
            end,
        })

        Notifications:AddDivider("Event Messages")

        Notifications:AddLabel({
            Text = [[Variables are replaced automatically:
Kicked: %kickedPlayer%
Left: %leftPlayer%, %listCount%
Rejoined: %rejoinedPlayer%, %listCount%]],
            DoesWrap = true,
        })

        Notifications:AddInput("KickedPlayerNotification", {
            Text = "Kicked Player Message",
            Default = tbl7.NotificationSettings.Templates["Kicked Player"],
            ClearTextOnFocus = false,
            AllowEmpty = false,
            EmptyReset = "%kickedPlayer% has been kicked.",
            Callback = function(arg)
                tbl7.NotificationSettings.Templates["Kicked Player"] = tostring(arg)
            end,
        })

        Notifications:AddInput("LeftPlayerNotification", {
            Text = "Player Left Message",
            Default = tbl7.NotificationSettings.Templates["Player Left"],
            ClearTextOnFocus = false,
            AllowEmpty = false,
            EmptyReset = "%leftPlayer% left and was removed from %listCount% list(s).",
            Callback = function(arg)
                tbl7.NotificationSettings.Templates["Player Left"] = tostring(arg)
            end,
        })

        Notifications:AddInput("RejoinedPlayerNotification", {
            Text = "Player Rejoined Message",
            Default = tbl7.NotificationSettings.Templates["Player Rejoined"],
            ClearTextOnFocus = false,
            AllowEmpty = false,
            EmptyReset = "%rejoinedPlayer% rejoined and was restored to %listCount% list(s).",
            Callback = function(arg)
                tbl7.NotificationSettings.Templates["Player Rejoined"] = tostring(arg)
            end,
        })
    end

    do
        local function fn21(arg)
            if typeof(arg) ~= "UDim2" then
                return
            end
            return { arg.X.Scale, arg.X.Offset, arg.Y.Scale, arg.Y.Offset }
        end

        local function fn22(arg)
            if typeof(arg) ~= "table" then
                return
            end

            for i = 1, 4 do
                if typeof(arg[i]) ~= "number" then
                    return
                end
            end

            return UDim2.new(arg[1], arg[2], arg[3], arg[4])
        end

        local function fn23(arg)
            local viewportSize = currentCamera.ViewportSize
            local n36 = arg.AbsolutePosition + arg.AbsoluteSize / 2
            local tbl16 = {}
            local n37 = n36.X / math.max(viewportSize.X, 1)
            local n38 = n36.Y / math.max(viewportSize.Y, 1)
            tbl16[1] = n37
            tbl16[2] = n38
            return tbl16
        end

        local function fn24(arg, arg2, position)
            if not arg or not arg.Parent then
                return
            end

            if position then
                arg.Position = position
            end

            local viewportSize = currentCamera.ViewportSize
            local absoluteSize = arg.AbsoluteSize
            local x = arg.AbsolutePosition.X
            local y = arg.AbsolutePosition.Y

            if typeof(arg2) == "table" and typeof(arg2[1]) == "number" and typeof(arg2[2]) == "number" then
                x = arg2[1] * viewportSize.X - absoluteSize.X / 2
                y = arg2[2] * viewportSize.Y - absoluteSize.Y / 2
            end

            local n36 = math.clamp(x, 6, math.max(6, viewportSize.X - absoluteSize.X - 6))
            local n37 = math.clamp(y, 6, math.max(6, viewportSize.Y - absoluteSize.Y - 6))
            local absolutePosition

            if arg.Parent:IsA("GuiObject") then
                absolutePosition = arg.Parent.AbsolutePosition
            else
                absolutePosition = Vector2.zero
            end

            arg.Position = UDim2.fromOffset(math.round(n36 - absolutePosition.X + arg.AnchorPoint.X * absoluteSize.X), math.round(n37 - absolutePosition.Y + arg.AnchorPoint.Y * absoluteSize.Y))
        end

        local function fn25(arg, arg2)
            if not arg or not arg.Parent or not arg2 then
                return
            end
            local viewportSize = currentCamera.ViewportSize
            local absoluteSize

            if arg.Parent:IsA("GuiObject") then
                absoluteSize = arg.Parent.AbsoluteSize
            else
                absoluteSize = viewportSize
            end

            local uiScale = arg:FindFirstChildOfClass("UIScale")
            uiScale = uiScale and uiScale.Scale or 1
            local n36 = (absoluteSize.Y * arg2.Y.Scale + arg2.Y.Offset) * uiScale
            local n37 = math.min(1, (viewportSize.X - 12) / math.max((absoluteSize.X * arg2.X.Scale + arg2.X.Offset) * uiScale, 1), (viewportSize.Y - 12) / math.max(n36, 1))
            local n38 = arg2.Y.Scale * n37
            local round = math.round
            local n39 = arg2.Y.Offset * n37
            arg.Size = UDim2.new(arg2.X.Scale * n37, math.round(arg2.X.Offset * n37), n38, round(n39))
        end

        local function fn26()
            local mainFrame = v19.MainFrame
            local sidebarWidth = v19:GetSidebarWidth()

            local tbl16 = {
                Position = mainFrame and fn21(mainFrame.Position),
                ScreenPosition = mainFrame and fn23(mainFrame),
                Size = mainFrame and fn21(mainFrame.Size),
                SidebarWidth = sidebarWidth,
                SidebarScale = sidebarWidth / math.max(mainFrame.Size.X.Offset, 1),
                MobileButtons = {},
            }

            for k, v20 in tbl7.ActiveDraggableButtons, nil, nil do
                if v20 and v20.Button and v20.Button.Parent then
                    tbl16.MobileButtons[k] = { Position = fn21(v20.Button.Position), ScreenPosition = fn23(v20.Button) }
                end
            end

            return tbl16
        end

        local function fn27(arg, mode)
            if typeof(arg) ~= "table" then
                return
            end

            if mode ~= "buttons" then
                local mainFrame = v19.MainFrame
                local v20 = fn22(arg.Size)
                local v21 = fn22(arg.Position)
                fn25(mainFrame, v20)
                fn24(mainFrame, arg.ScreenPosition, v21)
                local n36

                if typeof(arg.SidebarScale) == "number" then
                    n36 = mainFrame.Size.X.Offset * arg.SidebarScale
                else
                    n36 = arg.SidebarWidth
                end

                if typeof(n36) == "number" then
                    v19:SetSidebarWidth(n36)
                end
            end

            if mode == "window" then
                if typeof(arg.MobileButtons) == "table" then
                    for k, v23 in arg.MobileButtons do
                        local active = tbl7.ActiveDraggableButtons[k]

                        if typeof(v23) == "table" and active and active.Button then
                            fn24(active.Button, v23.ScreenPosition, fn22(v23.Position))
                        end
                    end
                end

                return
            end

            local tbl16 = {}

            for k in tbl7.ActiveDraggableButtons, nil, nil do
                table.insert(tbl16, k)
            end

            for _, v23 in tbl16, nil, nil do
                tbl12.RemoveMobileButton(v23)
            end

            if typeof(arg.MobileButtons) ~= "table" then
                return
            end

            for k, v23 in arg.MobileButtons, nil, nil do
                if typeof(v23) == "table" then
                    local v24 = tbl12.AddMobileButton(k, fn22(v23.Position or v23))

                    if v24 then
                        fn24(v24.Button, v23.ScreenPosition)
                    end
                end
            end
        end

        local autoLayout = type(writefile) == "function"
            and type(readfile) == "function"
            and type(isfile) == "function"
            and type(isfolder) == "function"
            and type(makefolder) == "function"

        lib2:SetLibrary(lib)
        lib3:SetLibrary(lib)
        lib3.AutoLayout = autoLayout
        local saveJSON = lib3.SaveJSON
        local loadJSON = lib3.LoadJSON

        lib3.SaveJSON = function(arg, arg2)
            local v20, v21, v22 = saveJSON(arg, arg2)
            if not v21 then
                return v20, v21, v22
            end
            local ok, result = pcall(HttpService.JSONDecode, HttpService, v20)
            if not ok or typeof(result) ~= "table" then
                return v20, v21, v22
            end
            result.EterniumUI = fn26()
            local ok2, result2 = pcall(HttpService.JSONEncode, HttpService, result)
            if ok2 then
                return result2, true
            end
            return v20, v21, v22
        end

        lib3.LoadJSON = function(arg, arg2)
            local ok, result = pcall(HttpService.JSONDecode, HttpService, arg2)
            local v20, v21 = loadJSON(arg, arg2)

            if v20 and ok and typeof(result) == "table" and typeof(result.EterniumUI) == "table" then
                task.defer(fn27, result.EterniumUI, autoLayout and "buttons" or nil)
            end

            return v20, v21
        end

        if autoLayout and compat.IsSupported("Layout Persistence") then
            local layoutFolder = "eternium/ftap"
            local layoutPath = layoutFolder .. "/layout.json"
            local running = true

            local function captureLayout()
                local data = fn26()
                local keybindFrame = lib.KeybindFrame

                if keybindFrame and keybindFrame.Parent then
                    data.KeybindPosition = fn21(keybindFrame.Position)
                    data.KeybindScreenPosition = fn23(keybindFrame)
                end

                return data
            end

            local function applyLayout(data)
                fn27(data, "window")

                local keybindFrame = lib.KeybindFrame

                if keybindFrame and keybindFrame.Parent and typeof(data.KeybindScreenPosition) == "table" then
                    fn24(keybindFrame, data.KeybindScreenPosition, fn22(data.KeybindPosition))
                end
            end

            local function readLayout()
                local exists, found = pcall(isfile, layoutPath)

                if not (exists and found) then
                    return nil
                end

                local readOk, content = pcall(readfile, layoutPath)

                if not (readOk and typeof(content) == "string") then
                    return nil
                end

                local decodeOk, data = pcall(HttpService.JSONDecode, HttpService, content)

                if decodeOk and typeof(data) == "table" then
                    return data
                end

                return nil
            end

            local function stable(value)
                if type(value) == "table" then
                    local keys = {}

                    for key in value do
                        keys[#keys + 1] = key
                    end

                    table.sort(keys, function(a, b)
                        return tostring(a) < tostring(b)
                    end)

                    local parts = {}

                    for _, key in keys do
                        parts[#parts + 1] = tostring(key) .. "=" .. stable(value[key])
                    end

                    return "{" .. table.concat(parts, ",") .. "}"
                end

                if type(value) == "number" then
                    return string.format("%.3f", value)
                end

                return tostring(value)
            end

            local function ensureFolders()
                if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
                    return
                end

                for _, path in { "Eternium", layoutFolder } do
                    local ok, exists = pcall(isfolder, path)

                    if ok and not exists then
                        pcall(makefolder, path)
                    end
                end
            end

            lib:OnUnload(function()
                running = false
            end)

            task.spawn(function()
                task.wait(2)

                local saved = readLayout()

                if saved then
                    pcall(applyLayout, saved)
                    task.wait(0.5)
                end

                local startOk, startData = pcall(captureLayout)
                local lastSignature = startOk and stable(startData) or ""
                local pendingSignature

                while running do
                    task.wait(0.5)

                    local ok, data = pcall(captureLayout)

                    if ok and typeof(data) == "table" then
                        local signature = stable(data)

                        if signature == lastSignature then
                            pendingSignature = nil
                        elseif signature ~= pendingSignature then
                            pendingSignature = signature
                        else
                            pendingSignature = nil

                            local encodeOk, encoded = pcall(HttpService.JSONEncode, HttpService, data)

                            if encodeOk then
                                ensureFolders()

                                if pcall(writefile, layoutPath, encoded) then
                                    lastSignature = signature
                                end
                            end
                        end
                    end
                end
            end)
        end
    end

    do
        local Support = tbl15.Settings:AddRightGroupbox("Executor Support", "cpu")

        Support:AddLabel("Executor: " .. compat.Executor, true)

        for _, feature in ipairs(compat.Features) do
            Support:AddLabel(compat.Describe(feature), true)
        end

        Support:AddButton({
            Text = "Copy Report",
            Tooltip = "Copies the executor support report to your clipboard",
            Disabled = not compat.IsSupported("Clipboard"),
            DisabledTooltip = "Your executor does not support setclipboard or toclipboard",
            Func = function()
                local copy = type(setclipboard) == "function" and setclipboard
                    or type(toclipboard) == "function" and toclipboard
                if type(copy) == "function" and pcall(copy, compat.Report()) then
                    fn18("Executor report copied to your clipboard")
                end
            end,
        })

        local warning = compat.Warning()

        if warning then
            task.delay(2, function()
                fn18(warning, "Executor Support", nil, 12, true)
            end)
        end
    end

    lib3:IgnoreThemeSettings()

    lib3:SetIgnoreIndexes({
        "WhitelistDropdown",
        "ObjectGroup",
        "GroupNoclip",
        "GroupHighlight",
        "GroupFill",
        "GroupOutline",
    })

    lib3:SetFolder("eternium/ftap")

    task.spawn(function()
        lib2:Start()
    end)

    task.defer(function()
        local function fn21(arg)
            if not arg.Value or arg.Value == "None" then
                return nil
            end
            local v20 = table.clone(arg.Modifiers or {})
            table.sort(v20)
            local str5 = ":" .. arg.Value
            return table.concat(v20, "+") .. str5
        end

        for _, v20 in options, nil, nil do
            if v20.Type == "KeyPicker" and v20.OnChanged then
                local changed = v20.Changed
                local v21 = fn21(v20)
                local tbl16 = {}
                local value = v20.Value
                local mode = v20.Mode
                local clone = table.clone
                local modifiers = v20.Modifiers or {}
                local v22 = table.pack(clone(modifiers))
                tbl16[1] = value
                tbl16[2] = mode

                do
                    local values = table.pack(table.unpack(v22, 1, v22.n))
                    table.move(values, 1, values.n, 3, tbl16)
                end

                local flag12 = false

                v20:OnChanged(function(...)
                    if changed then
                        changed(...)
                    end

                    tbl12.UpdateKeybindMenu()
                    local v23 = fn21(v20)
                    local v24 = tbl16
                    local tbl17 = {}
                    local value2 = v20.Value
                    local mode2 = v20.Mode
                    local clone2 = table.clone
                    local modifiers2 = v20.Modifiers or {}
                    local v25 = table.pack(clone2(modifiers2))
                    tbl17[1] = value2
                    tbl17[2] = mode2

                    do
                        local values = table.pack(table.unpack(v25, 1, v25.n))
                        table.move(values, 1, values.n, 3, tbl17)
                    end

                    tbl16 = tbl17
                    if v23 == v21 then
                        return
                    end
                    v21 = v23
                    if flag12 or not v23 or flag11 then
                        return
                    end
                    local tbl18 = {}

                    for k, v26 in options, nil, nil do
                        if v26 ~= v20 and v26.Type == "KeyPicker" and fn21(v26) == v23 then
                            table.insert(tbl18, v26.Text or k)
                        end
                    end

                    if #tbl18 > 0 then
                        table.sort(tbl18)

                        v19:AddDialog("KeybindConflict", {
                            Title = "Keybind already assigned",
                            Description = "This binding is also assigned to: " .. table.concat(tbl18, ", ") .. ". What would you like to do?",
                            OutsideClickDismiss = false,
                            FooterButtons = {
                                {
                                    Title = "Cancel",
                                    Order = 1,
                                    Variant = "Secondary",
                                    Callback = function()
                                        if flag11 or fn21(v20) ~= v23 then
                                            return
                                        end
                                        flag12 = true
                                        v20:SetValue(v24)
                                        flag12 = false
                                    end,
                                },
                                {
                                    Title = "Replace",
                                    Order = 2,
                                    Callback = function()
                                        if flag11 or fn21(v20) ~= v23 then
                                            return
                                        end

                                        for _, v26 in options, nil, nil do
                                            if v26 ~= v20 and v26.Type == "KeyPicker" and fn21(v26) == v23 then
                                                v26:SetValue({ "None", v26.Mode, {} })
                                            end
                                        end
                                    end,
                                },
                                { Title = "Keep Both", Order = 3, Variant = "Secondary" },
                            },
                        })
                    end
                end)
            end
        end

        for _, v20 in toggles, nil, nil do
            if v20 and v20.OnChanged then
                v20:OnChanged(tbl12.UpdateEnabledToggleCount)
            end
        end

        tbl12.UpdateKeybindMenu()
        tbl12.UpdateEnabledToggleCount()
    end)

    lib:OnUnload(function()
        local now2 = os.clock()
        flag11 = true
        pcall(tbl12.SetGucciAntiGrab, false)
        pcall(tbl12.CancelServerHop)
        pcall(tbl12.SetDesync, false)
        pcall(tbl12.SetLookFigures, false)
        pcall(tbl12.SetAntiShurikenLag, false)
        pcall(tbl12.SetBrokenPartHighlights, false)
        pcall(tbl12.ClearFling)
        pcall(tbl14.ClearGrabServer)
        pcall(tbl14.StopHold)

        pcall(function()
            tbl12.DestroyToy(v17:FindFirstChild("RSCMicrowave"))
        end)

        pcall(tbl12.CleanupAutoClicker)
        pcall(tbl12.SetCharacterHighlight, false)
        pcall(tbl12.SetBoostFPS, false)
        pcall(tbl12.SetChinaHat, false)
        pcall(tbl12.SetCustomCrosshair, false)
        pcall(tbl12.SetCameraNoclip, false)
        pcall(tbl12.ClearDestroyObjects)
        pcall(tbl12.ClearObjectGroups)
        pcall(tbl12.ClearAnchors)
        pcall(tbl12.ClearAuraVisuals)
        pcall(tbl12.ClearCoconutForms)
        pcall(tbl12.CleanupESP)
        pcall(tbl12.ClearMutedSounds)
        pcall(tbl12.WakeRuntimeGates)
        pcall(tbl12.DisconnectRuntimeConnections)
        pcall(tbl12.StopControlCharacter)
        pcall(tbl12.StopFly)
        pcall(tbl10.CancelAll)
        pcall(tbl13.ClearModels, true)
        pcall(tbl13.CleanupCandidates)

        if v18 then
            pcall(tbl12.DestroyToy, v18)
            v18 = nil
        end

        tbl12.ClearCustomAssets()

        pcall(function()
            RunService:UnbindFromRenderStep("RSCZoom")
        end)

        pcall(function()
            RunService:UnbindFromRenderStep("RSC-AR")
        end)

        for _, toggle in pairs(toggles) do
            if toggle and toggle.SetValue then
                pcall(function()
                    toggle:SetValue(toggle.Default or false)
                end)
            end
        end

        table.clear(tbl7.AutoClicker)
        table.clear(tbl7.AutoClickerTargetPoses)

        for k in pairs(tbl8) do
            tbl8[k] = false
        end

        for _, option in pairs(options) do
            if option.SetValue and option.Default ~= nil then
                pcall(function()
                    option:SetValue(option.Default)
                end)
            end
        end

        pcall(tbl12.RestoreWaterSettings)
        pcall(tbl12.RestoreSkySettings)

        if typeof(screenGui) == "Instance" then
            screenGui:Destroy()
        end

        if typeof(part2) == "Instance" then
            part2:Destroy()
        end

        if typeof(part3) == "Instance" then
            part3:Destroy()
        end

        getgenv().EterniumRunning = false
        pcall(function() workspace.FallenPartsDestroyHeight = getgenv().EterniumOriginalFallenHeight end)
    end)

    task.spawn(function()
        for _, v20 in lib.Tabs, nil, nil do
            for _, v21 in v20.Groupboxes, nil, nil do
                v21:Resize()
            end
        end
    end)

    do
        local tbl16 = {}

        table.insert(lib.Signals, Players.PlayerRemoving:Connect(function(player)
            if flag11 then
                return
            end

            if tbl9.SelectedACPoseCenter == player then
                tbl9.SelectedACPoseCenter = nil
            end

            local tbl17 = {}
            local flag12 = tbl7.SelectedPlayersAC[player] == true

            for _, playerDropdown in ipairs(tbl7.PlayerDropdowns) do
                if playerDropdown.Selected[player] then
                    playerDropdown.Selected[player] = nil
                    playerDropdown.Values[player] = nil
                    table.insert(tbl17, playerDropdown)
                end
            end

            if flag12 and tbl12.SyncACPoseTargets then
                task.defer(tbl12.SyncACPoseTargets)
            end

            if #tbl17 == 0 then
                return
            end
            tbl12.NotifyEvent("Player Left", { leftPlayer = tbl12.FormatPlayer(player), listCount = #tbl17 }, "Player Left")
            tbl16[player.UserId] = tbl17
        end))

        table.insert(lib.Signals, Players.PlayerAdded:Connect(function(player)
            local v20 = tbl16[player.UserId]
            if not v20 or flag11 or not getgenv().EterniumRunning then
                return
            end
            tbl16[player.UserId] = nil

            for _, v21 in ipairs(v20) do
                if not table.find(v21.Dropdown.Values, player) then
                    v21.Dropdown:AddValues({ player })
                end

                if v21.Multi == false then
                    v21.Dropdown:SetValue(player)
                    table.clear(v21.Values)
                    v21.Values[player] = true
                    table.clear(v21.Selected)
                    v21.Selected[player] = true
                else
                    local tbl17 = {}

                    for k, v22 in pairs(v21.Selected) do
                        tbl17[k] = v22
                    end

                    tbl17[player] = true
                    v21.Dropdown:SetValue(tbl17)
                    table.clear(v21.Values)

                    for k, v22 in pairs(tbl17) do
                        v21.Values[k] = v22
                    end

                    v21.Selected[player] = true
                end
            end

            tbl12.NotifyEvent("Player Rejoined", { rejoinedPlayer = tbl12.FormatPlayer(player), listCount = #v20 }, "Player Rejoined")
        end))
    end

    fn18("Script loaded in " .. math.round((tick() - getgenv().LoadTime) * 100) / 100 .. " seconds", "Eternium", 71450094482101)
    getgenv().LoadTime = nil

    return {}
end
