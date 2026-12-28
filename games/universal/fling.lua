local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local enabled = eternium and type(eternium.GetUniversalSetting) == "function"
    and eternium.GetUniversalSetting("anti_fling", false) == true or false
local connection
local characterConnection
local savedCollisions = setmetatable({}, { __mode = "k" })
local lastSafeCFrame
local lastSafeTime = 0
local lastRecovery = 0

local function getCharacter()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

local function restoreCollision()
    for part, value in pairs(savedCollisions) do
        if part and part.Parent then
            local restoreValue = value
            if eternium and eternium.IsNoclipEnabled == true then restoreValue = false end
            pcall(function() part.CanCollide = restoreValue end)
        end
        savedCollisions[part] = nil
    end
end

eternium.GetCollisionBaseline = function(part)
    return savedCollisions[part]
end

local function isWalkFlingBurst()
    local checker = eternium and eternium.IsWalkFlingBurst
    if type(checker) ~= "function" then return false end
    local ok, active = pcall(checker)
    return ok and active == true
end

local function protectCharacter()
    local character, humanoid, root = getCharacter()
    if not character or not humanoid or not root or humanoid.Health <= 0 then return end
    local walkFlingBurst = isWalkFlingBurst()
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if savedCollisions[part] == nil then
                local baseline = eternium and eternium.GetNoclipCollisionBaseline and eternium.GetNoclipCollisionBaseline(part)
                if baseline ~= nil then savedCollisions[part] = baseline else savedCollisions[part] = part.CanCollide end
            end
            if part ~= root then
                local noclip = eternium and eternium.IsNoclipEnabled == true
                pcall(function() part.CanCollide = not noclip and walkFlingBurst and part.Parent == character or false end)
            end
        end
    end
    local velocity = root.AssemblyLinearVelocity
    local angular = root.AssemblyAngularVelocity
    local speed = velocity.Magnitude
    local spin = angular.Magnitude
    local now = os.clock()
    if speed < 55 and spin < 45 and humanoid.FloorMaterial ~= Enum.Material.Air then
        if now - lastSafeTime > 0.12 then
            lastSafeCFrame = root.CFrame
            lastSafeTime = now
        end
    end
    if (speed > 95 or spin > 90) and not walkFlingBurst then
        if now - lastRecovery >= 0.12 then
            lastRecovery = now
            pcall(function()
                if lastSafeCFrame and now - lastSafeTime < 3 then
                    root.CFrame = lastSafeCFrame
                end
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                root.Velocity = Vector3.zero
                root.RotVelocity = Vector3.zero
                humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
    end
end

local function setEnabled(state)
    enabled = state == true
    eternium.IsAntiFlingEnabled = enabled
    if eternium and type(eternium.SetUniversalSetting) == "function" then
        eternium.SetUniversalSetting("anti_fling", enabled)
    end
    if enabled then
        local _, _, root = getCharacter()
        if root then lastSafeCFrame = root.CFrame; lastSafeTime = os.clock() end
        if not connection then
            connection = RunService.Heartbeat:Connect(function()
                if not enabled or eternium.Closed then return end
                protectCharacter()
            end)
            eternium.Track(connection)
        end
    else
        if connection then
            connection:Disconnect()
            connection = nil
        end
        restoreCollision()
    end
end

local tab = eternium.Window:AddTab({ Title = "Protection", Icon = "shield-check" })
if tab then
    tab:AddToggle({
        Title = "Anti-Fling",
        Description = "Reduces unwanted flinging while allowing intentional Walk Fling contact bursts.",
        Flag = "UniversalAntiFling",
        Default = enabled,
        Callback = setEnabled
    })
end

if enabled then setEnabled(true) end

characterConnection = LocalPlayer.CharacterAdded:Connect(function()
    lastSafeCFrame = nil
    lastSafeTime = 0
    task.wait(0.35)
    if enabled then protectCharacter() end
end)
eternium.Track(characterConnection)
eternium.OnClose(function()
    enabled = false
    eternium.IsAntiFlingEnabled = false
    restoreCollision()
    if connection then connection:Disconnect(); connection = nil end
    if characterConnection then characterConnection:Disconnect(); characterConnection = nil end
end)
