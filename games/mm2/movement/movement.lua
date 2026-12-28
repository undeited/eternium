local fireTouchInterest = EterniumExecutorCapabilities.Get("firetouchinterest")
local function grabGun(obj)
    if type(fireTouchInterest) ~= "function" then return end
    task.spawn(function()
        local start = tick()
        while obj and obj.Parent and (tick() - start) < 5 do
            local c = LocalPlayer.Character
            if not c then break end
            if equippedGun() then break end
            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildOfClass("BasePart") or obj:FindFirstChildWhichIsA("BasePart", true)
            if not part then break end
            for _, n in ipairs({ "HumanoidRootPart", "RightHand", "LeftHand" }) do
                local b = c:FindFirstChild(n)
                if b then
                    pcall(function() fireTouchInterest(part, b, 0) end)
                    task.wait(0.02)
                    pcall(function() fireTouchInterest(part, b, 1) end)
                end
            end
            task.wait(0.1)
        end
    end)
end

local noclipOriginals = setmetatable({}, { __mode = "k" })
local function setNoClip(state)
    if state then
        local c = LocalPlayer.Character
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                if noclipOriginals[p] == nil then
                    noclipOriginals[p] = p.CanCollide
                end
                p.CanCollide = false
            end
        end
    else
        for part, canCollide in pairs(noclipOriginals) do
            if part and part.Parent then
                pcall(function() part.CanCollide = canCollide end)
            end
            noclipOriginals[part] = nil
        end
    end
end
local function startFly()
    if EterniumState.flyConn then return end
    local hrp = getRootPart()
    local hum = getLocalHumanoid()
    if not hrp or not hum then return end
    hum.PlatformStand = true
    EterniumState.flyConn = RunService.Heartbeat:Connect(function()
        if not EterniumMovementSettings.Fly then return end
        local cur = getRootPart()
        if not cur then return end
        local hum = getLocalHumanoid()
        if hum and not hum.PlatformStand then hum.PlatformStand = true end
        if not EterniumState.flyBV or not EterniumState.flyBV.Parent then
            EterniumState.flyBV = Instance.new("BodyVelocity")
            EterniumState.flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            EterniumState.flyBV.P = 1250
            EterniumState.flyBV.Parent = cur
        end
        if not EterniumState.flyBG or not EterniumState.flyBG.Parent then
            EterniumState.flyBG = Instance.new("BodyGyro")
            EterniumState.flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            EterniumState.flyBG.P = 1e4
            EterniumState.flyBG.Parent = cur
        end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local mv = flyMoveVector()
        EterniumState.flyBV.Velocity = mv.Magnitude > 0.01 and mv.Unit * EterniumMovementSettings.FlySpeed or Vector3.zero
        EterniumState.flyBG.CFrame = cam.CFrame
    end)
end
local function stopFly()
    if EterniumState.flyConn then EterniumState.flyConn:Disconnect(); EterniumState.flyConn = nil end
    if EterniumState.flyBV then EterniumState.flyBV:Destroy(); EterniumState.flyBV = nil end
    if EterniumState.flyBG then EterniumState.flyBG:Destroy(); EterniumState.flyBG = nil end
    local hum = getLocalHumanoid()
    if hum then hum.PlatformStand = false end
end
local function startVoid()
    if EterniumState.voidConn then return end
    EterniumState.voidConn = RunService.Heartbeat:Connect(function()
        if not EterniumMiscSettings.AntiVoid then return end
        local hrp = getRootPart()
        if not hrp then EterniumState.safeCF = nil; return end
        if hrp.Position.Y >= 10 then EterniumState.safeCF = hrp.CFrame
        elseif hrp.Position.Y <= -30 and EterniumState.safeCF then
            hrp.CFrame = EterniumState.safeCF
            hrp.Velocity = Vector3.zero
        end
    end)
end
local function stopVoid()
    if EterniumState.voidConn then EterniumState.voidConn:Disconnect(); EterniumState.voidConn = nil end
    EterniumState.safeCF = nil
end

local function teleportLobby()
    local my = getRootPart()
    if not my then return false end
    local lobby = workspace:FindFirstChild("RegularLobby")
    if lobby then
        local spawns = lobby:FindFirstChild("Spawns")
        if spawns and #spawns:GetChildren() > 0 then
            my.CFrame = spawns:GetChildren()[1].CFrame
            return true
        end
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        local spawns = obj:FindFirstChild("Spawns")
        if spawns and #spawns:GetChildren() > 0 then
            my.CFrame = spawns:GetChildren()[1].CFrame
            return true
        end
    end
    return false
end
local function teleportMap()
    local my = getRootPart()
    if not my then return false end
    local map = findMap()
    if not map then return false end
    local spawns = map:FindFirstChild("Spawns")
    if not spawns or #spawns:GetChildren() == 0 then return false end
    my.CFrame = spawns:GetChildren()[1].CFrame
    return true
end
