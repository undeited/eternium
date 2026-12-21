if EterniumWindow.Frame then
    EterniumWindow.Frame.Destroying:Connect(miscCleanup)
end

MainTab:AddSection({ Title = "Player" })
MainTab:AddSlider({ Title = "Walk Speed", Description = "Ground movement speed", Min = 4, Max = 150, Default = 16, Step = 1, Flag = "WalkSpeed", Callback = function(v)
    EterniumMovementSettings.WalkSpeed = v
    local h = getLocalHumanoid()
    if h then h.WalkSpeed = v end
end })
MainTab:AddSlider({ Title = "Jump Power", Description = "Jump height", Min = 10, Max = 200, Default = 50, Step = 5, Flag = "JumpPower", Callback = function(v)
    EterniumMovementSettings.JumpPower = v
    local h = getLocalHumanoid()
    if h then h.JumpPower = v; h.UseJumpPower = true end
end })
MainTab:AddToggle({ Title = "Infinite Jump", Description = "Jump again while airborne", Flag = "InfJump", Default = false, Callback = function(v) EterniumMiscSettings.InfJump = v end })
MainTab:AddToggle({ Title = "Anti-AFK", Description = "Block the idle kick", Flag = "AntiAFK", Default = true, Callback = function(v)
    EterniumMiscSettings.AntiAFK = v
    if EterniumState.afkConn then EterniumState.afkConn:Disconnect(); EterniumState.afkConn = nil end
    if v then
        local vu = game:GetService("VirtualUser")
        EterniumState.afkConn = LocalPlayer.Idled:Connect(function()
            vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            task.wait(1)
            vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        end)
    end
end })

CombatTab:AddSection({ Title = "Aimbot" })
CombatTab:AddDropdown({ Title = "Target Bone", Description = "Body part used by targeting features", Values = { "Head", "Torso" }, Default = "Head", Flag = "Bone", Callback = function(v) EterniumAimSettings.Bone = v end })
CombatTab:AddToggle({ Title = "FOV Circle", Description = "Draw the lock radius on screen", Flag = "FOVCircle", Default = false, Callback = function(v)
    EterniumAimSettings.FOVCircle = v
    if v then
        if not EterniumState.fovGui then
            EterniumState.fovGui = Instance.new("ScreenGui")
            EterniumState.fovGui.Name = "EterniumFOV"
            EterniumState.fovGui.ResetOnSpawn = false
            EterniumState.fovGui.IgnoreGuiInset = true
            pcall(function() EterniumState.fovGui.Parent = game:GetService("CoreGui") end)
            if not EterniumState.fovGui.Parent then EterniumState.fovGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
            local f = Instance.new("Frame")
            f.Name = "Circle"
            f.BackgroundTransparency = 1
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.Size = UDim2.new(0, EterniumAimSettings.FOVRadius * 2, 0, EterniumAimSettings.FOVRadius * 2)
            f.Position = UDim2.new(0.5, 0, 0.5, 0)
            f.Parent = EterniumState.fovGui
            local st = Instance.new("UIStroke")
            st.Thickness = 2
            st.Color = Color3.fromRGB(255, 255, 255)
            st.Transparency = 0.3
            st.Parent = f
            local co = Instance.new("UICorner")
            co.CornerRadius = UDim.new(1, 0)
            co.Parent = f
        end
        EterniumState.fovGui.Enabled = true
    else
        if EterniumState.fovGui then EterniumState.fovGui.Enabled = false end
    end
end })
CombatTab:AddSlider({ Title = "FOV Radius", Description = "Circle size in pixels", Min = 40, Max = 500, Default = 120, Step = 10, Flag = "FOVRadius", Callback = function(v)
    EterniumAimSettings.FOVRadius = v
    if EterniumState.fovGui then
        local f = EterniumState.fovGui:FindFirstChild("Circle")
        if f then f.Size = UDim2.new(0, v * 2, 0, v * 2) end
    end
end })

CombatTab:AddSection({ Title = "Trigger" })
CombatTab:AddToggle({ Title = "Trigger Bot", Description = "Fire when the crosshair is over the murderer", Flag = "Trigger", Default = false, Callback = function(v)
    EterniumAimSettings.Trigger = v
    if EterniumState.triggerConn then EterniumState.triggerConn:Disconnect(); EterniumState.triggerConn = nil end
    if v then
        local lastAttempt = 0
        local busy = false
        EterniumState.triggerConn = RunService.RenderStepped:Connect(function()
            if not EterniumAimSettings.Trigger or busy or not isLocalSheriff() then return end
            local murderer = getMurderer()
            local character = murderer and murderer.Character
            if not character or not isMurderer(murderer) then return end
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if not humanoid or humanoid.Health <= 0 then return end
            local part = targetPart(character)
            local root = getRootPart()
            local camera = workspace.CurrentCamera
            if not part or not root or not camera then return end
            if (root.Position - part.Position).Magnitude > EterniumAimSettings.TriggerRange then return end
            local screenPoint, onScreen = camera:WorldToScreenPoint(part.Position)
            if not onScreen or screenPoint.Z <= 0 then return end
            local mousePosition = UserInputService:GetMouseLocation()
            if (Vector2.new(screenPoint.X, screenPoint.Y) - mousePosition).Magnitude > 28 then return end
            if not canShoot(root.Position, part.Position, character) then return end
            local now = tick()
            if now - lastAttempt < 0.15 then return end
            lastAttempt = now
            busy = true
            task.spawn(function()
                pcall(fireAt, part, murderer, false)
                busy = false
            end)
        end)
    end
end })
CombatTab:AddSlider({ Title = "Trigger Range", Description = "Maximum trigger distance", Min = 20, Max = 500, Default = 300, Step = 10, Flag = "TriggerRange", Callback = function(v) EterniumAimSettings.TriggerRange = v end })
CombatTab:AddToggle({ Title = "Auto Fire", Description = "Continuous fire at the murderer", Flag = "AutoFire", Default = false, Callback = function(v)
    EterniumAimSettings.AutoFire = v
    if EterniumState.fireConn then EterniumState.fireConn:Disconnect(); EterniumState.fireConn = nil end
    if v then
        local last = 0
        EterniumState.fireConn = RunService.RenderStepped:Connect(function()
            if not EterniumAimSettings.AutoFire then return end
            local m = getMurderer()
            if not m or not m.Character then return end
            local tp = targetPart(m.Character)
            local my = getRootPart()
            if not tp or not my then return end
            if not canShoot(my.Position, tp.Position, m.Character) then return end
            local now = tick()
            if now - last < 0.15 then return end
            last = now
            fireAt(tp, m, false)
        end)
    end
end })
CombatTab:AddToggle({
    Title = "Silent Aim",
    Description = "Manual shots redirect to the murderer",
    Flag = "SilentAim",
    Default = false,
    Disabled = not EterniumExecutorCapabilities.IsAvailable("Silent Aim"),
    DisabledTooltip = "Missing executor APIs: " .. EterniumExecutorCapabilities.MissingText("Silent Aim"),
    Callback = function(v)
        if v and not EterniumExecutorCapabilities.IsAvailable("Silent Aim") then
            EterniumUI:Notify({ Title = "Silent Aim unavailable", Content = "Missing executor APIs: " .. EterniumExecutorCapabilities.MissingText("Silent Aim"), Style = "Warning", Duration = 4 })
            EterniumMiscSettings.SilentAim = false
            return
        end
        EterniumMiscSettings.SilentAim = v
    end,
})

CombatTab:AddSection({ Title = "Sheriff" })
CombatTab:AddToggle({ Title = "Auto Kill Murderer", Description = "Fire through walls while you hold the gun", Flag = "AutoKill", Default = false, Callback = function(v)
    EterniumAimSettings.AutoKill = v
end })
task.spawn(function()
    local last = 0
    local busy = false
    while not eterniumClosing do
        RunService.Heartbeat:Wait()
        pcall(function()
            if not EterniumAimSettings.AutoKill or busy then return end
            if not isLocalSheriff() then return end
            local now = tick()
            if now - last < 0.15 then return end
            local m = getMurderer()
            if not m or not m.Character then return end
            local tp = targetPart(m.Character)
            if not tp then return end
            last = now
            busy = true
            task.spawn(function()
                pcall(fireAt, tp, m, true)
                busy = false
            end)
        end)
    end
end)
CombatTab:AddToggle({ Title = "Wall Check", Description = "Skip shots blocked by walls", Flag = "WallCheck", Default = true, Callback = function(v) EterniumAimSettings.WallCheck = v end })
CombatTab:AddButton({ Title = "Shoot Murderer", Description = "Fire once at the current murderer", ButtonText = "Shoot", Callback = function()
    local m = getMurderer()
    if not m or not m.Character then
        EterniumUI:Notify({ Title = "Combat", Content = "No murderer found.", Style = "Warning", Duration = 2 })
        return
    end
    local tp = targetPart(m.Character)
    if tp and fireAt(tp, m, false) then
        EterniumUI:Notify({ Title = "Combat", Content = "Shot fired.", Style = "Success", Duration = 2 })
    else
        EterniumUI:Notify({ Title = "Combat", Content = "Could not fire.", Style = "Error", Duration = 2 })
    end
end })
CombatTab:AddToggle({ Title = "Auto Get Dropped Gun", Description = "Pull the gun to you the moment it drops", Flag = "AutoGun", Default = false,
    Disabled = not EterniumExecutorCapabilities.IsAvailable("Touch Simulation"),
    DisabledTooltip = "Missing executor API: " .. EterniumExecutorCapabilities.MissingText("Touch Simulation"),
    Callback = function(v)
    if v and not EterniumExecutorCapabilities.IsAvailable("Touch Simulation") then
        EterniumMiscSettings.AutoGun = false
        EterniumUI:Notify({ Title = "Auto Get Dropped Gun unavailable", Content = "Missing executor API: " .. EterniumExecutorCapabilities.MissingText("Touch Simulation"), Style = "Warning", Duration = 4 })
        return
    end
    EterniumMiscSettings.AutoGun = v
    if v then
        task.spawn(function()
            task.wait(0.2)
            local g = findGunDrop()
            if g and not equippedGun() then grabGun(g) end
        end)
    end
end })
CombatTab:AddButton({ Title = "Grab Dropped Gun", Description = "Pull the current dropped gun to you", ButtonText = "Grab",
    Disabled = not EterniumExecutorCapabilities.IsAvailable("Touch Simulation"),
    DisabledTooltip = "Missing executor API: " .. EterniumExecutorCapabilities.MissingText("Touch Simulation"),
    Callback = function()
    local g = findGunDrop()
    if g then
        grabGun(g)
        EterniumUI:Notify({ Title = "Combat", Content = "Grabbing gun.", Style = "Success", Duration = 2 })
    else
        EterniumUI:Notify({ Title = "Combat", Content = "No dropped gun found.", Style = "Warning", Duration = 2 })
    end
end })

CombatTab:AddSection({ Title = "Murderer" })
CombatTab:AddToggle({ Title = "Auto Knife Throw", Description = "Throw the knife at the nearest player in sight", Flag = "AutoThrow", Default = false, Callback = function(v)
    EterniumAimSettings.AutoThrow = v
    if EterniumState.throwConn then EterniumState.throwConn:Disconnect(); EterniumState.throwConn = nil end
    if v then
        local last = 0
        EterniumState.throwConn = RunService.Heartbeat:Connect(function()
            if not EterniumAimSettings.AutoThrow then return end
            if not isLocalMurderer() then return end
            local now = tick()
            if now - last < 1.5 then return end
            local t, d = nearestVictim()
            if t and d < 200 then
                if throwKnifeAt(t) then last = now end
            end
        end)
    end
end })
CombatTab:AddButton({ Title = "Knife Throw", Description = "Throw the knife at the nearest player in sight", ButtonText = "Throw", Callback = function()
    if not isLocalMurderer() then
        EterniumUI:Notify({ Title = "Combat", Content = "You are not the murderer.", Style = "Error", Duration = 2 })
        return
    end
    local t = nearestVictim()
    if not t then
        EterniumUI:Notify({ Title = "Combat", Content = "No players nearby.", Style = "Error", Duration = 2 })
        return
    end
    local ok = throwKnifeAt(t)
    EterniumUI:Notify({ Title = "Combat", Content = ok and ("Knife thrown at " .. t.Name) or "Knife remote not found.", Style = ok and "Success" or "Error", Duration = 2 })
end })
CombatTab:AddToggle({ Title = "Auto Kill Everyone", Flag = "AutoKillEveryone", Default = false, Callback = function(v)
    EterniumAimSettings.AutoKillEveryone = v
    EterniumState.autoKillEveryoneToken = EterniumState.autoKillEveryoneToken + 1
    local token = EterniumState.autoKillEveryoneToken
    if not v then return end

    EterniumUI:Notify({ Title = "Auto Kill Everyone", Content = "Enabled.", Style = "Info", Duration = 3 })
    task.spawn(function()
        local failures = 0
        while not eterniumClosing and EterniumAimSettings.AutoKillEveryone and EterniumState.autoKillEveryoneToken == token do
            if isLocalMurderer() and not EterniumState.killAllAura.active then
                local started = killAllAura(function()
                    return not eterniumClosing
                        and EterniumAimSettings.AutoKillEveryone
                        and EterniumState.autoKillEveryoneToken == token
                        and isLocalMurderer()
                end)
                if started then
                    failures = 0
                else
                    failures = failures + 1
                    if failures >= 5 then
                        EterniumAimSettings.AutoKillEveryone = false
                        EterniumState.autoKillEveryoneToken = EterniumState.autoKillEveryoneToken + 1
                        EterniumUI:Notify({ Title = "Auto Kill Everyone", Content = "Could not find the equipped knife or its required remotes.", Style = "Error", Duration = 4 })
                        break
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end })

VisualsTab:AddSection({ Title = "Character Visuals" })
VisualsTab:AddToggle({ Title = "Force Field Body", Description = "Apply ForceField material to all body parts", Flag = "ForceField", Default = false, Callback = function(v)
    EterniumVisualSettings.ForceField = v
    applyForceField()
end })
VisualsTab:AddColorPicker({ Title = "Force Field Color", Description = "Color of the force field material", Default = Color3.fromRGB(0, 170, 255), Flag = "FFColor", Callback = function(c)
    EterniumVisualSettings.ForceFieldColor = c
    if EterniumVisualSettings.ForceField then applyForceField() end
end })
VisualsTab:AddToggle({ Title = "Character Aura", Description = "Attach particle aura models to your character", Flag = "AuraOn", Default = false, Callback = function(v)
    EterniumVisualSettings.AuraOn = v
    applyAuras()
end })
VisualsTab:AddDropdown({ Title = "Aura Types", Description = "Pick which aura effects to stack", Multi = true, Values = { "angel", "starlight", "heavenly", "ribbon", "sakura", "wind", "flow", "star" }, Default = {}, Flag = "AuraSel", Callback = function(list)
    EterniumVisualSettings.AuraSel = {}
    for _, name in ipairs(list) do EterniumVisualSettings.AuraSel[name] = true end
    if EterniumVisualSettings.AuraOn then applyAuras() end
end })
VisualsTab:AddToggle({ Title = "Kill Effect", Description = "Spawn a neon clone of whoever you kill", Flag = "KillEffect", Default = false, Callback = function(v)
    EterniumVisualSettings.KillEffect = v
    setupKillEffect()
end })
VisualsTab:AddColorPicker({ Title = "Kill Effect Color", Description = "Color of the neon clones", Default = Color3.fromRGB(255, 0, 0), Flag = "KillColor", Callback = function(c) EterniumVisualSettings.KillEffectColor = c end })
VisualsTab:AddToggle({ Title = "China Hat", Description = "Glowing cone hat welded to your head", Flag = "ChinaHat", Default = false, Callback = function(v)
    EterniumVisualSettings.ChinaHat = v
    applyChinaHat()
end })
VisualsTab:AddColorPicker({ Title = "China Hat Color", Description = "Color of the hat and its light", Default = Color3.fromRGB(255, 123, 123), Flag = "HatColor", Callback = function(c)
    EterniumVisualSettings.ChinaHatColor = c
    if EterniumVisualSettings.ChinaHat then applyChinaHat() end
end })

VisualsTab:AddSection({ Title = "Character Modifications" })
VisualsTab:AddToggle({ Title = "Korblox", Description = "Applies the Korblox right leg", Flag = "Korblox", Default = false, Callback = function(v)
    EterniumVisualSettings.Korblox = v
    applyKorblox()
end })
VisualsTab:AddToggle({ Title = "Korblox 2", Description = "Applies the Korblox left leg", Flag = "Korblox2", Default = false, Callback = function(v)
    EterniumVisualSettings.Korblox2 = v
    applyKorblox()
end })


VisualsTab:AddSection({ Title = "Sky & Weather" })
VisualsTab:AddToggle({ Title = "RTX Shaders", Description = "Bloom, sunset sky and full lighting override", Flag = "RTX", Default = false, Callback = function(v)
    EterniumVisualSettings.RTX = v
    applyRTX()
end })
VisualsTab:AddToggle({ Title = "Custom Sky", Description = "Replace the skybox with a custom theme", Flag = "SkyOn", Default = false, Callback = function(v)
    EterniumVisualSettings.SkyOn = v
    applySky()
end })
VisualsTab:AddDropdown({ Title = "Sky Theme", Description = "Skybox preset to apply", Values = { "Sunset", "Night", "Minecraft", "Evening", "Purple", "Pink", "Chill" }, Default = "Sunset", Flag = "SkyType", Callback = function(v)
    EterniumVisualSettings.SkyType = v
    if EterniumVisualSettings.SkyOn then applySky() end
end })
VisualsTab:AddToggle({ Title = "Weather Effect", Description = "Rain or snow particles that follow you", Flag = "WeatherOn", Default = false, Callback = function(v)
    EterniumVisualSettings.WeatherOn = v
    applyWeather()
end })
VisualsTab:AddDropdown({ Title = "Weather Type", Description = "Particle preset for the weather", Values = { "LightRain", "Rain", "Snow" }, Default = "LightRain", Flag = "WeatherType", Callback = function(v)
    EterniumVisualSettings.WeatherType = v
    if EterniumVisualSettings.WeatherOn then applyWeather() end
end })
VisualsTab:AddColorPicker({ Title = "Weather Color", Description = "Tint of the weather particles", Default = Color3.fromRGB(200, 200, 255), Flag = "WeatherColor", Callback = function(c)
    EterniumVisualSettings.WeatherColor = c
    if EterniumVisualSettings.WeatherOn then applyWeather() end
end })
VisualsTab:AddSlider({ Title = "Weather Intensity", Description = "Particle spawn rate multiplier", Min = 0.1, Max = 10, Default = 1, Step = 0.1, Flag = "WeatherInt", Callback = function(v)
    EterniumVisualSettings.WeatherIntensity = v
    if EterniumState.weatherEmitter and EterniumState.weatherEmitter.Parent then
        local cfg = WEATHER_CONFIGS[EterniumVisualSettings.WeatherType]
        if cfg then EterniumState.weatherEmitter.Rate = cfg.BaseRate * v end
    end
end })

VisualsTab:AddSection({ Title = "Tool Manipulations" })
VisualsTab:AddToggle({ Title = "Tool Spin", Description = "Rotate your equipped tool continuously", Flag = "ToolSpin", Default = false, Callback = function(v)
    EterniumVisualSettings.ToolSpin = v
    if v then startToolSpin() else stopToolSpin() end
end })
VisualsTab:AddDropdown({ Title = "Spin Mode", Description = "Rotation pattern of the tool spin", Values = { "360 Forward", "360 Back", "Forward then Back" }, Default = "360 Forward", Flag = "SpinMode", Callback = function(v)
    EterniumVisualSettings.ToolSpinMode = v == "360 Forward" and 1 or v == "360 Back" and 2 or 3
    if EterniumVisualSettings.ToolSpin then startToolSpin() end
end })
VisualsTab:AddSlider({ Title = "Spin Speed", Description = "Rotations per second", Min = 0.1, Max = 5, Default = 1, Step = 0.1, Flag = "SpinSpeed", Callback = function(v)
    EterniumVisualSettings.ToolSpinSpeed = v
    if EterniumVisualSettings.ToolSpin then startToolSpin() end
end })
VisualsTab:AddToggle({ Title = "Force Field Tools", Description = "Apply ForceField material to your equipped tool", Flag = "FFTools", Default = false, Callback = function(v)
    EterniumVisualSettings.FFTools = v
    applyFFTools()
end })
VisualsTab:AddColorPicker({ Title = "Force Field Tools Color", Description = "Color of the tool force field", Default = Color3.fromRGB(255, 0, 255), Flag = "FFToolColor", Callback = function(c)
    EterniumVisualSettings.FFToolsColor = c
    if EterniumVisualSettings.FFTools then applyFFTools() end
end })

VisualsTab:AddSection({ Title = "Material Textures" })
VisualsTab:AddToggle({ Title = "Material Textures", Description = "Override every game material with a texture pack", Flag = "Textures", Default = false, Callback = function(v)
    EterniumVisualSettings.Textures = v
    applyTextures()
end })
VisualsTab:AddDropdown({ Title = "Texture Pack", Description = "Theme used for the material override", Values = { "minecraft", "playboi", "icey" }, Default = "minecraft", Flag = "TexTheme", Callback = function(v)
    EterniumVisualSettings.TextureTheme = v
    if EterniumVisualSettings.Textures then applyTextures() end
end })

VisualsTab:AddSection({ Title = "Knife Effects" })
VisualsTab:AddToggle({ Title = "Remove Knife Particles", Description = "Disable particle and fire effects on the Knife tool, and on anything named Raggy in the Workspace", Flag = "RemoveKnifeParticles", Default = false, Callback = function(v)
    EterniumVisualSettings.RemoveKnifeParticles = v
    local removed = EterniumState.applyKnifeParticles()
    if v then
        EterniumUI:Notify({ Title = "Knife Particles", Content = removed > 0 and ("Removed " .. removed .. " knife effect(s).") or "No matching effects found yet. They will be removed when they appear.", Style = removed > 0 and "Success" or "Info" })
    end
end })

VisualsTab:AddSection({ Title = "Lighting & Effects" })
VisualsTab:AddToggle({ Title = "Custom Lighting", Description = "Master switch for ambient and time overrides", Flag = "LightOn", Default = false, Callback = function(v)
    EterniumVisualSettings.LightOn = v
    if v then startLightLoop() else stopLightLoop() end
end })
VisualsTab:AddToggle({ Title = "Custom Ambient", Description = "Override the ambient light color", Flag = "AmbientOn", Default = false, Callback = function(v) EterniumVisualSettings.AmbientOn = v end })
VisualsTab:AddColorPicker({ Title = "Ambient Color", Description = "Color of the ambient light", Default = Color3.fromRGB(255, 123, 123), Flag = "AmbientColor", Callback = function(c) EterniumVisualSettings.AmbientColor = c end })
VisualsTab:AddToggle({ Title = "Custom Time", Description = "Lock the time of day", Flag = "TimeOn", Default = false, Callback = function(v) EterniumVisualSettings.TimeOn = v end })
VisualsTab:AddSlider({ Title = "Time Value", Description = "Hour of day from 0 to 24", Min = 0, Max = 24, Default = 12, Step = 0.5, Flag = "TimeValue", Callback = function(v) EterniumVisualSettings.TimeValue = v end })
VisualsTab:AddToggle({ Title = "Color Correction", Description = "Saturation, contrast and brightness filter", Flag = "CCOn", Default = false, Callback = function(v)
    EterniumVisualSettings.CCOn = v
    applyCC()
end })
VisualsTab:AddSlider({ Title = "Saturation", Description = "Color saturation from -1 to 1", Min = -1, Max = 1, Default = 0, Step = 0.05, Flag = "CCSat", Callback = function(v)
    EterniumVisualSettings.CCSat = v
    if EterniumState.ccEffect then EterniumState.ccEffect.Saturation = v end
end })
VisualsTab:AddSlider({ Title = "Contrast", Description = "Image contrast from -1 to 1", Min = -1, Max = 1, Default = 0, Step = 0.05, Flag = "CCCon", Callback = function(v)
    EterniumVisualSettings.CCCon = v
    if EterniumState.ccEffect then EterniumState.ccEffect.Contrast = v end
end })
VisualsTab:AddSlider({ Title = "Brightness", Description = "Image brightness from -1 to 1", Min = -1, Max = 1, Default = 0, Step = 0.05, Flag = "CCBri", Callback = function(v)
    EterniumVisualSettings.CCBri = v
    if EterniumState.ccEffect then EterniumState.ccEffect.Brightness = v end
end })

VisualsTab:AddSection({ Title = "Crosshair" })
VisualsTab:AddToggle({ Title = "Custom Crosshair", Description = "Rotating crosshair that replaces your cursor", Flag = "Crosshair", Default = false,
    Disabled = not EterniumExecutorCapabilities.IsAvailable("Drawing API"),
    DisabledTooltip = "Missing executor API: " .. EterniumExecutorCapabilities.MissingText("Drawing API"),
    Callback = function(v)
        EterniumVisualSettings.Crosshair = v and EterniumExecutorCapabilities.IsAvailable("Drawing API")
        applyCrosshair()
    end,
})
VisualsTab:AddColorPicker({ Title = "Crosshair Color", Description = "Color of the crosshair lines", Default = Color3.fromRGB(255, 255, 255), Flag = "CrossColor", Callback = function(c)
    EterniumVisualSettings.CrosshairColor = c
    for _, line in ipairs(EterniumState.crossLines) do
        if line then line.Color = c end
    end
end })

ESPTab:AddSection({ Title = "Player ESP" })
ESPTab:AddToggle({ Title = "Player ESP", Description = "Highlight players with their role color", Flag = "PlayerESP", Default = false, Callback = function(v)
    EterniumESPSettings.PlayerESP = v
    refreshESP()
end })
ESPTab:AddDropdown({ Title = "Player ESP Roles", Description = "Which roles get highlighted", Multi = true, Values = { "Murderer", "Sheriff", "Innocent", "Hero" }, Default = { "Murderer", "Sheriff", "Innocent", "Hero" }, Flag = "PlayerESPRoles", Callback = function(list)
    EterniumESPSettings.PlayerESPRoles = { Murderer = false, Sheriff = false, Innocent = false, Hero = false }
    for _, r in ipairs(list) do EterniumESPSettings.PlayerESPRoles[r] = true end
    refreshESP()
end })
ESPTab:AddToggle({ Title = "Hitbox", Description = "Outline each player's body in their role color", Flag = "Hitbox", Default = false, Callback = function(v)
    EterniumESPSettings.Hitbox = v
    refreshESP()
end })
ESPTab:AddSection({ Title = "Name Tags" })
ESPTab:AddToggle({ Title = "Name ESP", Description = "Name tag with role color above each head", Flag = "NameESP", Default = false, Callback = function(v)
    EterniumESPSettings.NameESP = v
    refreshESP()
end })
ESPTab:AddDropdown({ Title = "Name ESP Roles", Description = "Which roles get name tags", Multi = true, Values = { "Murderer", "Sheriff", "Innocent", "Hero" }, Default = { "Murderer", "Sheriff", "Innocent", "Hero" }, Flag = "NameRoles", Callback = function(list)
    EterniumESPSettings.NameRoles = { Murderer = false, Sheriff = false, Innocent = false, Hero = false }
    for _, r in ipairs(list) do EterniumESPSettings.NameRoles[r] = true end
    refreshESP()
end })
ESPTab:AddDropdown({ Title = "Tag Options", Description = "Extra elements on the name tag", Multi = true, Values = { "2D Box", "Display Name", "Username", "Avatar" }, Default = { "Username" }, Flag = "TagOpts", Callback = function(list)
    EterniumESPSettings.Box2D = false
    EterniumESPSettings.DisplayName = false
    EterniumESPSettings.Username = false
    EterniumESPSettings.Avatar = false
    for _, opt in ipairs(list) do
        if opt == "2D Box" then EterniumESPSettings.Box2D = true
        elseif opt == "Display Name" then EterniumESPSettings.DisplayName = true
        elseif opt == "Username" then EterniumESPSettings.Username = true
        elseif opt == "Avatar" then EterniumESPSettings.Avatar = true end
    end
    refreshESP()
end })
ESPTab:AddSection({ Title = "Role Colors" })
ESPTab:AddColorPicker({ Title = "Murderer Color", Description = "Color used for murderer highlights", Default = Color3.fromRGB(255, 0, 0), Flag = "ColMurderer", Callback = function(c) ROLE_COLORS.Murderer = c; refreshESP() end })
ESPTab:AddColorPicker({ Title = "Sheriff Color", Description = "Color used for sheriff highlights", Default = Color3.fromRGB(0, 132, 255), Flag = "ColSheriff", Callback = function(c) ROLE_COLORS.Sheriff = c; refreshESP() end })
ESPTab:AddColorPicker({ Title = "Innocent Color", Description = "Color used for innocent highlights", Default = Color3.fromRGB(56, 255, 112), Flag = "ColInnocent", Callback = function(c) ROLE_COLORS.Innocent = c; refreshESP() end })
ESPTab:AddColorPicker({ Title = "Hero Color", Description = "Color used for hero highlights", Default = Color3.fromRGB(255, 200, 0), Flag = "ColHero", Callback = function(c) ROLE_COLORS.Hero = c; refreshESP() end })
ESPTab:AddSection({ Title = "Items & Beam" })
ESPTab:AddToggle({ Title = "Gun ESP", Description = "Highlight and label the dropped gun", Flag = "GunESP", Default = false, Callback = function(v)
    EterniumESPSettings.Gun = v
    applyGunESP()
end })
ESPTab:AddToggle({ Title = "Coin ESP", Description = "Highlight every coin on the map", Flag = "CoinESP", Default = false, Callback = function(v)
    EterniumESPSettings.Coin = v
    applyItemESP("Coin")
end })
ESPTab:AddColorPicker({ Title = "Coin Color", Description = "Color used for coin highlights", Default = Color3.fromRGB(255, 215, 0), Flag = "CoinColor", Callback = function(c)
    EterniumESPSettings.CoinColor = c
    if EterniumESPSettings.Coin then applyItemESP("Coin") end
end })
ESPTab:AddToggle({ Title = "Trap ESP", Description = "Highlight murderer traps in red", Flag = "TrapESP", Default = false, Callback = function(v) EterniumESPSettings.Trap = v end })
ESPTab:AddToggle({ Title = "Beam to Murderer", Description = "Path line that bends around walls", Flag = "Beam", Default = false, Callback = function(v)
    EterniumESPSettings.Beam = v
    if v then beamLoop() else beamStop() end
end })

FarmTab:AddSection({ Title = "Coin Farm" })
local function setFarm(type, state)
    if state then
        stopFarming()
        local startHrp = getRootPart()
        EterniumState.farm.returnCF = startHrp and startHrp.CFrame or nil
        EterniumFarmSettings.On = true
        EterniumFarmSettings.Type = type
        EterniumState.farm.container = nil
        EterniumState.farm.containerCheck = 0
        clearDone()
        EterniumState.farm.allDone = false
        EterniumState.farm.seen = false
        EterniumState.farm.coinId = nil
        EterniumState.farm.collected = 0
        EterniumState.farm.total = 0
        EterniumState.farm.startTime = os.time()
        EterniumState.farm.bagBusy = false
        task.spawn(function()
            task.wait(0.3)
            if isLocalPlayerInLobby() then
                EterniumUI:Notify({ Title = "Farm", Content = "Enabled. Waiting until you leave the lobby and a round starts.", Style = "Info", Duration = 3 })
                return
            end
            local c = findTargetContainer(type)
            local total, collectible = 0, 0
            if c then total, collectible = countItems(c, type) end
            if total > 0 and collectible > 0 then
                EterniumUI:Notify({ Title = "Farm", Content = "Found " .. total .. " " .. type:lower() .. "s (" .. collectible .. " collectible).", Style = "Success", Duration = 3 })
            else
                local sig = EterniumState.detectMapSignals()
                local function yn(b) return b and "yes" or "no" end
                EterniumUI:Notify({ Title = "Farm", Content = "No " .. type:lower() .. "s yet. Map check: knife " .. yn(sig.Knife) .. ", gun " .. yn(sig.Gun) .. ", coins " .. yn(sig.Coins) .. ".", Style = "Warning", Duration = 4 })
            end
        end)
    else
        if EterniumFarmSettings.Type == type then
            EterniumFarmSettings.On = false
            EterniumFarmSettings.Type = nil
            stopFarming()
            local returnCF = EterniumState.farm.returnCF
            EterniumState.farm.returnCF = nil
            local hrp = getRootPart()
            local hum = getLocalHumanoid()
            if returnCF and hrp and hum and hum.Health > 0 and LocalPlayer:GetAttribute("Alive") ~= false then
                hrp.Velocity = Vector3.zero
                hrp.RotVelocity = Vector3.zero
                hrp.CFrame = returnCF
            end
        end
    end
end

FarmTab:AddToggle({ Title = "Farm Coins", Description = "Lie down, fly through walls and collect every coin", Flag = "FarmCoins", Default = false,
    Disabled = not EterniumExecutorCapabilities.IsAvailable("Touch Simulation"),
    DisabledTooltip = "Missing executor API: " .. EterniumExecutorCapabilities.MissingText("Touch Simulation"),
    Callback = function(v)
        if v and not EterniumExecutorCapabilities.IsAvailable("Touch Simulation") then
            EterniumUI:Notify({ Title = "Coin Farm unavailable", Content = "Missing executor API: " .. EterniumExecutorCapabilities.MissingText("Touch Simulation"), Style = "Warning", Duration = 4 })
            return
        end
        setFarm("Coin", v)
    end,
})

FarmTab:AddSection({ Title = "Bag Full Actions" })
FarmTab:AddToggle({ Title = "Reset When Bag Full", Description = "Innocent: respawn as soon as the bag is full", Flag = "BagReset", Default = false, Callback = function(v) EterniumFarmSettings.ResetBag = v end })
FarmTab:AddToggle({ Title = "Reset When Bag Full As Murderer", Description = "Murderer: respawn as soon as the bag is full", Flag = "BagResetMurderer", Default = false, Callback = function(v) EterniumFarmSettings.ResetMurderer = v end })
FarmTab:AddToggle({ Title = "Reset When Bag Full As Sheriff", Description = "Sheriff: respawn as soon as the bag is full", Flag = "BagResetSheriff", Default = false, Callback = function(v) EterniumFarmSettings.ResetSheriff = v end })
FarmTab:AddToggle({ Title = "Shoot Murderer When Bag Full", Description = "Sheriff: fire at the murderer when the bag is full", Flag = "BagShoot", Default = false, Callback = function(v) EterniumFarmSettings.ShootBag = v end })
FarmTab:AddToggle({ Title = "Server Hop When Bag Full", Description = "Join another public server as soon as the bag is full", Flag = "BagServerHop", Default = false, Callback = function(v) EterniumFarmSettings.HopBag = v end })
FarmTab:AddToggle({ Title = "Kill All When Bag Full", Description = "Murderer: knife aura when the bag is full", Flag = "BagKillAll", Default = false, Callback = function(v) EterniumFarmSettings.KillAllBag = v end })
FarmTab:AddSection({ Title = "Live Stats" })
local statsPara = FarmTab:AddParagraph({ Title = "Live Stats", Content = "Status: Idle\nItems: 0/0\nSession: 00:00:00\nRate: 0/h" })
task.spawn(function()
    while not eterniumClosing do
        task.wait(1)
        if EterniumFarmSettings.On then
            local elapsed = os.time() - EterniumState.farm.startTime
            local hh = math.floor(elapsed / 3600)
            local mm = math.floor((elapsed % 3600) / 60)
            local ss = math.floor(elapsed % 60)
            local statusText = "Waiting for round"
            if isLocalPlayerInLobby() then
                statusText = "In lobby"
            elseif EterniumState.farm.allDone then
                statusText = "Bag full"
            elseif EterniumState.farm.active then
                statusText = "Farming"
            elseif EterniumState.roundActive then
                statusText = "Waiting for coins"
            end
            local rate = 0
            if elapsed > 0 and EterniumState.farm.collected > 0 then
                rate = math.floor((EterniumState.farm.collected / elapsed) * 3600)
            end
            statsPara:Set(string.format("Status: %s\nItems: %d/%d\nSession: %02d:%02d:%02d\nRate: %d/h", statusText, EterniumState.farm.collected, EterniumState.farm.total, hh, mm, ss, rate))
        else
            statsPara:Set("Status: Idle\nItems: 0/0\nSession: 00:00:00\nRate: 0/h")
        end
    end
end)

MovementTab:AddSection({ Title = "Flight" })
MovementTab:AddToggle({ Title = "Fly", Description = "WASD to move, Space up, Ctrl down", Flag = "Fly", Default = false, Callback = function(v)
    EterniumMovementSettings.Fly = v
    if v then startFly() else stopFly() end
end })
MovementTab:AddSlider({ Title = "Fly Speed", Description = "Flight velocity", Min = 5, Max = 200, Default = 40, Step = 5, Flag = "FlySpeed", Callback = function(v) EterniumMovementSettings.FlySpeed = v end })
MovementTab:AddSection({ Title = "Modifiers" })
MovementTab:AddToggle({ Title = "Noclip", Description = "Walk through solid objects", Flag = "Noclip", Default = false, Callback = function(v)
    EterniumMovementSettings.Noclip = v
    if EterniumState.noclipConn then EterniumState.noclipConn:Disconnect(); EterniumState.noclipConn = nil end
    if v then
        EterniumState.noclipConn = RunService.Stepped:Connect(function() setNoClip(true) end)
    else
        if not EterniumState.farm.active then setNoClip(false) end
    end
end })
MovementTab:AddToggle({ Title = "Anti-Void", Description = "Return to last safe ground if you fall", Flag = "AntiVoid", Default = false, Callback = function(v)
    EterniumMiscSettings.AntiVoid = v
    if v then startVoid() else stopVoid() end
end })

TeleportTab:AddSection({ Title = "Roles" })
TeleportTab:AddButton({ Title = "To Murderer", Description = "Teleport next to the murderer", ButtonText = "Go", Callback = function()
    local m = getMurderer()
    local my = getRootPart()
    if m and m.Character and my then
        local h = m.Character:FindFirstChild("HumanoidRootPart")
        if h then my.CFrame = h.CFrame + Vector3.new(0, 4, 4) end
    else
        EterniumUI:Notify({ Title = "Teleport", Content = "No murderer found.", Style = "Warning", Duration = 2 })
    end
end })
TeleportTab:AddButton({ Title = "To Sheriff", Description = "Teleport next to the sheriff", ButtonText = "Go", Callback = function()
    local s = getSheriff()
    local my = getRootPart()
    if s and s.Character and my then
        local h = s.Character:FindFirstChild("HumanoidRootPart")
        if h then my.CFrame = h.CFrame + Vector3.new(0, 4, 4) end
    else
        EterniumUI:Notify({ Title = "Teleport", Content = "No sheriff found.", Style = "Warning", Duration = 2 })
    end
end })
TeleportTab:AddSection({ Title = "Map" })
TeleportTab:AddButton({ Title = "To Dropped Gun", Description = "Teleport to the gun on the ground", ButtonText = "Go", Callback = function()
    local g = findGunDrop()
    local my = getRootPart()
    if g and my then
        my.CFrame = g.CFrame + Vector3.new(0, 2, 0)
    else
        EterniumUI:Notify({ Title = "Teleport", Content = "No dropped gun found.", Style = "Warning", Duration = 2 })
    end
end })
TeleportTab:AddButton({ Title = "To Lobby", Description = "Teleport to the lobby spawn area", ButtonText = "Go", Callback = function()
    if not teleportLobby() then
        EterniumUI:Notify({ Title = "Teleport", Content = "Lobby spawn not found.", Style = "Warning", Duration = 2 })
    end
end })
TeleportTab:AddButton({ Title = "Map TP", Description = "Teleport to the current map spawn", ButtonText = "Go", Callback = function()
    if not teleportMap() then
        EterniumUI:Notify({ Title = "Teleport", Content = "Map spawn not found.", Style = "Warning", Duration = 2 })
    end
end })

PlayersTab:AddSection({ Title = "Spectate" })
PlayersTab:AddToggle({ Title = "Spectate Murderer", Description = "Continuously follow the current murderer", Flag = "PlayersSpectateMurderer", Default = false, Callback = function(state)
    miscSpectateMurderer = state
    if state then miscActiveSpectateRole = "Murderer" end
    if not state and miscActiveSpectateRole == "Murderer" then
        miscActiveSpectateRole = miscSpectateSheriff and "Sheriff" or nil
    end
    miscSetupSpectate()
end })
PlayersTab:AddToggle({ Title = "Spectate Sheriff", Description = "Continuously follow the current sheriff", Flag = "PlayersSpectateSheriff", Default = false, Callback = function(state)
    miscSpectateSheriff = state
    if state then miscActiveSpectateRole = "Sheriff" end
    if not state and miscActiveSpectateRole == "Sheriff" then
        miscActiveSpectateRole = miscSpectateMurderer and "Murderer" or nil
    end
    miscSetupSpectate()
end })

ServerTab:AddSection({ Title = "Server" })
ServerTab:AddButton({ Title = "Rejoin Server", Description = "Reconnect to this server", ButtonText = "Rejoin", Callback = function()
    requestRejoin(true)
end })
local serverHopSession = nil
local serverHopFailureConnection = nil
local serverHopToken = 0

local function getServerHopRequestProviders()
    local environment = _G
    pcall(function()
        if type(getgenv) == "function" then
            local result = getgenv()
            if type(result) == "table" then environment = result end
        end
    end)
    local providers = {}
    local seen = {}
    local function addProvider(fn, name)
        if type(fn) == "function" and not seen[fn] then
            seen[fn] = true
            providers[#providers + 1] = { call = fn, name = name }
        end
    end
    addProvider(environment.request, "request")
    addProvider(environment.http_request, "http_request")
    local synEnvironment = type(environment.syn) == "table" and environment.syn or nil
    local httpEnvironment = type(environment.http) == "table" and environment.http or nil
    addProvider(synEnvironment and synEnvironment.request, "syn.request")
    addProvider(httpEnvironment and httpEnvironment.request, "http.request")
    return providers
end

local function getServerHopPage(url)
    local errors = {}
    for _, provider in ipairs(getServerHopRequestProviders()) do
        local ok, response = pcall(provider.call, {
            Url = url,
            Method = "GET",
            Headers = { ["Accept"] = "application/json", ["Cache-Control"] = "no-cache" },
        })
        if ok then
            if type(response) == "string" and response ~= "" then
                return response
            end
            if type(response) == "table" then
                local status = tonumber(response.StatusCode or response.Status or response.status_code)
                local body = response.Body or response.body
                if type(body) == "string" and body ~= "" and (not status or (status >= 200 and status < 300)) then
                    return body
                end
                errors[#errors + 1] = provider.name .. " returned HTTP " .. tostring(status or "unknown")
            else
                errors[#errors + 1] = provider.name .. " returned an empty response"
            end
        else
            errors[#errors + 1] = provider.name .. ": " .. tostring(response)
        end
    end
    local gameGetOk, gameBody = pcall(function()
        return game:HttpGet(url)
    end)
    if gameGetOk and type(gameBody) == "string" and gameBody ~= "" then
        return gameBody
    end
    errors[#errors + 1] = "game:HttpGet: " .. tostring(gameBody)
    local serviceOk, serviceBody = pcall(function()
        return HttpService:GetAsync(url)
    end)
    if serviceOk and type(serviceBody) == "string" and serviceBody ~= "" then
        return serviceBody
    end
    errors[#errors + 1] = "HttpService:GetAsync: " .. tostring(serviceBody)
    return nil, table.concat(errors, " | ")
end

local attemptNextServerHopCandidate

local function ensureServerHopFailureListener()
    if serverHopFailureConnection then return end
    local signalOk, signal = pcall(function() return TeleportService.TeleportInitFailed end)
    if not signalOk or not signal then return end
    serverHopFailureConnection = signal:Connect(function(player, result, errorMessage, failedPlaceId, teleportOptions)
        local session = serverHopSession
        if player ~= LocalPlayer or not session or not session.Pending then return end
        if failedPlaceId and failedPlaceId ~= session.PlaceId then return end
        local failedServerId
        pcall(function() failedServerId = teleportOptions and teleportOptions.ServerInstanceId end)
        if failedServerId and failedServerId ~= "" and failedServerId ~= session.PendingId then return end
        session.Pending = false
        local reason = tostring(errorMessage or result or "Teleport initialization failed")
        task.delay(0.35, function()
            if serverHopSession == session then
                attemptNextServerHopCandidate(session, reason)
            end
        end)
    end)
end

attemptNextServerHopCandidate = function(session, previousError)
    if serverHopSession ~= session or eterniumClosing then return end
    session.Index = session.Index + 1
    local candidate = session.Candidates[session.Index]
    if not candidate then
        serverHopSession = nil
        EterniumUI:Notify({
            Title = "Server Hop",
            Content = "All available servers rejected the teleport. " .. tostring(previousError or "No further server candidates."),
            Style = "Error",
            Duration = 5,
        })
        return
    end
    session.Pending = true
    session.PendingId = candidate.id
    session.AttemptVersion = (session.AttemptVersion or 0) + 1
    local attemptVersion = session.AttemptVersion
    EterniumUI:Notify({
        Title = "Server Hop",
        Content = string.format("Joining a different server (%d/%d players)...", candidate.playing, candidate.maximum),
        Style = "Info",
        Duration = 3,
    })
    local ok, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(session.PlaceId, candidate.id, LocalPlayer)
    end)
    if not ok then
        session.Pending = false
        task.delay(0.35, function()
            if serverHopSession == session then
                attemptNextServerHopCandidate(session, tostring(err))
            end
        end)
        return
    end
    task.delay(20, function()
        if serverHopSession == session and session.Pending and session.AttemptVersion == attemptVersion then
            session.Pending = false
            attemptNextServerHopCandidate(session, "Teleport request timed out")
        end
    end)
end

local function hopToBestAvailableServer()
    if serverHopSession then
        EterniumUI:Notify({ Title = "Server Hop", Content = "A server-hop request is already running.", Style = "Warning", Duration = 3 })
        return
    end
    local placeId = game.PlaceId
    if type(placeId) ~= "number" or placeId <= 0 or not LocalPlayer then
        EterniumUI:Notify({ Title = "Server Hop", Content = "Could not identify the current Roblox place or player.", Style = "Error", Duration = 4 })
        return
    end
    serverHopToken = serverHopToken + 1
    local session = { Token = serverHopToken, PlaceId = placeId, Candidates = {}, Index = 0, Pending = false, PendingId = nil }
    serverHopSession = session
    ensureServerHopFailureListener()
    EterniumUI:Notify({ Title = "Server Hop", Content = "Searching public servers...", Style = "Info", Duration = 3 })
    task.spawn(function()
        local candidates = {}
        local seen = {}
        local cursor = ""
        local pagesRead = 0
        local lastFetchError = nil
        for page = 1, 10 do
            if serverHopSession ~= session or eterniumClosing then return end
            local url = string.format(
                "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
                placeId,
                cursor ~= "" and "&cursor=" .. HttpService:UrlEncode(cursor) or ""
            )
            local body, fetchError = getServerHopPage(url)
            if not body then
                lastFetchError = fetchError
                break
            end
            local decodeOk, data = pcall(function() return HttpService:JSONDecode(body) end)
            if not decodeOk or type(data) ~= "table" or type(data.data) ~= "table" then
                lastFetchError = decodeOk and "Roblox returned an unexpected server-list response." or tostring(data)
                break
            end
            pagesRead = pagesRead + 1
            for _, server in ipairs(data.data) do
                local serverId = type(server.id) == "string" and server.id or nil
                local playing = tonumber(server.playing)
                local maximum = tonumber(server.maxPlayers)
                if serverId and serverId ~= game.JobId and not seen[serverId]
                    and playing and maximum and maximum > 0 and playing < maximum and playing >= 2 then
                    seen[serverId] = true
                    candidates[#candidates + 1] = {
                        id = serverId,
                        playing = playing,
                        maximum = maximum,
                        free = maximum - playing,
                    }
                end
            end
            cursor = type(data.nextPageCursor) == "string" and data.nextPageCursor or ""
            if cursor == "" then break end
            task.wait(0.15)
        end
        if serverHopSession ~= session or eterniumClosing then return end
        table.sort(candidates, function(a, b)
            if a.free ~= b.free then return a.free > b.free end
            return a.playing < b.playing
        end)
        if #candidates == 0 then
            serverHopSession = nil
            local message = "No other public server with at least 2 players and an open slot was found after checking " .. tostring(pagesRead) .. " page(s)."
            if lastFetchError then message = message .. " Request error: " .. tostring(lastFetchError) end
            EterniumUI:Notify({ Title = "Server Hop", Content = message, Style = "Error", Duration = 6 })
            return
        end
        session.Candidates = candidates
        attemptNextServerHopCandidate(session)
    end)
end

ServerTab:AddButton({ Title = "Server Hop", Description = "Find and join another public server with at least 2 players and an available slot", ButtonText = "Hop", Callback = hopToBestAvailableServer })
EterniumState.hopToServer = hopToBestAvailableServer

SettingsTab:AddSection({ Title = "Executor Support" })
SettingsTab:AddParagraph({ Title = "Feature Compatibility", Content = EterniumExecutorCapabilities.Report() })
EterniumWindow:BuildAppearanceSection(SettingsTab)

table.insert(EterniumState.listenerConns, workspace.DescendantAdded:Connect(function(obj)
    if eterniumClosing then return end
    if EterniumMiscSettings.AutoGun then
        local n = obj.Name
        if n == "GunDrop" or n == "DroppedGun" or n:lower():find("gundrop") then
            if not equippedGun() then
                task.wait(0.1)
                if not equippedGun() then grabGun(obj) end
            end
        end
    end
    if EterniumESPSettings.Trap and not isLocalPlayerInLobby() and obj.Name == "Trap" then
        local hl = Instance.new("Highlight")
        hl.Name = "EterniumTrapESP"
        hl.Adornee = obj
        hl.FillColor = Color3.fromRGB(255, 60, 60)
        hl.FillTransparency = 0.5
        hl.OutlineColor = Color3.fromRGB(255, 60, 60)
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = obj
        table.insert(EterniumState.trapHLs, hl)
        EterniumUI:Notify({ Title = "Trap", Content = "Murderer placed a trap.", Style = "Warning", Duration = 3 })
    end
end))

EterniumState.airJumpUsed = false
table.insert(EterniumState.listenerConns, UserInputService.JumpRequest:Connect(function()
    if eterniumClosing then return end
    if EterniumMovementSettings.Fly then EterniumState.flyUpUntil = tick() + 0.25 end
    if EterniumMiscSettings.InfJump then
        local h = getLocalHumanoid()
        if h then
            if h.FloorMaterial ~= Enum.Material.Air then
                EterniumState.airJumpUsed = false
            elseif not EterniumState.airJumpUsed then
                EterniumState.airJumpUsed = true
                h:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end
end))
table.insert(EterniumState.listenerConns, UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
        EterniumState.airJumpUsed = false
    end
end))

table.insert(EterniumState.listenerConns, UserInputService.InputBegan:Connect(function(input, gp)
    if eterniumClosing then return end
    if gp then return end
    if UserInputService:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.O then
        EterniumESPSettings.PlayerESP = not EterniumESPSettings.PlayerESP
        refreshESP()
    elseif input.KeyCode == Enum.KeyCode.B then
        EterniumAimSettings.AutoFire = not EterniumAimSettings.AutoFire
    end
end))

table.insert(EterniumState.listenerConns, RunService.Heartbeat:Connect(function()
    if eterniumClosing then return end
    if EterniumVisualSettings.ForceField then applyForceField() end
    if EterniumVisualSettings.FFTools then applyFFTools() end
end))

local function bindPlayer(p)
    if eterniumClosing then return end
    table.insert(EterniumState.listenerConns, p.CharacterAdded:Connect(function(char)
        if eterniumClosing then return end
        task.wait(0.1)
        if EterniumESPSettings.PlayerESP or EterniumESPSettings.NameESP then
            applyESP(p)
        end
    end))
    table.insert(EterniumState.listenerConns, p.CharacterRemoving:Connect(function() clearHL(p) end))
    if p.Character and (EterniumESPSettings.PlayerESP or EterniumESPSettings.NameESP) then
        applyESP(p)
    end
end
for _, p in ipairs(Players:GetPlayers()) do
    bindPlayer(p)
    bindPlayerRoles(p)
end
table.insert(EterniumState.listenerConns, Players.PlayerAdded:Connect(function(p)
    if eterniumClosing then return end
    bindPlayer(p)
    bindPlayerRoles(p)
end))
table.insert(EterniumState.listenerConns, Players.PlayerRemoving:Connect(function(p)
    clearHL(p)
    EterniumState.roleCache[p.Name] = nil
    if EterniumState.murdererCache.plr == p then EterniumState.murdererCache.plr = nil end
    if p == LocalPlayer and EterniumMiscSettings.AutoRejoin then
        requestRejoin(true)
    end
end))

task.spawn(function()
    while not eterniumClosing do
        RunService.Heartbeat:Wait()
        if EterniumMiscSettings.AutoRejoin then
            local lp = Players.LocalPlayer
            if not lp or not lp.Parent then
                requestRejoin(false)
                break
            end
        end
    end
end)

if LocalPlayer.Character then bindToolSpin(LocalPlayer.Character) end

table.insert(EterniumState.listenerConns, LocalPlayer.CharacterAppearanceLoaded:Connect(function(char)
    if eterniumClosing or char ~= LocalPlayer.Character then return end
    if EterniumVisualSettings.Korblox or EterniumVisualSettings.Korblox2 then applyKorblox() end
end))

table.insert(EterniumState.listenerConns, LocalPlayer.CharacterAdded:Connect(function(char)
    if eterniumClosing then return end
    EterniumState.murdererCache.plr = nil
    EterniumState.murdererCache.time = 0
    EterniumState.safeCF = nil
    EterniumState.spinGrip = nil
    if EterniumState.farm.holdConn then EterniumState.farm.holdConn:Disconnect(); EterniumState.farm.holdConn = nil end
    if EterniumState.farm.tween then pcall(function() EterniumState.farm.tween:Cancel() end); EterniumState.farm.tween = nil end
    farmStopNoclip()
    EterniumState.farm.active = false
    EterniumState.farm.laid = false
    EterniumState.farm.orig = {}
    if EterniumFarmSettings.On then
        EterniumState.farm.allDone = false
        EterniumState.farm.seen = false
        EterniumState.farm.coinId = nil
        EterniumState.farm.container = nil
        EterniumState.farm.containerCheck = 0
        EterniumState.farm.bagBusy = false
    end
    clearBeam()
    restoreNormalGravity()
    char:WaitForChild("Humanoid")
    task.wait(0.5)
    bindToolSpin(char)
    if EterniumMovementSettings.Fly then startFly() end
    local h = getLocalHumanoid()
    if h then
        h.WalkSpeed = EterniumMovementSettings.WalkSpeed
        h.JumpPower = EterniumMovementSettings.JumpPower
        h.UseJumpPower = true
    end
    if EterniumVisualSettings.ForceField then applyForceField() end
    if EterniumVisualSettings.AuraOn then applyAuras() end
    if EterniumVisualSettings.ChinaHat then applyChinaHat() end
    if EterniumVisualSettings.Korblox or EterniumVisualSettings.Korblox2 then applyKorblox() end
    if EterniumVisualSettings.ToolSpin then startToolSpin() end
    refreshESP()
end))

task.spawn(function()
    while not eterniumClosing do
        task.wait(1)
        if EterniumESPSettings.PlayerESP or EterniumESPSettings.NameESP or EterniumESPSettings.Gun or EterniumESPSettings.Coin then refreshESP() end
    end
end)

local eterniumShutdownComplete = false
EterniumUI._EterniumShutdown = function()
    if eterniumShutdownComplete then return end
    eterniumShutdownComplete = true
    eterniumClosing = true
    serverHopSession = nil
    if serverHopFailureConnection then
        serverHopFailureConnection:Disconnect()
        serverHopFailureConnection = nil
    end

    if EterniumWindow._EterniumCleanup then
        pcall(EterniumWindow._EterniumCleanup)
    end

    local restoreKorblox = EterniumVisualSettings.Korblox or EterniumVisualSettings.Korblox2 or EterniumState.korbloxState.character ~= nil
    local restoreRTX = EterniumVisualSettings.RTX or EterniumState.rtxOrig ~= nil
    local restoreSky = EterniumVisualSettings.SkyOn or EterniumState.skyOrig ~= nil or EterniumState.skyCreated ~= nil
    local restoreTextures = EterniumVisualSettings.Textures or #EterniumState.texObjects > 0

    EterniumAimSettings.Trigger = false
    EterniumAimSettings.AutoFire = false
    EterniumAimSettings.AutoKill = false
    EterniumAimSettings.AutoKillEveryone = false
    EterniumState.autoKillEveryoneToken = EterniumState.autoKillEveryoneToken + 1
    EterniumAimSettings.AutoThrow = false
    EterniumMiscSettings.InfJump = false
    EterniumMiscSettings.AntiAFK = false
    EterniumMiscSettings.AutoGun = false
    EterniumMiscSettings.SilentAim = false
    EterniumMiscSettings.AntiVoid = false
    EterniumMiscSettings.AutoRejoin = false
    EterniumMovementSettings.Fly = false
    EterniumMovementSettings.Noclip = false
    EterniumFarmSettings.On = false
    EterniumFarmSettings.Type = nil
    EterniumFarmSettings.ResetBag = false
    EterniumFarmSettings.ResetMurderer = false
    EterniumFarmSettings.ResetSheriff = false
    EterniumFarmSettings.HopBag = false
    EterniumFarmSettings.ShootBag = false
    EterniumFarmSettings.KillAllBag = false

    EterniumVisualSettings.ForceField = false
    EterniumVisualSettings.AuraOn = false
    EterniumVisualSettings.KillEffect = false
    EterniumVisualSettings.ChinaHat = false
    EterniumVisualSettings.Korblox = false
    EterniumVisualSettings.Korblox2 = false
    EterniumVisualSettings.RTX = false
    EterniumVisualSettings.SkyOn = false
    EterniumVisualSettings.WeatherOn = false
    EterniumVisualSettings.Crosshair = false
    EterniumVisualSettings.ToolSpin = false
    EterniumVisualSettings.FFTools = false
    EterniumVisualSettings.Textures = false
    EterniumVisualSettings.LightOn = false
    EterniumVisualSettings.AmbientOn = false
    EterniumVisualSettings.TimeOn = false
    EterniumVisualSettings.CCOn = false
    EterniumVisualSettings.RemoveKnifeParticles = false
    if EterniumState.stopKnifeParticles then pcall(EterniumState.stopKnifeParticles) end
    if EterniumState.restoreKnifeEffects then pcall(EterniumState.restoreKnifeEffects) end

    EterniumESPSettings.PlayerESP = false
    EterniumESPSettings.NameESP = false
    EterniumESPSettings.Gun = false
    EterniumESPSettings.Trap = false
    EterniumESPSettings.Beam = false
    EterniumESPSettings.Coin = false

    local connections = {
        EterniumState.fadeConn, EterniumState.noclipConn, EterniumState.afkConn, EterniumState.flyConn,
        EterniumState.triggerConn, EterniumState.fireConn, EterniumState.killConn, EterniumState.throwConn, EterniumState.voidConn,
        EterniumState.beamConn, EterniumState.weatherConn, EterniumState.crossConn, EterniumState.spinConn, EterniumState.lightConn,
        EterniumState.farm.holdConn, EterniumState.farm.noclipConn,
    }
    for _, connection in ipairs(connections) do
        if connection then pcall(function() connection:Disconnect() end) end
    end
    EterniumState.fadeConn = nil
    EterniumState.noclipConn = nil
    EterniumState.afkConn = nil
    EterniumState.flyConn = nil
    EterniumState.triggerConn = nil
    EterniumState.fireConn = nil
    EterniumState.killConn = nil
    EterniumState.throwConn = nil
    EterniumState.voidConn = nil
    EterniumState.beamConn = nil
    EterniumState.weatherConn = nil
    EterniumState.crossConn = nil
    EterniumState.spinConn = nil
    EterniumState.lightConn = nil

    for _, connection in ipairs(EterniumState.killConns) do
        if connection then pcall(function() connection:Disconnect() end) end
    end
    table.clear(EterniumState.killConns)
    for _, connection in ipairs(EterniumState.listenerConns) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(EterniumState.listenerConns)

    pcall(stopFarming)
    pcall(farmStopNoclip)
    pcall(farmRestoreParts)
    pcall(restoreNormalGravity)
    pcall(stopFly)
    pcall(stopVoid)
    pcall(function() setNoClip(false) end)

    pcall(applyForceField)
    pcall(clearAuras)
    pcall(setupKillEffect)
    pcall(applyChinaHat)
    if restoreKorblox then pcall(applyKorblox) end
    pcall(stopLightLoop)
    if restoreRTX then pcall(applyRTX) end
    if restoreSky then pcall(applySky) end
    pcall(applyWeather)
    pcall(applyCrosshair)
    pcall(stopToolSpin)
    pcall(applyFFTools)
    if restoreTextures then pcall(clearTextures) end
    pcall(applyCC)

    for part, data in pairs(EterniumState.ffOrig) do
        if part and part.Parent then
            pcall(function()
                part.Material = data.mat
                part.Color = data.col
            end)
        end
        EterniumState.ffOrig[part] = nil
    end
    for part, data in pairs(EterniumState.ffToolOrig) do
        if part and part.Parent then
            pcall(function()
                part.Material = data.Material
                part.Color = data.Color
            end)
        end
        EterniumState.ffToolOrig[part] = nil
    end

    pcall(clearAllHL)
    pcall(applyGunESP)
    pcall(clearItemHL, "Coin")
    pcall(beamStop)
    for _, highlight in ipairs(EterniumState.trapHLs) do
        if highlight and highlight.Parent then pcall(function() highlight:Destroy() end) end
    end
    table.clear(EterniumState.trapHLs)

    if EterniumState.fovGui then
        pcall(function() EterniumState.fovGui:Destroy() end)
        EterniumState.fovGui = nil
    end
    local humanoid = getLocalHumanoid()
    if humanoid then
        pcall(function()
            humanoid.PlatformStand = false
            humanoid.WalkSpeed = originalHumanoidSettings.WalkSpeed or 16
            humanoid.JumpPower = originalHumanoidSettings.JumpPower or 50
            if originalHumanoidSettings.UseJumpPower ~= nil then
                humanoid.UseJumpPower = originalHumanoidSettings.UseJumpPower
            else
                humanoid.UseJumpPower = true
            end
            humanoid.PlatformStand = originalHumanoidSettings.PlatformStand == true
            if originalHumanoidSettings.FallingDown ~= nil then
                humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, originalHumanoidSettings.FallingDown)
            end
            if originalHumanoidSettings.Ragdoll ~= nil then
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, originalHumanoidSettings.Ragdoll)
            end
            if originalHumanoidSettings.Seated ~= nil then
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, originalHumanoidSettings.Seated)
            end
        end)
    end
    if workspace.CurrentCamera and humanoid then
        pcall(function() workspace.CurrentCamera.CameraSubject = humanoid end)
    end
    UserInputService.MouseIconEnabled = originalMouseIconEnabled
end

EterniumWindow.AutoSave = true

EterniumUI:Notify({ Title = "Eternium", Content = "Loaded v" .. ETERNIUM_VERSION, Style = "Success", Duration = 3 })

end)()
