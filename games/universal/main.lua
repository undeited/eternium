local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local VisualTab = eternium.Window:AddTab({ Title = "Visual", Icon = "eye" })
local MovementTab = eternium.Window:AddTab({ Title = "Movement", Icon = "person-standing" })

local espEnabled = false
local highlights = {}
local function clearESP()
    for player, highlight in pairs(highlights) do
        if highlight then pcall(function() highlight:Destroy() end) end
        highlights[player] = nil
    end
end

local function updateESP()
    if not espEnabled then clearESP(); return end
    local seen = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local highlight = highlights[player]
                if not highlight or highlight.Parent ~= player.Character then
                    if highlight then pcall(function() highlight:Destroy() end) end
                    highlight = Instance.new("Highlight")
                    highlight.Name = "EterniumUniversalESP"
                    highlight.FillColor = Color3.fromRGB(220, 35, 65)
                    highlight.OutlineColor = Color3.fromRGB(255, 105, 125)
                    highlight.FillTransparency = 0.55
                    highlight.OutlineTransparency = 0.05
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Adornee = player.Character
                    highlight.Parent = player.Character
                    highlights[player] = highlight
                end
                seen[player] = true
            end
        end
    end
    for player, highlight in pairs(highlights) do
        if not seen[player] then
            if highlight then pcall(function() highlight:Destroy() end) end
            highlights[player] = nil
        end
    end
end

VisualTab:AddToggle({
    Title = "Player ESP",
    Default = false,
    Callback = function(state)
        espEnabled = state
        if not state then clearESP() else updateESP() end
    end
})

local espConnection = RunService.Heartbeat:Connect(function()
    if espEnabled then updateESP() end
end)
eternium.Track(espConnection)
eternium.Track(Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.25)
        if espEnabled then updateESP() end
    end)
end))

local speedValue = 16
local jumpValue = 50
local speedEnabled = false
local jumpEnabled = false
local flyEnabled = false
local noclipEnabled = false
local floatEnabled = false
local flySpeed = 60
local flyVelocity
local flyGyro
local floatPosition
local noclipConnection
local movementConnection
local original = setmetatable({}, { __mode = "k" })

local function getCharacter()
    local character = LocalPlayer.Character
    if not character then return nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

local function rememberHumanoid(humanoid)
    if humanoid and not original[humanoid] then
        original[humanoid] = {
            WalkSpeed = humanoid.WalkSpeed,
            UseJumpPower = humanoid.UseJumpPower,
            JumpPower = humanoid.JumpPower,
            JumpHeight = humanoid.JumpHeight,
        }
    end
end

local function applyMovement()
    local _, humanoid = getCharacter()
    if not humanoid then return end
    rememberHumanoid(humanoid)
    local saved = original[humanoid]
    humanoid.WalkSpeed = speedEnabled and speedValue or saved.WalkSpeed
    humanoid.UseJumpPower = saved.UseJumpPower
    if saved.UseJumpPower then
        humanoid.JumpPower = jumpEnabled and jumpValue or saved.JumpPower
    else
        humanoid.JumpHeight = jumpEnabled and jumpValue or saved.JumpHeight
    end
end

MovementTab:AddToggle({
    Title = "WalkSpeed Changer",
    Default = false,
    Callback = function(state)
        speedEnabled = state
        applyMovement()
    end
})

MovementTab:AddSlider({
    Title = "WalkSpeed",
    Min = 1,
    Max = 250,
    Step = 1,
    Default = 32,
    Callback = function(value)
        speedValue = value
        if speedEnabled then applyMovement() end
    end
})

MovementTab:AddToggle({
    Title = "JumpPower Changer",
    Default = false,
    Callback = function(state)
        jumpEnabled = state
        applyMovement()
    end
})

MovementTab:AddSlider({
    Title = "JumpPower / Height",
    Min = 1,
    Max = 250,
    Step = 1,
    Default = 75,
    Callback = function(value)
        jumpValue = value
        if jumpEnabled then applyMovement() end
    end
})

local function stopFly()
    flyEnabled = false
    if flyVelocity then pcall(function() flyVelocity:Destroy() end); flyVelocity = nil end
    if flyGyro then pcall(function() flyGyro:Destroy() end); flyGyro = nil end
    local _, humanoid = getCharacter()
    if humanoid then humanoid.PlatformStand = false end
end

local function startFly()
    local _, humanoid, root = getCharacter()
    if not humanoid or not root then return end
    stopFly()
    flyEnabled = true
    humanoid.PlatformStand = true
    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Name = "EterniumFlyVelocity"
    flyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    flyVelocity.Velocity = Vector3.zero
    flyVelocity.Parent = root
    flyGyro = Instance.new("BodyGyro")
    flyGyro.Name = "EterniumFlyGyro"
    flyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    flyGyro.P = 90000
    flyGyro.CFrame = root.CFrame
    flyGyro.Parent = root
end

MovementTab:AddToggle({
    Title = "Fly",
    Default = false,
    Callback = function(state)
        if state then startFly() else stopFly() end
    end
})

MovementTab:AddSlider({
    Title = "Fly Speed",
    Min = 10,
    Max = 250,
    Step = 1,
    Default = 60,
    Callback = function(value)
        flySpeed = value
    end
})

MovementTab:AddToggle({
    Title = "Noclip",
    Default = false,
    Callback = function(state)
        noclipEnabled = state
        if not state then
            local character = LocalPlayer.Character
            if character then
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = true end
                end
            end
        end
    end
})

MovementTab:AddToggle({
    Title = "Float",
    Default = false,
    Callback = function(state)
        floatEnabled = state
        if not state and floatPosition then
            pcall(function() floatPosition:Destroy() end)
            floatPosition = nil
        end
    end
})

local function updateFloat()
    local _, humanoid, root = getCharacter()
    if not floatEnabled or not humanoid or not root then
        if floatPosition then pcall(function() floatPosition:Destroy() end); floatPosition = nil end
        return
    end
    if not floatPosition or floatPosition.Parent ~= root then
        if floatPosition then pcall(function() floatPosition:Destroy() end) end
        floatPosition = Instance.new("BodyPosition")
        floatPosition.Name = "EterniumFloat"
        floatPosition.MaxForce = Vector3.new(0, 1e9, 0)
        floatPosition.P = 18000
        floatPosition.D = 1200
        floatPosition.Position = root.Position
        floatPosition.Parent = root
    end
    floatPosition.Position = Vector3.new(root.Position.X, floatPosition.Position.Y, root.Position.Z)
end

movementConnection = RunService.Heartbeat:Connect(function()
    if eternium.IsClosed and eternium.IsClosed() then return end
    applyMovement()
    if noclipEnabled then
        local character = LocalPlayer.Character
        if character then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end
    updateFloat()
    if flyEnabled then
        local _, humanoid, root = getCharacter()
        if humanoid and root and flyVelocity and flyGyro then
            local camera = Workspace.CurrentCamera
            local direction = Vector3.zero
            if camera then
                local forward = camera.CFrame.LookVector
                local right = camera.CFrame.RightVector
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction = direction + forward end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction = direction - forward end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction = direction + right end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction = direction - right end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.yAxis end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction = direction - Vector3.yAxis end
                flyGyro.CFrame = camera.CFrame
            end
            flyVelocity.Velocity = direction.Magnitude > 0 and direction.Unit * flySpeed or Vector3.zero
        end
    end
end)
eternium.Track(movementConnection)

local function restoreCharacter()
    stopFly()
    noclipEnabled = false
    floatEnabled = false
    if floatPosition then pcall(function() floatPosition:Destroy() end); floatPosition = nil end
    local character = LocalPlayer.Character
    if character then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = true end
        end
    end
    local _, humanoid = getCharacter()
    if humanoid then
        local saved = original[humanoid]
        if saved then
            humanoid.WalkSpeed = saved.WalkSpeed
            humanoid.UseJumpPower = saved.UseJumpPower
            humanoid.JumpPower = saved.JumpPower
            humanoid.JumpHeight = saved.JumpHeight
        end
        humanoid.PlatformStand = false
    end
end

eternium.Track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.4)
    applyMovement()
    if flyEnabled then startFly() end
end))

eternium.OnClose(restoreCharacter)
