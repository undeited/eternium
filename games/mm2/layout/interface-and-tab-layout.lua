local EterniumWindow = EterniumUI:CreateWindow({
    Name = "Eternium",
    SearchEnabled = false,
    SubTitle = "by Coolio",
    Size = UDim2.fromOffset(760, 560),
    TwoColumns = true,
    Layout = { PagePadding = 18, ColumnGap = 18, MinColumnWidth = 230 },
    MinimizeKey = Enum.KeyCode.Z,
    ConfigId = "Eternium_MM2",
    AutoLoad = true,
    NotifyPosition = "BottomRight",
})

local MainTab = EterniumWindow:AddTab({ Title = "Main", Icon = "house" })
local CombatTab = EterniumWindow:AddTab({ Title = "Combat", Icon = "crosshair" })
local VisualsTab = EterniumWindow:AddTab({ Title = "Visuals", Icon = "palette" })
local ESPTab = EterniumWindow:AddTab({ Title = "ESP", Icon = "eye" })
local FarmTab = EterniumWindow:AddTab({ Title = "Farm", Icon = "trending-up" })
local MovementTab = EterniumWindow:AddTab({ Title = "Movement", Icon = "zap" })
local TeleportTab = EterniumWindow:AddTab({ Title = "Teleport", Icon = "navigation" })
local PlayersTab = EterniumWindow:AddTab({ Title = "Players", Icon = "users" })
EterniumWindow._EterniumTrollTab = EterniumWindow:AddTab({ Title = "Troll", Icon = "drama" })
EterniumWindow._EterniumMiscTab = EterniumWindow:AddTab({ Title = "Misc", Icon = "sliders-horizontal" })
local ServerTab = EterniumWindow:AddTab({ Title = "Server", Icon = "globe" })
local SettingsTab = EterniumWindow:AddTab({ Title = "Settings", Icon = "settings" })
