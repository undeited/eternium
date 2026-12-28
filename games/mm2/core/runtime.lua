local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local MaterialService = game:GetService("MaterialService")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    local PlayerWaitDeadline = tick() + 15
    repeat
        task.wait(0.1)
        LocalPlayer = Players.LocalPlayer
    until LocalPlayer or tick() >= PlayerWaitDeadline
end
if not LocalPlayer then
    error("Eternium could not initialize Murder Mystery 2 because Roblox did not provide the local player within 15 seconds. Rejoin the game and run Eternium again.", 0)
end

local function getExecutorPath(source, path)
    local current = source
    for segment in string.gmatch(tostring(path), "[^%.]+") do
        if current == nil then return nil end
        local ok, value = pcall(function() return current[segment] end)
        if not ok then return nil end
        current = value
    end
    return current
end

local function getExecutorValue(path)
    local environment
    pcall(function()
        if type(getgenv) == "function" then
            local result = getgenv()
            if type(result) == "table" then environment = result end
        end
    end)
    local value = getExecutorPath(environment, path)
    if value == nil then value = getExecutorPath(_G, path) end
    if value == nil and type(getfenv) == "function" then
        local ok, result = pcall(getfenv, 0)
        if ok and type(result) == "table" then value = getExecutorPath(result, path) end
    end
    return value
end

local EterniumExecutorCapabilities = { Features = {} }
function EterniumExecutorCapabilities.Get(path)
    return getExecutorValue(path)
end
function EterniumExecutorCapabilities.Check(required)
    local missing = {}
    for _, item in ipairs(required or {}) do
        if type(item) == "table" then
            local available = false
            for _, alternative in ipairs(item) do
                if type(getExecutorValue(alternative)) == "function" then
                    available = true
                    break
                end
            end
            if not available then missing[#missing + 1] = table.concat(item, " / ") end
        elseif type(getExecutorValue(item)) ~= "function" then
            missing[#missing + 1] = tostring(item)
        end
    end
    return #missing == 0, missing
end
function EterniumExecutorCapabilities.Register(name, required, description, optional)
    local supported, missing = EterniumExecutorCapabilities.Check(required)
    local optionalMissing = {}
    for _, item in ipairs(optional or {}) do
        if type(getExecutorValue(item)) ~= "function" then optionalMissing[#optionalMissing + 1] = item end
    end
    local feature = {
        Name = name,
        Supported = supported,
        Missing = missing,
        OptionalMissing = optionalMissing,
        Description = description or "",
    }
    EterniumExecutorCapabilities.Features[name] = feature
    return supported, feature
end
function EterniumExecutorCapabilities.IsAvailable(name)
    local feature = EterniumExecutorCapabilities.Features[name]
    return feature ~= nil and feature.Supported == true
end
function EterniumExecutorCapabilities.MissingText(name)
    local feature = EterniumExecutorCapabilities.Features[name]
    return feature and table.concat(feature.Missing, ", ") or ""
end
function EterniumExecutorCapabilities.SetResult(name, supported, reason)
    local feature = EterniumExecutorCapabilities.Features[name]
    if not feature then return end
    feature.Supported = supported == true
    if not feature.Supported and reason then
        feature.Missing = { tostring(reason) }
    end
end
function EterniumExecutorCapabilities.Report()
    local names = {}
    for name in pairs(EterniumExecutorCapabilities.Features) do names[#names + 1] = name end
    table.sort(names)
    local lines = {}
    for _, name in ipairs(names) do
        local feature = EterniumExecutorCapabilities.Features[name]
        local status = feature.Supported and "Available" or ("Unavailable: " .. table.concat(feature.Missing, ", "))
        if #feature.OptionalMissing > 0 then
            status = status .. " | Optional missing: " .. table.concat(feature.OptionalMissing, ", ")
        end
        if feature.Description ~= "" then status = status .. " (" .. feature.Description .. ")" end
        lines[#lines + 1] = name .. ": " .. status
    end
    return #lines > 0 and table.concat(lines, "\n") or "No executor-specific requirements were registered."
end

EterniumExecutorCapabilities.Register("Silent Aim", {
    "hookmetamethod", "newcclosure", "checkcaller", "getnamecallmethod",
}, "Requires namecall hooks to redirect shot requests.")
EterniumExecutorCapabilities.Register("Touch Simulation", {
    "firetouchinterest",
}, "Required for coin collection and dropped-gun pickup.")
EterniumExecutorCapabilities.Register("Drawing API", {
    "Drawing.new",
}, "Required for the custom crosshair.")

local ETERNIUM_VERSION = EterniumUI.Version or "unknown"
local eterniumClosing = false

local EterniumAimSettings = { Bone = "Head", AutoFire = false, WallCheck = true, FOVCircle = false, FOVRadius = 120, AutoKill = false, AutoKillEveryone = false, AutoThrow = false }
local EterniumVisualSettings = {
    ForceField = false, ForceFieldColor = Color3.fromRGB(0, 170, 255),
    AuraOn = false, AuraSel = {},
    KillEffect = false, KillEffectColor = Color3.fromRGB(255, 0, 0),
    ChinaHat = false, ChinaHatColor = Color3.fromRGB(255, 123, 123),
    Korblox = false,
    Korblox2 = false,
    RTX = false, SkyOn = false, SkyType = "Sunset",
    WeatherOn = false, WeatherType = "LightRain", WeatherIntensity = 1, WeatherColor = Color3.fromRGB(200, 200, 255),
    Crosshair = false, CrosshairColor = Color3.fromRGB(255, 255, 255),
    ToolSpin = false, ToolSpinMode = 1, ToolSpinSpeed = 1,
    FFTools = false, FFToolsColor = Color3.fromRGB(255, 0, 255),
    Textures = false, TextureTheme = "minecraft",
    RemoveKnifeParticles = false,
    LightOn = false, AmbientOn = false, AmbientColor = Color3.fromRGB(255, 123, 123),
    TimeOn = false, TimeValue = 12,
    CCOn = false, CCSat = 0, CCCon = 0, CCBri = 0,
}
local EterniumESPSettings = {
    PlayerESP = false, PlayerESPRoles = { Murderer = true, Sheriff = true, Innocent = true, Hero = true },
    NameESP = false, NameRoles = { Murderer = true, Sheriff = true, Innocent = true, Hero = true },
    Box2D = false, DisplayName = false, Username = true, Avatar = false,
    Gun = false, Trap = false,
    Coin = false, CoinColor = Color3.fromRGB(255, 215, 0),
}
local ROLE_COLORS = {
    Murderer = Color3.fromRGB(255, 0, 0),
    Sheriff = Color3.fromRGB(0, 132, 255),
    Hero = Color3.fromRGB(255, 200, 0),
    Innocent = Color3.fromRGB(56, 255, 112),
}
local EterniumMiscSettings = { InfJump = false, AntiAFK = false, AutoGun = false, SilentAim = false, AntiVoid = false, AutoRejoin = false }
local EterniumMovementSettings = { Noclip = false, Fly = false, WalkSpeed = 16, JumpPower = 50, FlySpeed = 40 }
local EterniumFarmSettings = { On = false, Type = nil, ResetBag = false, ResetMurderer = false, ResetSheriff = false, HopBag = false, ShootBag = false, KillAllBag = false }

local FARM_SPEED = 20
local FARM_DEPTH = 4

local refreshESP, stopFarming

local EterniumState = {
    roleCache = {}, murdererCache = { plr = nil, time = 0 }, roundActive = false,
    fadeConn = nil, noclipConn = nil, afkConn = nil,
    flyConn = nil, flyBV = nil, flyBG = nil, flyUpUntil = nil,
    fireConn = nil, killConn = nil, throwConn = nil,
    voidConn = nil, safeCF = nil,
    fovGui = nil,
    killAllAura = { active = false }, autoKillEveryoneToken = 0,
    highlights = {}, tags = {}, gunHL = nil, gunBB = nil, itemHLs = { Coin = {} }, trapHLs = {},
    oldNamecall = nil,
    ffOrig = {}, auraAssets = {}, auraParts = {},
    hatParts = {}, killConns = {}, listenerConns = {},
    rtxOrig = nil, skyOrig = nil,
    weatherPart = nil, weatherEmitter = nil, weatherConn = nil,
    crossLines = {}, crossOutlines = {}, crossConn = nil, crossRot = 0,
    spinConn = nil, spinGrip = nil,
    ffToolOrig = {},
    texObjects = {},
    ccEffect = nil, lightConn = nil,
    accessoryRemoval = { character = nil, connection = nil, detached = {} },
    korbloxState = { character = nil, humanoid = nil, kind = nil, applied = false, r6Created = {}, r6Detached = {}, r15Originals = {}, r15Replacements = {}, r6Target = nil, r6TargetLocalTransparency = nil },
    korbloxToken = 0,
    farm = { active = false, laid = false, tween = nil, holdConn = nil, noclipConn = nil, orig = {}, collected = 0, total = 0, allDone = false, seen = false, bagBusy = false, startTime = 0, container = nil, containerCheck = 0, coinId = nil, done = setmetatable({}, { __mode = "k" }) },
}

local rejoinState = { Pending = false, CooldownUntil = 0, RequestId = 0, Started = false }

local function finishRejoinAttempt(errorMessage)
    if not rejoinState.Pending then return end
    rejoinState.Pending = false
    rejoinState.Started = false
    rejoinState.CooldownUntil = tick() + 2
    if errorMessage then
        EterniumUI:Notify({ Title = "Rejoin", Content = "Roblox rejected the teleport: " .. tostring(errorMessage), Style = "Error", Duration = 4 })
    end
end

local function requestRejoin(useCurrentServer)
    local now = tick()
    if rejoinState.Pending or now < rejoinState.CooldownUntil then
        EterniumUI:Notify({ Title = "Rejoin", Content = "A rejoin is already being processed.", Style = "Warning", Duration = 3 })
        return false
    end

    local placeId = game.PlaceId
    if type(placeId) ~= "number" or placeId <= 0 then
        EterniumUI:Notify({ Title = "Rejoin", Content = "Could not identify the current Roblox place.", Style = "Error", Duration = 4 })
        return false
    end

    if useCurrentServer ~= false and (not LocalPlayer or type(game.JobId) ~= "string" or game.JobId == "") then
        EterniumUI:Notify({ Title = "Rejoin", Content = "Could not identify the current server.", Style = "Error", Duration = 4 })
        return false
    end

    rejoinState.Pending = true
    rejoinState.Started = false
    rejoinState.RequestId = rejoinState.RequestId + 1
    local requestId = rejoinState.RequestId
    local ok, err = pcall(function()
        if useCurrentServer == false then
            TeleportService:Teleport(placeId)
        else
            TeleportService:TeleportToPlaceInstance(placeId, game.JobId, LocalPlayer)
        end
    end)

    if not ok then
        finishRejoinAttempt(err)
        return false
    end

    task.delay(20, function()
        if rejoinState.Pending and rejoinState.RequestId == requestId and not rejoinState.Started then
            finishRejoinAttempt("The teleport did not start. Please try again.")
        end
    end)

    return true
end

local rejoinFailureConnection = TeleportService.TeleportInitFailed:Connect(function(player, result, errorMessage)
    if player == LocalPlayer then
        finishRejoinAttempt(errorMessage or result)
    end
end)
table.insert(EterniumState.listenerConns, rejoinFailureConnection)

local rejoinStateConnection
local teleportSignalOk, teleportSignal = pcall(function()
    return LocalPlayer.OnTeleport
end)
if teleportSignalOk and teleportSignal then
    local connectOk, connection = pcall(function()
        return teleportSignal:Connect(function(state)
            if state == Enum.TeleportState.Started or state == Enum.TeleportState.WaitingForServer or state == Enum.TeleportState.InProgress then
                rejoinState.Started = true
            elseif state == Enum.TeleportState.Failed then
                finishRejoinAttempt("Roblox could not start the teleport.")
            end
        end)
    end)
    if connectOk then rejoinStateConnection = connection end
end
if rejoinStateConnection then
    table.insert(EterniumState.listenerConns, rejoinStateConnection)
end

local function getRootPart()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function getLocalHumanoid()
    local c = LocalPlayer.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end
local originalHumanoidSettings = {}
do
    local humanoid = getLocalHumanoid()
    if humanoid then
        originalHumanoidSettings.WalkSpeed = humanoid.WalkSpeed
        originalHumanoidSettings.JumpPower = humanoid.JumpPower
        originalHumanoidSettings.UseJumpPower = humanoid.UseJumpPower
        originalHumanoidSettings.PlatformStand = humanoid.PlatformStand
        originalHumanoidSettings.FallingDown = humanoid:GetStateEnabled(Enum.HumanoidStateType.FallingDown)
        originalHumanoidSettings.Ragdoll = humanoid:GetStateEnabled(Enum.HumanoidStateType.Ragdoll)
        originalHumanoidSettings.Seated = humanoid:GetStateEnabled(Enum.HumanoidStateType.Seated)
    end
end
local originalMouseIconEnabled = UserInputService.MouseIconEnabled
local S_flyControls
local S_flyControlsTried = false
local function flyControls()
    if S_flyControls then return S_flyControls end
    if S_flyControlsTried then return nil end
    local ok, module = pcall(function()
        local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
        if not scripts then return nil end
        S_flyControlsTried = true
        local req = require
        return req(scripts:WaitForChild("PlayerModule", 3))
    end)
    if ok and type(module) == "table" then
        local okGet, controls = pcall(function() return module:GetControls() end)
        if okGet and controls then S_flyControls = controls end
    end
    return S_flyControls
end
local function flyMoveVector()
    local cam = workspace.CurrentCamera
    if not cam then return Vector3.zero end
    local mv = Vector3.zero
    local controls = flyControls()
    if controls then
        local ok, v = pcall(function() return controls:GetMoveVector() end)
        if ok and typeof(v) == "Vector3" and v.Magnitude > 0.01 then
            mv = cam.CFrame:VectorToWorldSpace(v)
        end
    end
    if mv.Magnitude <= 0.01 then
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then mv = mv + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then mv = mv - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then mv = mv - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then mv = mv + cam.CFrame.RightVector end
    end
    if mv.Magnitude <= 0.01 then
        local hum = getLocalHumanoid()
        if hum and hum.MoveDirection.Magnitude > 0.05 then
            mv = hum.MoveDirection
        end
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space)
        or UserInputService:IsKeyDown(Enum.KeyCode.ButtonA)
        or (EterniumState.flyUpUntil and tick() < EterniumState.flyUpUntil) then
        mv = mv + Vector3.yAxis
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.ButtonB) then
        mv = mv - Vector3.yAxis
    end
    return mv
end

local function roleFromCache(p)
    local i = EterniumState.roleCache[p.Name]
    return i and i.Role or nil
end
local function hasTool(parent, name)
    if not parent then return false end
    for _, t in ipairs(parent:GetChildren()) do
        if t:IsA("Tool") and t.Name:lower():find(name, 1, true) then return true end
    end
    return false
end
local function scanRole(p)
    local c = p.Character
    local bp = p:FindFirstChildOfClass("Backpack")
    if hasTool(c, "knife") or hasTool(bp, "knife") then return "Murderer" end
    if hasTool(c, "gun") or hasTool(bp, "gun") then return "Sheriff" end
    return nil
end
local function getRole(p)
    local cached = roleFromCache(p)
    if cached then return cached end
    local scanned = scanRole(p)
    if scanned then
        EterniumState.roleCache[p.Name] = { Role = scanned, Dead = false, Source = "tool" }
        return scanned
    end
    return "Innocent"
end
local function isMurderer(p)
    if not p or p == LocalPlayer or not p.Parent then return false end
    local cached = EterniumState.roleCache[p.Name]
    if cached and cached.Dead then return false end
    if cached and cached.Role == "Murderer" then return true end
    local c = p.Character
    local bp = p:FindFirstChildOfClass("Backpack")
    return hasTool(c, "knife") or hasTool(bp, "knife")
end
local function getMurderer()
    local now = tick()
    local c = EterniumState.murdererCache.plr
    if c and c.Parent and c.Character and (now - EterniumState.murdererCache.time) < 0.15 then return c end
    local found = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and isMurderer(p) then found = p; break end
    end
    EterniumState.murdererCache.plr = found
    EterniumState.murdererCache.time = now
    return found
end
local function getSheriff()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and getRole(p) == "Sheriff" then return p end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local c = p.Character
            local bp = p:FindFirstChildOfClass("Backpack")
            if hasTool(c, "gun") or hasTool(bp, "gun") then return p end
        end
    end
    return nil
end
local function isLocalSheriff()
    if roleFromCache(LocalPlayer) == "Sheriff" then return true end
    local c = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    return hasTool(c, "gun") or hasTool(bp, "gun")
end
local function isLocalMurderer()
    if roleFromCache(LocalPlayer) == "Murderer" then return true end
    local c = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    return hasTool(c, "knife") or hasTool(bp, "knife")
end
local function localKnife()
    local c = LocalPlayer.Character
    if not c then return nil end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") and t.Name:lower():find("knife", 1, true) then return t end
    end
    return nil
end
local function targetPart(char)
    if not char then return nil end
    if EterniumAimSettings.Bone == "Head" then return char:FindFirstChild("Head") end
    return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
end
local function gunOrigin()
    local c = LocalPlayer.Character
    if not c then return nil end
    local h = c:FindFirstChild("HumanoidRootPart")
    if not h then return nil end
    local att = h:FindFirstChild("GunRaycastAttachment")
    return att and att.WorldCFrame or h.CFrame
end
local function equippedGun()
    local c = LocalPlayer.Character
    if not c then return nil end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") and t.Name:lower():find("gun", 1, true) then return t end
    end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("gun", 1, true) then
                local h = getLocalHumanoid()
                if h then pcall(function() h:EquipTool(t) end); task.wait(0.1) end
                return c:FindFirstChild(t.Name)
            end
        end
    end
    return nil
end
local function shootRemote(gun)
    if not gun then return nil end
    local direct = gun:FindFirstChild("Shoot")
    if direct and (direct:IsA("RemoteEvent") or direct:IsA("RemoteFunction")) then
        return direct
    end
    for _, name in ipairs({ "ShootGun", "Shoot" }) do
        local found = gun:FindFirstChild(name, true)
        if found and (found:IsA("RemoteFunction") or found:IsA("RemoteEvent")) then
            return found
        end
    end
    return nil
end
local function predict(part, shooterPart)
    if not part then return nil end
    local ok, ping = pcall(function() return LocalPlayer:GetNetworkPing() end)
    if not ok or not ping then ping = 0.05 end
    local relativeVel = part.AssemblyLinearVelocity
    if shooterPart then
        relativeVel = relativeVel - shooterPart.AssemblyLinearVelocity
    end
    return part.Position + relativeVel * (ping * 1.15)
end
local function charFromPart(part)
    local cur = part
    while cur and cur ~= workspace do
        if cur:IsA("Model") then
            local p = Players:GetPlayerFromCharacter(cur)
            if p then return p end
        end
        cur = cur.Parent
    end
    return nil
end
local function pathHit(from, to, tChar)
    local dir = to - from
    local dist = dir.Magnitude
    if dist < 0.5 then return "clear" end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignore = { workspace.CurrentCamera }
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    if tChar then
        for _, part in ipairs(tChar:GetDescendants()) do
            if part:IsA("Accessory") or part:IsA("Accoutrement") then
                table.insert(ignore, part)
            end
        end
    end
    params.FilterDescendantsInstances = ignore
    params.IgnoreWater = true
    local res = workspace:Raycast(from, dir.Unit * (dist + 1), params)
    if not res then return "clear" end
    if tChar and (res.Instance:IsDescendantOf(tChar) or res.Instance == tChar) then return "target" end
    local hp = charFromPart(res.Instance)
    if hp and hp ~= LocalPlayer and getRole(hp) ~= "Murderer" then return "innocent" end
    return "wall"
end
local function canShoot(from, to, tChar)
    local hit = pathHit(from, to, tChar)
    if hit == "innocent" then return false end
    if not EterniumAimSettings.WallCheck then return true end
    return hit ~= "wall"
end
local function fireAt(part, plr, throughWalls)
    if plr and not isMurderer(plr) then return false end
    local gun = equippedGun()
    if not gun then return false end
    local rem = shootRemote(gun)
    if not rem then return false end
    local my = getRootPart()
    if not my then return false end
    local aim = predict(part, my) or part.Position
    if rem:IsA("RemoteFunction") then
        local ok = pcall(function() rem:InvokeServer(1, aim, "AH") end)
        return ok
    end
    local origin
    if throughWalls then
        origin = CFrame.new(part.Position + Vector3.new(0, 3, 0), part.Position)
    else
        origin = gunOrigin() or my.CFrame
        if not canShoot(my.Position, part.Position, plr and plr.Character) then return false end
    end
    return pcall(function() rem:FireServer(origin, CFrame.new(aim)) end)
end
local function throwKnifeAt(target)
    local knife = localKnife()
    if not knife then return false end
    local my = getRootPart()
    local tp = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if not my or not tp then return false end
    if not canShoot(my.Position, tp.Position, target.Character) then return false end
    local ev = knife:FindFirstChild("Events")
    local throw = ev and (ev:FindFirstChild("KnifeThrown") or ev:FindFirstChild("Throw")) or knife:FindFirstChild("Throw")
    local pred = tp.Position + tp.AssemblyLinearVelocity * 0.3
    local from = CFrame.new(my.Position + Vector3.new(0, 2, 0))
    if throw and throw:IsA("RemoteEvent") then
        return pcall(function() throw:FireServer(from, CFrame.new(pred)) end)
    elseif throw and throw:IsA("RemoteFunction") then
        return pcall(function() throw:InvokeServer(from, CFrame.new(pred)) end)
    end
    return false
end
local function nearestVictim()
    local my = getRootPart()
    if not my then return nil end
    local best, bd = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local h = p.Character:FindFirstChild("HumanoidRootPart")
            if h then
                local d = (my.Position - h.Position).Magnitude
                if d < bd then bd = d; best = p end
            end
        end
    end
    return best, bd
end
local function killAllAura(shouldContinue)
    local auraState = EterniumState.killAllAura
    if auraState.active then return false end

    local knife = localKnife()
    if not knife then
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") and t.Name:lower():find("knife", 1, true) then
                    local h = getLocalHumanoid()
                    if h then pcall(function() h:EquipTool(t) end) end
                    task.wait(0.3)
                    knife = localKnife()
                    break
                end
            end
        end
    end
    if not knife then return false end

    local ev = knife:FindFirstChild("Events")
    if not ev then return false end
    local stab = ev:FindFirstChild("KnifeStabbed")
    local touch = ev:FindFirstChild("HandleTouched")
    if not stab or not touch then return false end

    local saved = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                saved[p] = { size = root.Size, trans = root.Transparency, coll = root.CanCollide }
                root.Size = Vector3.new(60, 60, 60)
                root.Transparency = 1
                root.CanCollide = false
            end
        end
    end

    auraState.active = true
    local startedAt = tick()
    task.spawn(function()
        while not eterniumClosing do
            if type(shouldContinue) == "function" then
                local ok, keepGoing = pcall(shouldContinue)
                if not ok or not keepGoing then break end
            elseif tick() - startedAt >= 5 then
                break
            end

            pcall(function() stab:FireServer() end)
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local humanoid = p.Character:FindFirstChildOfClass("Humanoid")
                    if humanoid and humanoid.Health > 0 then
                        for _, part in ipairs(p.Character:GetChildren()) do
                            if part:IsA("BasePart") then
                                pcall(function() touch:FireServer(part) end)
                            end
                        end
                    end
                end
            end
            task.wait(0.03)
        end

        for p, data in pairs(saved) do
            if p.Character then
                local root = p.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    root.Size = data.size
                    root.Transparency = data.trans
                    root.CanCollide = data.coll
                end
            end
        end
        auraState.active = false
    end)
    return true
end

if EterniumExecutorCapabilities.IsAvailable("Silent Aim") then
    local hookMetamethod = EterniumExecutorCapabilities.Get("hookmetamethod")
    local newCClosure = EterniumExecutorCapabilities.Get("newcclosure")
    local checkCaller = EterniumExecutorCapabilities.Get("checkcaller")
    local getNamecallMethod = EterniumExecutorCapabilities.Get("getnamecallmethod")
    local hookOk, originalNamecall = pcall(function()
        return hookMetamethod(game, "__namecall", newCClosure(function(self, ...)
            if EterniumMiscSettings.SilentAim and not checkCaller() and typeof(self) == "Instance" then
                local method = getNamecallMethod()
                local targetRemote = (method == "FireServer" and self.Name == "Shoot")
                    or (method == "InvokeServer" and (self.Name == "ShootGun" or self.Name == "Shoot"))
                if targetRemote then
                    local m = getMurderer()
                    if m and m.Character then
                        local tp = targetPart(m.Character)
                        local my = getRootPart()
                        if tp and my and canShoot(my.Position, tp.Position, m.Character) then
                            local args = table.pack(...)
                            local pred = predict(tp, my)
                            if pred and args.n >= 2 then
                                if method == "FireServer" then
                                    args[2] = CFrame.new(pred)
                                else
                                    args[2] = pred
                                end
                                return EterniumState.oldNamecall(self, table.unpack(args, 1, args.n))
                            end
                        end
                    end
                end
            end
            return EterniumState.oldNamecall(self, ...)
        end))
    end)
    if hookOk and type(originalNamecall) == "function" then
        EterniumState.oldNamecall = originalNamecall
    else
        EterniumExecutorCapabilities.SetResult("Silent Aim", false, "hook installation failed")
    end
end

local function getFade()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    if not rem then return nil end
    local gp = rem:FindFirstChild("Gameplay")
    if not gp then return nil end
    return gp:FindFirstChild("Fade")
end
