local function applyRTX()
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj.Name:find("RTX Shaders") then obj:Destroy() end
    end
    if not EterniumVisualSettings.RTX then
        if EterniumState.rtxOrig then
            Lighting.Brightness = EterniumState.rtxOrig.Brightness
            Lighting.ColorShift_Bottom = EterniumState.rtxOrig.ColorShift_Bottom
            Lighting.ColorShift_Top = EterniumState.rtxOrig.ColorShift_Top
            Lighting.OutdoorAmbient = EterniumState.rtxOrig.OutdoorAmbient
            Lighting.ClockTime = EterniumState.rtxOrig.ClockTime
            Lighting.FogColor = EterniumState.rtxOrig.FogColor
            Lighting.FogEnd = EterniumState.rtxOrig.FogEnd
            Lighting.FogStart = EterniumState.rtxOrig.FogStart
            Lighting.ExposureCompensation = EterniumState.rtxOrig.ExposureCompensation
            Lighting.ShadowSoftness = EterniumState.rtxOrig.ShadowSoftness
            Lighting.Ambient = EterniumState.rtxOrig.Ambient
            EterniumState.rtxOrig = nil
        end
        return
    end
    if not EterniumState.rtxOrig then
        EterniumState.rtxOrig = {
            Brightness = Lighting.Brightness,
            ColorShift_Bottom = Lighting.ColorShift_Bottom,
            ColorShift_Top = Lighting.ColorShift_Top,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            ClockTime = Lighting.ClockTime,
            FogColor = Lighting.FogColor,
            FogEnd = Lighting.FogEnd,
            FogStart = Lighting.FogStart,
            ExposureCompensation = Lighting.ExposureCompensation,
            ShadowSoftness = Lighting.ShadowSoftness,
            Ambient = Lighting.Ambient,
        }
    end
    local bloom = Instance.new("BloomEffect")
    bloom.Name = "Bloom (RTX Shaders)"
    bloom.Intensity = 0.1
    bloom.Threshold = 0
    bloom.Size = 100
    bloom.Parent = Lighting
    local tropic = Instance.new("Sky")
    tropic.Name = "Tropic (RTX Shaders)"
    tropic.SkyboxUp = "http://www.roblox.com/asset/?id=169210149"
    tropic.SkyboxLf = "http://www.roblox.com/asset/?id=169210133"
    tropic.SkyboxBk = "http://www.roblox.com/asset/?id=169210090"
    tropic.SkyboxFt = "http://www.roblox.com/asset/?id=169210121"
    tropic.StarCount = 100
    tropic.SkyboxDn = "http://www.roblox.com/asset/?id=169210108"
    tropic.SkyboxRt = "http://www.roblox.com/asset/?id=169210143"
    tropic.Parent = bloom
    local sunset = Instance.new("Sky")
    sunset.Name = "Sunset (RTX Shaders)"
    sunset.SkyboxUp = "rbxassetid://323493360"
    sunset.SkyboxLf = "rbxassetid://323494252"
    sunset.SkyboxBk = "rbxassetid://323494035"
    sunset.SkyboxFt = "rbxassetid://323494130"
    sunset.SkyboxDn = "rbxassetid://323494368"
    sunset.SunAngularSize = 14
    sunset.SkyboxRt = "rbxassetid://323494067"
    sunset.Parent = Lighting
    Lighting.Brightness = 2.14
    Lighting.ColorShift_Bottom = Color3.fromRGB(11, 0, 20)
    Lighting.ColorShift_Top = Color3.fromRGB(240, 127, 14)
    Lighting.OutdoorAmbient = Color3.fromRGB(34, 0, 49)
    Lighting.ClockTime = 6.7
    Lighting.FogColor = Color3.fromRGB(94, 76, 106)
    Lighting.FogEnd = 1000
    Lighting.FogStart = 0
    Lighting.ExposureCompensation = 0.24
    Lighting.ShadowSoftness = 0
    Lighting.Ambient = Color3.fromRGB(59, 33, 27)
end

local SKYBOXES = {
    Sunset = { Bk = "http://www.roblox.com/asset/?id=458016711", Dn = "http://www.roblox.com/asset/?id=458016826", Ft = "http://www.roblox.com/asset/?id=458016532", Lf = "http://www.roblox.com/asset/?id=458016655", Rt = "http://www.roblox.com/asset/?id=458016782", Up = "http://www.roblox.com/asset/?id=458016792" },
    Night = { Bk = "rbxassetid://48020371", Dn = "rbxassetid://48020144", Ft = "rbxassetid://48020234", Lf = "rbxassetid://48020211", Rt = "rbxassetid://48020254", Up = "rbxassetid://48020383" },
    Minecraft = { Bk = "rbxassetid://1876545003", Dn = "rbxassetid://1876544331", Ft = "rbxassetid://1876542941", Lf = "rbxassetid://1876543392", Rt = "rbxassetid://1876543764", Up = "rbxassetid://1876544642" },
    Evening = { Bk = "http://www.roblox.com/asset/?id=7950569153", Dn = "http://www.roblox.com/asset/?id=7950570785", Ft = "http://www.roblox.com/asset/?id=7950572449", Lf = "http://www.roblox.com/asset/?id=7950573918", Rt = "http://www.roblox.com/asset/?id=7950575055", Up = "http://www.roblox.com/asset/?id=7950627627" },
    Purple = { Bk = "rbxassetid://159454299", Dn = "rbxassetid://159454296", Ft = "rbxassetid://159454293", Lf = "rbxassetid://159454286", Rt = "rbxassetid://159454300", Up = "rbxassetid://159454288" },
    Pink = { Bk = "rbxassetid://271042516", Dn = "rbxassetid://271077243", Ft = "rbxassetid://271042556", Lf = "rbxassetid://271042310", Rt = "rbxassetid://271042467", Up = "rbxassetid://271077958" },
    Chill = { Bk = "rbxassetid://5084575798", Dn = "rbxassetid://5084575916", Ft = "rbxassetid://5103949679", Lf = "rbxassetid://5103948542", Rt = "rbxassetid://5103948784", Up = "rbxassetid://5084576400" },
}
local function applySky()
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if EterniumVisualSettings.SkyOn then
        if not EterniumState.skyOrig then
            if sky then
                EterniumState.skyOrig = { Bk = sky.SkyboxBk, Dn = sky.SkyboxDn, Ft = sky.SkyboxFt, Lf = sky.SkyboxLf, Rt = sky.SkyboxRt, Up = sky.SkyboxUp }
            end
        end
        if not sky then
            sky = Instance.new("Sky")
            sky.Parent = Lighting
            EterniumState.skyCreated = sky
        end
        local data = SKYBOXES[EterniumVisualSettings.SkyType]
        if data then
            sky.SkyboxBk = data.Bk
            sky.SkyboxDn = data.Dn
            sky.SkyboxFt = data.Ft
            sky.SkyboxLf = data.Lf
            sky.SkyboxRt = data.Rt
            sky.SkyboxUp = data.Up
        end
    else
        if EterniumState.skyCreated and EterniumState.skyCreated.Parent then
            EterniumState.skyCreated:Destroy()
        elseif EterniumState.skyOrig and sky then
            sky.SkyboxBk = EterniumState.skyOrig.Bk
            sky.SkyboxDn = EterniumState.skyOrig.Dn
            sky.SkyboxFt = EterniumState.skyOrig.Ft
            sky.SkyboxLf = EterniumState.skyOrig.Lf
            sky.SkyboxRt = EterniumState.skyOrig.Rt
            sky.SkyboxUp = EterniumState.skyOrig.Up
        end
        EterniumState.skyCreated = nil
        EterniumState.skyOrig = nil
    end
end

local WEATHER_CONFIGS = {
    Rain = { BaseRate = 1500, Texture = "rbxassetid://1822883048", Speed = NumberRange.new(120, 180), Lifetime = NumberRange.new(2.5, 3.5), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(0.5, 0.9), NumberSequenceKeypoint.new(1, 0.7) }), SpreadAngle = Vector2.new(12, 12), Acceleration = Vector3.new(0, -30, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 1) }), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.3, LightInfluence = 0.4 },
    Snow = { BaseRate = 150, Texture = "rbxassetid://605668174", SpreadAngle = Vector2.new(40, 40), Speed = NumberRange.new(8, 20), Lifetime = NumberRange.new(12, 18), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.5, 0.9), NumberSequenceKeypoint.new(1, 0.7) }), Rotation = NumberRange.new(-180, 180), RotSpeed = NumberRange.new(-60, 60), Acceleration = Vector3.new(0, -6, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.8, 0.4), NumberSequenceKeypoint.new(1, 1) }), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.4, LightInfluence = 0.3 },
    LightRain = { BaseRate = 600, Texture = "rbxasset://textures/particles/sparkles_main.dds", Speed = NumberRange.new(70, 110), Lifetime = NumberRange.new(3, 4), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.5, 0.4), NumberSequenceKeypoint.new(1, 0.3) }), SpreadAngle = Vector2.new(8, 8), Acceleration = Vector3.new(0, -18, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.7, 0.5), NumberSequenceKeypoint.new(1, 1) }), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.5, LightInfluence = 0.3 },
}
local function applyWeather()
    if EterniumState.weatherPart then EterniumState.weatherPart:Destroy(); EterniumState.weatherPart = nil end
    if EterniumState.weatherEmitter then EterniumState.weatherEmitter:Destroy(); EterniumState.weatherEmitter = nil end
    if EterniumState.weatherConn then EterniumState.weatherConn:Disconnect(); EterniumState.weatherConn = nil end
    if not EterniumVisualSettings.WeatherOn then return end
    local part = Instance.new("Part")
    part.Size = Vector3.new(200, 1, 200)
    part.CanCollide = false
    part.Massless = true
    part.CastShadow = false
    part.Transparency = 1
    part.Anchored = true
    part.Name = "WeatherPart"
    part.Parent = workspace
    EterniumState.weatherPart = part
    local cfg = WEATHER_CONFIGS[EterniumVisualSettings.WeatherType]
    if not cfg then return end
    local emitter = Instance.new("ParticleEmitter")
    emitter.Parent = part
    emitter.Color = ColorSequence.new(EterniumVisualSettings.WeatherColor)
    emitter.Rate = cfg.BaseRate * EterniumVisualSettings.WeatherIntensity
    emitter.LightEmission = 0
    emitter.ZOffset = -1
    for k, v in pairs(cfg) do
        if k ~= "BaseRate" then
            pcall(function() emitter[k] = v end)
        end
    end
    EterniumState.weatherEmitter = emitter
    EterniumState.weatherConn = RunService.Heartbeat:Connect(function()
        if not EterniumState.weatherPart or not EterniumState.weatherPart.Parent then return end
        local hrp = getRootPart()
        local cam = workspace.CurrentCamera
        if hrp then
            EterniumState.weatherPart.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y + 50, hrp.Position.Z)
        elseif cam then
            EterniumState.weatherPart.CFrame = cam.CFrame * CFrame.new(0, 50, 0)
        end
    end)
end

local drawingNew = EterniumExecutorCapabilities.Get("Drawing.new")
if EterniumExecutorCapabilities.IsAvailable("Drawing API") then
    local probeOk, probe = pcall(drawingNew, "Line")
    if probeOk and probe ~= nil then
        pcall(function()
            local remove = probe.Remove
            local destroy = probe.Destroy
            if type(remove) == "function" then
                remove(probe)
            elseif type(destroy) == "function" then
                destroy(probe)
            end
        end)
    else
        EterniumExecutorCapabilities.SetResult("Drawing API", false, "Drawing.new failed its availability test")
    end
end

local function applyCrosshair()
    for _, l in ipairs(EterniumState.crossLines) do pcall(function() l:Remove() end) end
    for _, o in ipairs(EterniumState.crossOutlines) do pcall(function() o:Remove() end) end
    EterniumState.crossLines = {}
    EterniumState.crossOutlines = {}
    if EterniumState.crossConn then EterniumState.crossConn:Disconnect(); EterniumState.crossConn = nil end
    if not EterniumVisualSettings.Crosshair then
        UserInputService.MouseIconEnabled = true
        return
    end
    if not EterniumExecutorCapabilities.IsAvailable("Drawing API") or type(drawingNew) ~= "function" then
        EterniumUI:Notify({ Title = "Visuals", Content = "Crosshair is unavailable: " .. EterniumExecutorCapabilities.MissingText("Drawing API"), Style = "Warning", Duration = 3 })
        EterniumVisualSettings.Crosshair = false
        UserInputService.MouseIconEnabled = true
        return
    end
    UserInputService.MouseIconEnabled = false
    local createFailed = false
    for i = 1, 4 do
        local outlineOk, outline = pcall(drawingNew, "Line")
        local lineOk, line = pcall(drawingNew, "Line")
        if not outlineOk or not lineOk or not outline or not line then
            createFailed = true
            if outline then pcall(function() outline:Remove() end) end
            if line then pcall(function() line:Remove() end) end
            break
        end
        local configured = pcall(function()
            outline.Thickness = 3
            outline.Color = Color3.fromRGB(0, 0, 0)
            outline.Transparency = 1
            outline.Visible = true
            line.Thickness = 1.5
            line.Color = EterniumVisualSettings.CrosshairColor
            line.Transparency = 1
            line.Visible = true
        end)
        if not configured then
            createFailed = true
            pcall(function() outline:Remove() end)
            pcall(function() line:Remove() end)
            break
        end
        table.insert(EterniumState.crossOutlines, outline)
        table.insert(EterniumState.crossLines, line)
    end
    if createFailed then
        for _, item in ipairs(EterniumState.crossLines) do pcall(function() item:Remove() end) end
        for _, item in ipairs(EterniumState.crossOutlines) do pcall(function() item:Remove() end) end
        EterniumState.crossLines = {}
        EterniumState.crossOutlines = {}
        EterniumExecutorCapabilities.SetResult("Drawing API", false, "Drawing.new failed while creating crosshair lines")
        EterniumVisualSettings.Crosshair = false
        UserInputService.MouseIconEnabled = true
        EterniumUI:Notify({ Title = "Visuals", Content = "Crosshair could not be created by this executor.", Style = "Warning", Duration = 3 })
        return
    end
    EterniumState.crossConn = RunService.RenderStepped:Connect(function()
        if not EterniumVisualSettings.Crosshair or #EterniumState.crossLines < 4 then return end
        local mouse = UserInputService:GetMouseLocation()
        EterniumState.crossRot = EterniumState.crossRot + math.rad(2)
        if EterniumState.crossRot >= math.pi * 2 then EterniumState.crossRot = 0 end
        local gap = 6
        local size = 12
        local dirs = {
            { from = Vector2.new(0, -gap - size), to = Vector2.new(0, -gap) },
            { from = Vector2.new(0, gap), to = Vector2.new(0, gap + size) },
            { from = Vector2.new(-gap - size, 0), to = Vector2.new(-gap, 0) },
            { from = Vector2.new(gap, 0), to = Vector2.new(gap + size, 0) },
        }
        local cosR = math.cos(EterniumState.crossRot)
        local sinR = math.sin(EterniumState.crossRot)
        for i = 1, 4 do
            local ff = dirs[i].from + mouse
            local tt = dirs[i].to + mouse
            local rf = Vector2.new(mouse.X + (ff.X - mouse.X) * cosR - (ff.Y - mouse.Y) * sinR, mouse.Y + (ff.X - mouse.X) * sinR + (ff.Y - mouse.Y) * cosR)
            local rt = Vector2.new(mouse.X + (tt.X - mouse.X) * cosR - (tt.Y - mouse.Y) * sinR, mouse.Y + (tt.X - mouse.X) * sinR + (tt.Y - mouse.Y) * cosR)
            if EterniumState.crossOutlines[i] then
                EterniumState.crossOutlines[i].From = rf
                EterniumState.crossOutlines[i].To = rt
            end
            if EterniumState.crossLines[i] then
                EterniumState.crossLines[i].From = rf
                EterniumState.crossLines[i].To = rt
            end
        end
    end)
end

local function stopToolSpin()
    if EterniumState.spinConn then EterniumState.spinConn:Disconnect(); EterniumState.spinConn = nil end
    local char = LocalPlayer.Character
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool and EterniumState.spinGrip then
            tool.Grip = EterniumState.spinGrip
            EterniumState.spinGrip = nil
        end
    end
end
local function startToolSpin()
    stopToolSpin()
    if not EterniumVisualSettings.ToolSpin then return end
    local angle = 0
    local elapsed = 0
    EterniumState.spinConn = RunService.Heartbeat:Connect(function(dt)
        local char = LocalPlayer.Character
        if not char then return end
        local tool = char:FindFirstChildOfClass("Tool")
        if not tool then return end
        if not EterniumState.spinGrip then EterniumState.spinGrip = tool.Grip end
        elapsed = elapsed + dt
        if EterniumVisualSettings.ToolSpinMode == 1 then
            angle = angle + (360 * EterniumVisualSettings.ToolSpinSpeed) * dt
            if angle >= 360 then angle = angle - 360 end
            tool.Grip = EterniumState.spinGrip * CFrame.Angles(math.rad(angle), 0, 0)
        elseif EterniumVisualSettings.ToolSpinMode == 2 then
            angle = angle - (360 * EterniumVisualSettings.ToolSpinSpeed) * dt
            if angle <= -360 then angle = angle + 360 end
            tool.Grip = EterniumState.spinGrip * CFrame.Angles(math.rad(angle), 0, 0)
        else
            local period = 2 / EterniumVisualSettings.ToolSpinSpeed
            local t = (elapsed % period) / period
            local x = 1.70158 * 1.525
            local h = t * 2
            local eased
            if h < 1 then
                eased = 0.5 * (h * h * ((x + 1) * h - x))
            else
                h = h - 2
                eased = 0.5 * (h * h * ((x + 1) * h + x) + 2)
            end
            local swing = math.sin(eased * math.pi * 2) * 180
            tool.Grip = EterniumState.spinGrip * CFrame.Angles(math.rad(swing), 0, 0)
        end
    end)
end
local function bindToolSpin(char)
    if not char then return end
    char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") and EterniumVisualSettings.ToolSpin then
            EterniumState.spinGrip = nil
            task.wait(0.1)
            startToolSpin()
        end
    end)
    char.ChildRemoved:Connect(function(child)
        if child:IsA("Tool") then EterniumState.spinGrip = nil end
    end)
end

local function applyFFTools()
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not EterniumVisualSettings.FFTools then
        for part, data in pairs(EterniumState.ffToolOrig) do
            if part and part.Parent then
                part.Material = data.Material
                part.Color = data.Color
            end
        end
        EterniumState.ffToolOrig = {}
        return
    end
    if not tool then return end
    for _, part in ipairs(tool:GetDescendants()) do
        if part:IsA("BasePart") or part:IsA("MeshPart") then
            if not EterniumState.ffToolOrig[part] then
                EterniumState.ffToolOrig[part] = { Material = part.Material, Color = part.Color }
            end
            part.Material = Enum.Material.ForceField
            part.Color = EterniumVisualSettings.FFToolsColor
        end
    end
end

local TEXTURE_THEMES = {
    minecraft = {
        { "Wood", "128754006217410" }, { "WoodPlanks", "8676581022" }, { "Brick", "8139086777" }, { "Cobblestone", "17874801808" },
        { "Concrete", "9405731606" }, { "DiamondPlate", "14197861013" }, { "Fabric", "9744916443" }, { "Granite", "4714662147" },
        { "Grass", "9267183930" }, { "Ice", "11413423466" }, { "Marble", "14974016515" }, { "Metal", "14524282848" },
        { "Sand", "11119324718" }, { "Slate", "7801228489" },
    },
    playboi = {
        { "Wood", "14784281899" }, { "WoodPlanks", "14784281899" }, { "Brick", "12647798329" }, { "Cobblestone", "12647798329" },
        { "Concrete", "12647798329" }, { "DiamondPlate", "128808789797567" }, { "Fabric", "128808789797567" }, { "Granite", "4722586771" },
        { "Grass", "17303981964" }, { "Ice", "17303981964" }, { "Marble", "17303981964" }, { "Metal", "114917525242362" },
        { "Sand", "114917525242362" }, { "Slate", "114917525242362" },
    },
    icey = {
        { "Wood", "5933003775" }, { "WoodPlanks", "5933003775" }, { "Brick", "17295828838" }, { "Cobblestone", "11760888310" },
        { "Concrete", "109017797659108" }, { "DiamondPlate", "11760888310" }, { "Fabric", "140018484507153" }, { "Granite", "16833201065" },
        { "Grass", "140018484507153" }, { "Ice", "1090177976591089" }, { "Marble", "62967586" }, { "Metal", "11760888310" },
        { "Sand", "16833201065" }, { "Slate", "7397414089" },
    },
}
local function clearTextures()
    for _, obj in ipairs(EterniumState.texObjects) do pcall(function() obj:Destroy() end) end
    EterniumState.texObjects = {}
    for _, mat in ipairs(Enum.Material:GetEnumItems()) do
        pcall(function() MaterialService:SetBaseMaterialOverride(mat, "") end)
    end
end
local function applyTextures()
    clearTextures()
    if not EterniumVisualSettings.Textures then return end
    local theme = TEXTURE_THEMES[EterniumVisualSettings.TextureTheme]
    if not theme then return end
    for _, entry in ipairs(theme) do
        local matName = entry[1]
        local id = entry[2]
        if not id:find("rbxassetid://") and not id:find("http") then
            id = "rbxassetid://" .. id
        end
        pcall(function()
            local variant = Instance.new("MaterialVariant")
            variant.Name = "Texture_" .. matName
            variant.BaseMaterial = Enum.Material[matName]
            variant.ColorMap = id
            variant.NormalMap = id
            variant.RoughnessMap = id
            variant.MetalnessMap = id
            variant.StudsPerTile = 5
            variant.Parent = MaterialService
            table.insert(EterniumState.texObjects, variant)
            MaterialService:SetBaseMaterialOverride(Enum.Material[matName], variant.Name)
        end)
    end
end

local LIGHT_DEFAULTS = { Ambient = nil, FogColor = nil, ClockTime = nil }
local function startLightLoop()
    if EterniumState.lightConn then return end
    if LIGHT_DEFAULTS.Ambient == nil then
        LIGHT_DEFAULTS.Ambient = Lighting.Ambient
        LIGHT_DEFAULTS.FogColor = Lighting.FogColor
        LIGHT_DEFAULTS.ClockTime = Lighting.ClockTime
    end
    EterniumState.lightConn = RunService.Heartbeat:Connect(function()
        if not EterniumVisualSettings.LightOn then return end
        if EterniumVisualSettings.AmbientOn then Lighting.Ambient = EterniumVisualSettings.AmbientColor end
        if EterniumVisualSettings.TimeOn then Lighting.ClockTime = EterniumVisualSettings.TimeValue end
    end)
end
local function stopLightLoop()
    if EterniumState.lightConn then EterniumState.lightConn:Disconnect(); EterniumState.lightConn = nil end
    if LIGHT_DEFAULTS.Ambient then
        Lighting.Ambient = LIGHT_DEFAULTS.Ambient
        Lighting.FogColor = LIGHT_DEFAULTS.FogColor
        Lighting.ClockTime = LIGHT_DEFAULTS.ClockTime
    end
    if EterniumState.ccEffect then EterniumState.ccEffect:Destroy(); EterniumState.ccEffect = nil end
end
local function applyCC()
    if EterniumState.ccEffect then EterniumState.ccEffect:Destroy(); EterniumState.ccEffect = nil end
    if not EterniumVisualSettings.CCOn then return end
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "CustomColorCorrection"
    cc.Parent = Lighting
    cc.Saturation = EterniumVisualSettings.CCSat
    cc.Contrast = EterniumVisualSettings.CCCon
    cc.Brightness = EterniumVisualSettings.CCBri
    cc.Enabled = true
    EterniumState.ccEffect = cc
end

local function restoreNormalGravity()
    local hrp = getRootPart()
    if not hrp then return end
    local g = hrp:FindFirstChild("FarmGravity")
    if g then g:Destroy() end
    local p = hrp:FindFirstChild("FarmPose")
    if p then p:Destroy() end
    local att = hrp:FindFirstChild("FarmHoldAttachment")
    if att then att:Destroy() end
end
local function addFarmGravity()
    local hrp = getRootPart()
    if not hrp then return end
    restoreNormalGravity()
    local att = Instance.new("Attachment")
    att.Name = "FarmHoldAttachment"
    att.Parent = hrp
    local hold = Instance.new("LinearVelocity")
    hold.Name = "FarmGravity"
    hold.Attachment0 = att
    hold.RelativeTo = Enum.ActuatorRelativeTo.World
    hold.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    hold.ForceLimitsEnabled = false
    hold.VectorVelocity = Vector3.zero
    hold.Parent = hrp
    local pose = Instance.new("AlignOrientation")
    pose.Name = "FarmPose"
    pose.Attachment0 = att
    pose.Mode = Enum.OrientationAlignmentMode.OneAttachment
    pose.CFrame = CFrame.Angles(math.rad(90), 0, 0)
    pose.RigidityEnabled = true
    pose.Parent = hrp
end
local function farmRestoreParts()
    if next(EterniumState.farm.orig) == nil then return end
    local char = LocalPlayer.Character
    if not char then EterniumState.farm.orig = {}; return end
    for part, data in pairs(EterniumState.farm.orig) do
        if part and part.Parent then
            part.CanCollide = data.CanCollide
            part.Massless = data.Massless
        end
    end
    EterniumState.farm.orig = {}
end
local function farmStopNoclip()
    if EterniumState.farm.noclipConn then EterniumState.farm.noclipConn:Disconnect(); EterniumState.farm.noclipConn = nil end
end
local function farmStartNoclip()
    if EterniumState.farm.noclipConn then return end
    EterniumState.farm.noclipConn = RunService.Stepped:Connect(function()
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end)
end
