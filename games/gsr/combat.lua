local WindUI = eternium.WindUI

local CombatTab = eternium.Window:Tab({ Title = "Combat" })

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AeroServices = ReplicatedStorage:WaitForChild("Aero"):WaitForChild("AeroRemoteServices"):WaitForChild("GameService")
local AttackStart = AeroServices:WaitForChild("WeaponAttackStart")
local AnimComplete = AeroServices:WaitForChild("WeaponAnimComplete")

local autoSwingEnabled = eternium.Toggles.AutoSwing or false
local lastSwingTime = 0
local SWING_COOLDOWN = 0.1

local function SwingWeapon()
    AttackStart:FireServer()
    AnimComplete:FireServer()
    if typeof(getNil) == "function" then
        pcall(function()
            getNil("Event", "BindableEvent"):Fire()
        end)
    end
end

eternium.Track(game:GetService("RunService").Heartbeat:Connect(function()
    if eternium.IsClosed() then return end
    if autoSwingEnabled and _G.ETERNIUM_WINDOW_VISIBLE then
        local now = tick()
        if now - lastSwingTime >= SWING_COOLDOWN then
            lastSwingTime = now
            pcall(SwingWeapon)
        end
    end
end))

CombatTab:Toggle({
    Title = "Auto Swing",
    Value = autoSwingEnabled,
    Callback = function(state)
        autoSwingEnabled = state
        eternium.Toggles.AutoSwing = state
        if eternium.SaveSettings then eternium.SaveSettings() end
        pcall(function()
            WindUI:Notify({
                Title = "Auto Swing",
                Content = state and "Enabled" or "Disabled",
                Duration = 2,
            })
        end)
        if state then
            lastSwingTime = tick()
        end
    end
})

eternium.DisableAll = eternium.DisableAll or function() end
local oldDisable = eternium.DisableAll
eternium.DisableAll = function()
    autoSwingEnabled = false
    eternium.Toggles.AutoSwing = false
    if eternium.SaveSettings then eternium.SaveSettings() end
    oldDisable()
end
