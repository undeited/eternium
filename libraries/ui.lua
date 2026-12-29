local EterniumUI = (function()

local EterniumUI = {}
EterniumUI._Internal = {}
local EterniumVersion = "unknown"
local EterniumEnvironment
if type(getgenv) == "function" then
    local EnvironmentSuccess, EnvironmentResult = pcall(getgenv)
    if EnvironmentSuccess and type(EnvironmentResult) == "table" then
        EterniumEnvironment = EnvironmentResult
    end
end
if type(EterniumEnvironment) ~= "table" and type(shared) == "table" then
    EterniumEnvironment = shared
end
if type(EterniumEnvironment) ~= "table" then
    EterniumEnvironment = _G
end
local LoadedVersion = EterniumEnvironment.__ETERNIUM_VERSION
if type(LoadedVersion) == "string" and LoadedVersion:match("^%d+%.%d+%.%d+[%w%.%+%-]*$") then
    EterniumVersion = LoadedVersion
end
EterniumUI.Version = EterniumVersion
local EterniumUI_Destroyed = false

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")

EterniumUI._Internal.EterniumUI_C = function(r, g, b) return Color3.fromRGB(r, g, b) end

local EterniumUI_Brand = {
    Font = Enum.Font.GothamBold,
    FontBody = Enum.Font.Gotham,
    FontMedium = Enum.Font.GothamMedium,
    FontSidebar = Enum.Font.BuilderSansMedium,
    FontMono = Enum.Font.Code,
}

local EterniumUI_Locale = {
    Search = "Search...", SearchTab = "Search this tab...", SearchAll = "Search all tabs...", SearchEmpty = "No results found.",
    SearchScopeTab = "Tab", SearchScopeAll = "All",
    Navigation = "NAVIGATION", ControlPanel = "CONTROL PANEL",
    AllTabs = "All tabs", SearchTabs = "Search tabs...", NoTabs = "No tabs found.",
    InputPlaceholder = "Type here...", LogoutMessage = "Logged out. Restart to re-enter key.",
    ConfigUnregistered = "%d saved field(s) were not registered and were kept.",
    Loading = "Loading",
    PleaseWait = "Please wait...",
    JoinDiscord = "Join our Discord",
    DiscordSubtitle = "Get updates, support and exclusive features.\nCopy the invite link below to join.",
    EnterKey = "Enter Key",
    EnterKeySubtitle = "Enter your access key to continue",
    EnterKeyPlaceholder = "Enter key here...",
    Submit = "Submit",
    Cancel = "Cancel",
    Validating = "Validating...",
    InvalidKey = "Invalid key. Please try again.",
    AccessDenied = "Access denied.",
    Copied = "Copied!",
    CopyLink = "Copy Link",
    Skip = "Skip",
    None = "None",
    Configuration = "Configuration", Appearance = "Appearance",
    AutoSave = "Auto-Save", AutoSaveDesc = "Save settings automatically when changed",
    ConfigName = "Config Name", ConfigNameDesc = "Name used when saving a new config",
    SaveConfig = "Save Config", SaveConfigDesc = "Save current settings, theme and binds",
    SavedConfigs = "Saved Configs", SavedConfigsDesc = "Pick a saved config to load or delete",
    LoadConfig = "Load Config", LoadConfigDesc = "Load the selected config",
    SetAutoload = "Set Autoload Config", SetAutoloadDesc = "Loads the selected config on startup",
    ClearAutoload = "Clear Autoload", ClearAutoloadDesc = "Back to loading default",
    DeleteConfig = "Delete Config", DeleteConfigDesc = "Delete the selected config",
    ResetDefaults = "Reset to Defaults", ResetDefaultsDesc = "Reset and save the default settings",
    MinimizeKey = "Toggle UI Key", MinimizeKeyDesc = "Key to show or hide the Eternium window",
    MinimizeMode = "Minimize Mode", MinimizeModeDesc = "How the window hides when minimized",
    Transparency = "Window Transparency", TransparencyDesc = "Adjust UI transparency (0-90%)",
    Theme = "Theme", ThemeDesc = "Change the UI theme",
    Scale = "Interface Scale", ScaleDesc = "Adjust the size of the interface",
    AccentColor = "Accent Color", AccentColorDesc = "Choose a custom highlight color",
    ResetAccent = "Reset Accent Color", ResetAccentDesc = "Restore the current theme's accent color",
    ReducedMotion = "Reduce Animations", ReducedMotionDesc = "Use shorter, subtler transitions",
    ConfirmDelete = "Delete config '%s'? This cannot be undone.",
    ConfirmReset = "Restore the defaults for '%s'?", Confirm = "Confirm",
    ExitTitle = "Exit Eternium?", ExitMessage = "Are you sure you want to close the Eternium GUI?",
    Save = "Save", Load = "Load", Set = "Set", Clear = "Clear", Delete = "Delete", Reset = "Reset",
    ConfigSaved = "Config '%s' saved.", ConfigLoaded = "Config '%s' loaded.",
    ConfigDeleted = "Config '%s' deleted.", ConfigReset = "Defaults restored and saved.",
    ConfigFailed = "Config operation failed: %s", AutoloadSet = "Autoload set to '%s'.",
    ConfigSavedAutoloadFailed = "Config '%s' was saved, but autoload failed: %s",
    ConfigDeletedAutoloadFailed = "Config deleted, but autoload could not be reset: %s",
    LegacyConfigManual = "Legacy file must be removed manually: %s",
    KeyChanged = "UI toggle key set to %s", ThemeChanged = "Switched to %s theme",
    KeyTimeout = "Timeout validating key.",
}

local EterniumUI_DefaultLocale = table.clone(EterniumUI_Locale)
local EterniumUI_LocaleOverrides = {}
local EterniumUI_LocaleListeners = {}
local EterniumUI_TextBindings = {}
local EterniumUI_TextBindingsByOwner = {}
local EterniumUI_TextOwnerConnections = {}
local EterniumUI_ClearTextBindings
local EterniumUI_RefreshLocale

EterniumUI._Internal.EterniumUI_NormalizeText = function(value)
    if type(value) ~= "string" then return tostring(value or "") end
    return value:match("^loc:(.+)$") or value
end

EterniumUI._Internal.EterniumUI_SearchOriginal = function(value)
    local source = tostring(value or "")
    return source:match("^loc:(.+)$") or source
end

EterniumUI._Internal.EterniumUI_ApplyTextBinding = function(binding)
    local target = binding.target
    if not target or not target.Parent then return end
    if binding.apply then
        binding.apply()
        return
    end
    local text = EterniumUI._Internal.EterniumUI_NormalizeText(binding.source)
    if binding.transform then text = binding.transform(text) end
    target[binding.property] = text
    if binding.onChange then binding.onChange(text) end
end

EterniumUI._Internal.EterniumUI_TrackTextBinding = function(binding, owner)
    owner = owner or binding.target
    binding.owner = owner
    EterniumUI_TextBindings[binding] = true
    if not EterniumUI_TextBindingsByOwner[owner] then
        EterniumUI_TextBindingsByOwner[owner] = {}
        local ok, connection = pcall(function()
            return owner.Destroying:Connect(function() EterniumUI_ClearTextBindings(owner) end)
        end)
        if ok then EterniumUI_TextOwnerConnections[owner] = connection end
    end
    EterniumUI_TextBindingsByOwner[owner][binding] = true
    EterniumUI._Internal.EterniumUI_ApplyTextBinding(binding)
    return binding
end

EterniumUI._Internal.EterniumUI_BindText = function(target, property, source, owner, onChange, transform)
    return EterniumUI._Internal.EterniumUI_TrackTextBinding({ target = target, property = property, source = source, onChange = onChange, transform = transform }, owner)
end

EterniumUI._Internal.EterniumUI_BindLocaleRefresh = function(owner, callback)
    return EterniumUI._Internal.EterniumUI_TrackTextBinding({ target = owner, apply = callback }, owner)
end

EterniumUI._Internal.EterniumUI_SetTextSource = function(binding, source)
    binding.source = source
    EterniumUI._Internal.EterniumUI_ApplyTextBinding(binding)
end

EterniumUI_ClearTextBindings = function(owner)
    local list = EterniumUI_TextBindingsByOwner[owner]
    if list then
        for binding in pairs(list) do EterniumUI_TextBindings[binding] = nil end
        EterniumUI_TextBindingsByOwner[owner] = nil
    end
    local connection = EterniumUI_TextOwnerConnections[owner]
    if connection then
        if connection.Connected then connection:Disconnect() end
        EterniumUI_TextOwnerConnections[owner] = nil
    end
end

EterniumUI._Internal.EterniumUI_OnLocaleChange = function(fn)
    table.insert(EterniumUI_LocaleListeners, fn)
    return fn
end

EterniumUI_RefreshLocale = function()
    for key, source in pairs(EterniumUI_DefaultLocale) do
        EterniumUI_Locale[key] = EterniumUI_LocaleOverrides[key] or source
    end
    for binding in pairs(EterniumUI_TextBindings) do pcall(EterniumUI._Internal.EterniumUI_ApplyTextBinding, binding) end
    for _, fn in ipairs(EterniumUI_LocaleListeners) do pcall(fn) end
end

EterniumUI._Internal.EterniumUI_FormatError = function(value)
    local message = tostring(value or "")
    local legacyPath = message:match("Legacy file must be removed manually: (.+)$")
    if legacyPath then return string.format(EterniumUI_Locale.LegacyConfigManual, legacyPath) end
    if message:match("Config not found$") then return EterniumUI._Internal.EterniumUI_NormalizeText("Config not found") end
    return EterniumUI._Internal.EterniumUI_NormalizeText(message)
end

local EterniumUI_Themes = {
    Default = {
        Background = EterniumUI._Internal.EterniumUI_C(16, 17, 20),
        Card = EterniumUI._Internal.EterniumUI_C(26, 27, 31),
        CardHover = EterniumUI._Internal.EterniumUI_C(40, 41, 46),
        Border = EterniumUI._Internal.EterniumUI_C(70, 72, 79),
        BorderHover = EterniumUI._Internal.EterniumUI_C(89, 91, 99),
        TabActive = EterniumUI._Internal.EterniumUI_C(52, 53, 58),
        Text = EterniumUI._Internal.EterniumUI_C(242, 243, 245),
        TextDim = EterniumUI._Internal.EterniumUI_C(168, 170, 178),
        Accent = EterniumUI._Internal.EterniumUI_C(232, 234, 238),
        AccentDim = EterniumUI._Internal.EterniumUI_C(177, 180, 188),
        Success = EterniumUI._Internal.EterniumUI_C(115, 200, 150),
        Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90),
        Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95),
        Info = EterniumUI._Internal.EterniumUI_C(186, 200, 224),
        Radius = 10,
        RadiusWindow = 16,
    },
    Purple = {
        Background = EterniumUI._Internal.EterniumUI_C(10, 11, 16),
        Card = EterniumUI._Internal.EterniumUI_C(20, 21, 29),
        CardHover = EterniumUI._Internal.EterniumUI_C(29, 30, 40),
        Border = EterniumUI._Internal.EterniumUI_C(53, 53, 67),
        BorderHover = EterniumUI._Internal.EterniumUI_C(77, 76, 96),
        TabActive = EterniumUI._Internal.EterniumUI_C(30, 28, 43),
        Text = EterniumUI._Internal.EterniumUI_C(243, 243, 248),
        TextDim = EterniumUI._Internal.EterniumUI_C(166, 165, 181),
        Accent = EterniumUI._Internal.EterniumUI_C(132, 115, 250),
        AccentDim = EterniumUI._Internal.EterniumUI_C(105, 88, 208),
        Success = EterniumUI._Internal.EterniumUI_C(115, 200, 150),
        Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90),
        Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95),
        Info = EterniumUI._Internal.EterniumUI_C(132, 115, 250),
        Radius = 8,
        RadiusWindow = 14,
    },
    Pitch = {
        Background = EterniumUI._Internal.EterniumUI_C(5, 5, 6), Card = EterniumUI._Internal.EterniumUI_C(12, 12, 14), CardHover = EterniumUI._Internal.EterniumUI_C(20, 20, 23),
        Border = EterniumUI._Internal.EterniumUI_C(28, 28, 32), BorderHover = EterniumUI._Internal.EterniumUI_C(48, 48, 54), TabActive = EterniumUI._Internal.EterniumUI_C(30, 12, 16),
        Text = EterniumUI._Internal.EterniumUI_C(235, 235, 238), TextDim = EterniumUI._Internal.EterniumUI_C(145, 145, 152),
        Accent = EterniumUI._Internal.EterniumUI_C(244, 63, 94), AccentDim = EterniumUI._Internal.EterniumUI_C(190, 40, 70),
        Success = EterniumUI._Internal.EterniumUI_C(115, 200, 150), Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90), Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95), Info = EterniumUI._Internal.EterniumUI_C(244, 63, 94),
        Radius = 6, RadiusWindow = 10,
    },
    Light = {
        Background = EterniumUI._Internal.EterniumUI_C(246, 247, 249), Card = EterniumUI._Internal.EterniumUI_C(255, 255, 255), CardHover = EterniumUI._Internal.EterniumUI_C(240, 242, 245),
        Border = EterniumUI._Internal.EterniumUI_C(220, 224, 230), BorderHover = EterniumUI._Internal.EterniumUI_C(190, 196, 205), TabActive = EterniumUI._Internal.EterniumUI_C(224, 234, 252),
        Text = EterniumUI._Internal.EterniumUI_C(25, 28, 35), TextDim = EterniumUI._Internal.EterniumUI_C(100, 107, 117),
        Accent = EterniumUI._Internal.EterniumUI_C(37, 99, 235), AccentDim = EterniumUI._Internal.EterniumUI_C(28, 74, 176),
        Success = EterniumUI._Internal.EterniumUI_C(22, 163, 74), Warning = EterniumUI._Internal.EterniumUI_C(217, 119, 6), Error = EterniumUI._Internal.EterniumUI_C(220, 38, 38), Info = EterniumUI._Internal.EterniumUI_C(37, 99, 235),
        Radius = 8, RadiusWindow = 12,
    },
    Ocean = {
        Background = EterniumUI._Internal.EterniumUI_C(6, 14, 26), Card = EterniumUI._Internal.EterniumUI_C(10, 20, 36), CardHover = EterniumUI._Internal.EterniumUI_C(15, 27, 46),
        Border = EterniumUI._Internal.EterniumUI_C(24, 40, 62), BorderHover = EterniumUI._Internal.EterniumUI_C(38, 60, 90), TabActive = EterniumUI._Internal.EterniumUI_C(10, 32, 56),
        Text = EterniumUI._Internal.EterniumUI_C(222, 234, 246), TextDim = EterniumUI._Internal.EterniumUI_C(108, 128, 148),
        Accent = EterniumUI._Internal.EterniumUI_C(56, 189, 248), AccentDim = EterniumUI._Internal.EterniumUI_C(37, 140, 190),
        Success = EterniumUI._Internal.EterniumUI_C(115, 200, 150), Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90), Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95), Info = EterniumUI._Internal.EterniumUI_C(56, 189, 248),
        Radius = 8, RadiusWindow = 12,
    },
    Sunset = {
        Background = EterniumUI._Internal.EterniumUI_C(32, 15, 22), Card = EterniumUI._Internal.EterniumUI_C(42, 20, 29), CardHover = EterniumUI._Internal.EterniumUI_C(52, 26, 36),
        Border = EterniumUI._Internal.EterniumUI_C(70, 34, 46), BorderHover = EterniumUI._Internal.EterniumUI_C(100, 50, 64), TabActive = EterniumUI._Internal.EterniumUI_C(58, 32, 20),
        Text = EterniumUI._Internal.EterniumUI_C(246, 232, 226), TextDim = EterniumUI._Internal.EterniumUI_C(158, 124, 118),
        Accent = EterniumUI._Internal.EterniumUI_C(250, 204, 21), AccentDim = EterniumUI._Internal.EterniumUI_C(196, 158, 12),
        Success = EterniumUI._Internal.EterniumUI_C(115, 200, 150), Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90), Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95), Info = EterniumUI._Internal.EterniumUI_C(250, 204, 21),
        Radius = 10, RadiusWindow = 14,
    },
    Mono = {
        Background = EterniumUI._Internal.EterniumUI_C(18, 18, 18), Card = EterniumUI._Internal.EterniumUI_C(26, 26, 26), CardHover = EterniumUI._Internal.EterniumUI_C(34, 34, 34),
        Border = EterniumUI._Internal.EterniumUI_C(48, 48, 48), BorderHover = EterniumUI._Internal.EterniumUI_C(72, 72, 72), TabActive = EterniumUI._Internal.EterniumUI_C(40, 40, 40),
        Text = EterniumUI._Internal.EterniumUI_C(238, 238, 238), TextDim = EterniumUI._Internal.EterniumUI_C(132, 132, 132),
        Accent = EterniumUI._Internal.EterniumUI_C(238, 238, 238), AccentDim = EterniumUI._Internal.EterniumUI_C(179, 179, 179),
        Success = EterniumUI._Internal.EterniumUI_C(238, 238, 238), Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90), Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95), Info = EterniumUI._Internal.EterniumUI_C(238, 238, 238),
        Radius = 4, RadiusWindow = 8,
    },
    Amethyst = {
        Background = EterniumUI._Internal.EterniumUI_C(22, 17, 32), Card = EterniumUI._Internal.EterniumUI_C(29, 23, 42), CardHover = EterniumUI._Internal.EterniumUI_C(37, 30, 53),
        Border = EterniumUI._Internal.EterniumUI_C(50, 42, 72), BorderHover = EterniumUI._Internal.EterniumUI_C(74, 62, 104), TabActive = EterniumUI._Internal.EterniumUI_C(40, 28, 62),
        Text = EterniumUI._Internal.EterniumUI_C(238, 232, 248), TextDim = EterniumUI._Internal.EterniumUI_C(138, 128, 158),
        Accent = EterniumUI._Internal.EterniumUI_C(192, 132, 252), AccentDim = EterniumUI._Internal.EterniumUI_C(147, 98, 196),
        Success = EterniumUI._Internal.EterniumUI_C(115, 200, 150), Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90), Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95), Info = EterniumUI._Internal.EterniumUI_C(192, 132, 252),
        Radius = 8, RadiusWindow = 12,
    },
    Rose = {
        Background = EterniumUI._Internal.EterniumUI_C(26, 14, 20), Card = EterniumUI._Internal.EterniumUI_C(35, 19, 27), CardHover = EterniumUI._Internal.EterniumUI_C(44, 25, 34),
        Border = EterniumUI._Internal.EterniumUI_C(62, 34, 48), BorderHover = EterniumUI._Internal.EterniumUI_C(92, 50, 70), TabActive = EterniumUI._Internal.EterniumUI_C(52, 22, 38),
        Text = EterniumUI._Internal.EterniumUI_C(248, 232, 238), TextDim = EterniumUI._Internal.EterniumUI_C(158, 128, 140),
        Accent = EterniumUI._Internal.EterniumUI_C(244, 114, 182), AccentDim = EterniumUI._Internal.EterniumUI_C(190, 80, 138),
        Success = EterniumUI._Internal.EterniumUI_C(115, 200, 150), Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90), Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95), Info = EterniumUI._Internal.EterniumUI_C(244, 114, 182),
        Radius = 8, RadiusWindow = 12,
    },
    Aqua = {
        Background = EterniumUI._Internal.EterniumUI_C(8, 20, 20), Card = EterniumUI._Internal.EterniumUI_C(12, 27, 27), CardHover = EterniumUI._Internal.EterniumUI_C(17, 35, 35),
        Border = EterniumUI._Internal.EterniumUI_C(28, 52, 50), BorderHover = EterniumUI._Internal.EterniumUI_C(42, 76, 73), TabActive = EterniumUI._Internal.EterniumUI_C(14, 42, 40),
        Text = EterniumUI._Internal.EterniumUI_C(226, 242, 240), TextDim = EterniumUI._Internal.EterniumUI_C(116, 140, 138),
        Accent = EterniumUI._Internal.EterniumUI_C(45, 212, 191), AccentDim = EterniumUI._Internal.EterniumUI_C(30, 160, 144),
        Success = EterniumUI._Internal.EterniumUI_C(45, 212, 191), Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90), Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95), Info = EterniumUI._Internal.EterniumUI_C(45, 212, 191),
        Radius = 8, RadiusWindow = 12,
    },
    Nocturne = {
        Background = EterniumUI._Internal.EterniumUI_C(9, 11, 22), Card = EterniumUI._Internal.EterniumUI_C(14, 17, 30), CardHover = EterniumUI._Internal.EterniumUI_C(20, 24, 40),
        Border = EterniumUI._Internal.EterniumUI_C(30, 36, 58), BorderHover = EterniumUI._Internal.EterniumUI_C(46, 54, 86), TabActive = EterniumUI._Internal.EterniumUI_C(20, 24, 50),
        Text = EterniumUI._Internal.EterniumUI_C(228, 232, 246), TextDim = EterniumUI._Internal.EterniumUI_C(122, 130, 156),
        Accent = EterniumUI._Internal.EterniumUI_C(129, 140, 248), AccentDim = EterniumUI._Internal.EterniumUI_C(96, 105, 196),
        Success = EterniumUI._Internal.EterniumUI_C(115, 200, 150), Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90), Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95), Info = EterniumUI._Internal.EterniumUI_C(129, 140, 248),
        Radius = 6, RadiusWindow = 10,
    },
    Pumpkin = {
        Background = EterniumUI._Internal.EterniumUI_C(24, 17, 12), Card = EterniumUI._Internal.EterniumUI_C(32, 23, 16), CardHover = EterniumUI._Internal.EterniumUI_C(41, 29, 20),
        Border = EterniumUI._Internal.EterniumUI_C(58, 42, 28), BorderHover = EterniumUI._Internal.EterniumUI_C(87, 63, 42), TabActive = EterniumUI._Internal.EterniumUI_C(52, 36, 20),
        Text = EterniumUI._Internal.EterniumUI_C(244, 236, 228), TextDim = EterniumUI._Internal.EterniumUI_C(156, 140, 124),
        Accent = EterniumUI._Internal.EterniumUI_C(249, 115, 22), AccentDim = EterniumUI._Internal.EterniumUI_C(194, 87, 14),
        Success = EterniumUI._Internal.EterniumUI_C(115, 200, 150), Warning = EterniumUI._Internal.EterniumUI_C(240, 180, 90), Error = EterniumUI._Internal.EterniumUI_C(230, 95, 95), Info = EterniumUI._Internal.EterniumUI_C(249, 115, 22),
        Radius = 10, RadiusWindow = 14,
    },
}

local EterniumUI_Theme = {}
for k, v in pairs(EterniumUI_Themes.Default) do EterniumUI_Theme[k] = v end
local EterniumUI_CornerRadiusOverride
local EterniumUI_CornerSurfaces = setmetatable({}, { __mode = "k" })

local EterniumUI_ThemeAliases = {
    default = "Default", padrao = "Default",
    purple = "Purple",
    pitch = "Pitch", escuro = "Pitch", dark = "Pitch",
    light = "Light", claro = "Light",
    ocean = "Ocean", oceano = "Ocean",
    sunset = "Sunset",
    mono = "Mono",
    amethyst = "Amethyst", ametista = "Amethyst",
    rose = "Rose", rosa = "Rose",
    aqua = "Aqua", agua = "Aqua",
    nocturne = "Nocturne", noite = "Nocturne",
    pumpkin = "Pumpkin", abobora = "Pumpkin",
}

local EterniumUI_CurrentThemeName = "Default"
local EterniumUI_AccentMode = "theme"
local EterniumUI_ThemeNames = { "Default", "Purple", "Pitch", "Light", "Ocean", "Sunset", "Mono", "Amethyst", "Rose", "Aqua", "Nocturne", "Pumpkin" }
local EterniumUI_CustomThemes = {}
local EterniumUI_ThemeListListeners = {}
local EterniumUI_Painters = {}
local EterniumUI_PaintersByElement = {}
local EterniumUI_TransSurf = {}
local EterniumUI_TransFactors = {}
local EterniumUI_StrokeSurf = {}
local EterniumUI_Connections = {}
local EterniumUI_ThemeListeners = {}
local EterniumUI_GlobalTransparency = 0
local EterniumUI_ReducedMotion = false
local EterniumUI_LogoAsset = nil
local EterniumUI_LogoLoading = false
local EterniumUI_LogoRequest = 0
local EterniumUI_LogoTask = nil
local EterniumUI_LogoWatchers = {}
local EterniumUI_CurrentWindow = nil
local EterniumUI_ScaleConns = {}
local EterniumUI_MIN_SIZE = Vector2.new(420, 300)
local EterniumUI_Destroying = false
local EterniumUI_DestroyState = { complete = false, focused = {}, notifications = nil, transient = nil, gui = false, notifyGui = false }
local EterniumUI_Windows = {}
local EterniumUI_ServiceConnections = {}
local EterniumUI_TransientGuis = {}
EterniumUI._Windows = EterniumUI_Windows

function EterniumUI:SetReducedMotion(enabled)
    if EterniumUI_Destroyed then return false, "Library was destroyed" end
    if type(enabled) ~= "boolean" then return false, "Expected a boolean" end
    EterniumUI_ReducedMotion = enabled
    for _, window in ipairs(EterniumUI_Windows) do
        if window._motionToggle then window._motionToggle:Set(enabled, true) end
    end
    return true
end

function EterniumUI:GetReducedMotion() return EterniumUI_ReducedMotion end

EterniumUI._Internal.EterniumUI_ConnectGlobal = function(signal, callback)
    local connection = signal:Connect(function(...)
        if not EterniumUI_Destroyed then callback(...) end
    end)
    EterniumUI_ServiceConnections[connection] = true
    return connection
end

EterniumUI._Internal.EterniumUI_SafeCall = function(callback, ...)
    if type(callback) ~= "function" then return true end
    local ok, result = pcall(callback, ...)

    return ok, result
end

EterniumUI._Internal.EterniumUI_SafeUserCall = function(callback, ...)
    if type(callback) ~= "function" then return true end
    local caller = coroutine.running()
    if not caller or not coroutine.isyieldable() then return EterniumUI._Internal.EterniumUI_SafeCall(callback, ...) end
    local args = table.pack(...)
    local finished, waiting = false, false
    local callOk, result
    local started, startErr = pcall(task.spawn, function()
        callOk, result = pcall(callback, table.unpack(args, 1, args.n))

        finished = true
        if waiting and coroutine.status(caller) == "suspended" then
            local ok, err = pcall(task.spawn, caller)

        end
    end)
    if not started then

        return EterniumUI._Internal.EterniumUI_SafeCall(callback, table.unpack(args, 1, args.n))
    end
    if not finished then
        waiting = true
        repeat coroutine.yield() until finished
    end
    return callOk, result
end

EterniumUI._Internal.EterniumUI_Copy = function(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for k, v in pairs(value) do copy[k] = EterniumUI._Internal.EterniumUI_Copy(v) end
    return copy
end

local EterniumUI_Ease = {
    Fast = TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
    Med = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
    Slow = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    Pop = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
}

EterniumUI._Internal.EterniumUI_Animate = function(target, info, properties)
    if EterniumUI_ReducedMotion then
        local duration = math.min(tonumber(info.Time) or 0.05, 0.05)
        info = TweenInfo.new(duration, info.EasingStyle or Enum.EasingStyle.Quart, info.EasingDirection or Enum.EasingDirection.Out)
    end
    return TweenService:Create(target, info, properties)
end

local EterniumUI_Notify = { Position = "BottomRight" }
EterniumUI_Notify.Queue = {}
EterniumUI_Notify.Visible = {}
EterniumUI_Notify.Max = 6

local EterniumUI_HoveredSlider = nil
local EterniumUI_Pointer = { input = nil, move = nil, finish = nil, ready = false }
EterniumUI._Internal.EterniumUI_StartPointer = function(input, move, finish)
    if EterniumUI_Pointer.finish then EterniumUI._Internal.EterniumUI_SafeCall(EterniumUI_Pointer.finish) end
    EterniumUI_Pointer.input, EterniumUI_Pointer.move, EterniumUI_Pointer.finish = input, move, finish
    if EterniumUI_Pointer.ready then return end
    EterniumUI_Pointer.ready = true
    EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputChanged, function(event)
        local active = EterniumUI_Pointer.input
        if not active or not EterniumUI_Pointer.move then return end
        if (active.UserInputType == Enum.UserInputType.Touch and event == active) or
           (active.UserInputType == Enum.UserInputType.MouseButton1 and event.UserInputType == Enum.UserInputType.MouseMovement) then
            EterniumUI._Internal.EterniumUI_SafeCall(EterniumUI_Pointer.move, event)
        end
    end)
    EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputEnded, function(event)
        local active = EterniumUI_Pointer.input
        if active and (event == active or (active.UserInputType == Enum.UserInputType.MouseButton1 and event.UserInputType == Enum.UserInputType.MouseButton1)) then
            local done = EterniumUI_Pointer.finish
            EterniumUI_Pointer.input, EterniumUI_Pointer.move, EterniumUI_Pointer.finish = nil, nil, nil
            EterniumUI._Internal.EterniumUI_SafeCall(done)
        end
    end)
end
local EterniumUI_CapturingKeybind = nil
local EterniumUI_LastCaptureInput = nil
local EterniumUI_KeybindHandlers, EterniumUI_KeybindDispatcherReady = {}, false
EterniumUI._Internal.EterniumUI_RegisterKeybind = function(callback)
    table.insert(EterniumUI_KeybindHandlers, callback)
    if EterniumUI_KeybindDispatcherReady then return end
    EterniumUI_KeybindDispatcherReady = true
    EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputBegan, function(input, processed)
        for _, handler in ipairs(EterniumUI_KeybindHandlers) do EterniumUI._Internal.EterniumUI_SafeCall(handler, input, processed) end
    end)
    EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputEnded, function(input)
        local capture = EterniumUI_CapturingKeybind
        if capture and capture._captureEnded then EterniumUI._Internal.EterniumUI_SafeCall(capture._captureEnded, input) end
    end)
end
EterniumUI._Internal.EterniumUI_CurrentModifiers = function(excluded)
    local function down(key) return key ~= excluded and UserInputService:IsKeyDown(key) end
    local result = ""
    if down(Enum.KeyCode.LeftControl) or down(Enum.KeyCode.RightControl) then result = result .. "Ctrl+" end
    if down(Enum.KeyCode.LeftShift) or down(Enum.KeyCode.RightShift) then result = result .. "Shift+" end
    if down(Enum.KeyCode.LeftAlt) or down(Enum.KeyCode.RightAlt) then result = result .. "Alt+" end
    return result
end
EterniumUI._Internal.EterniumUI_ModifierToken = function(key)
    if key == Enum.KeyCode.LeftControl or key == Enum.KeyCode.RightControl then return "Ctrl+" end
    if key == Enum.KeyCode.LeftShift or key == Enum.KeyCode.RightShift then return "Shift+" end
    if key == Enum.KeyCode.LeftAlt or key == Enum.KeyCode.RightAlt then return "Alt+" end
    return nil
end
EterniumUI._Internal.EterniumUI_UpgradeMinimizeKey = function(data)
    local entry, meta = data._minimize_key, data._meta
    if type(entry) ~= "table" or type(entry.value) ~= "string" or type(entry.mods) ~= "string" then return end
    if type(meta) == "table" and type(meta.minimizeKeyFormat) == "number" and meta.minimizeKeyFormat >= 2 then return end
    local key = Enum.KeyCode[entry.value]
    local token = key and EterniumUI._Internal.EterniumUI_ModifierToken(key)
    if not token then return end
    local first, last = entry.mods:find(token, 1, true)
    if first then entry.mods = entry.mods:sub(1, first - 1) .. entry.mods:sub(last + 1) end
end
local EterniumUI_SliderDispatcherReady = false
EterniumUI._Internal.EterniumUI_EnsureSliderDispatcher = function()
    if EterniumUI_SliderDispatcherReady then return end
    EterniumUI_SliderDispatcherReady = true
    EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputBegan, function(i, p)
        if p or EterniumUI_CapturingKeybind then return end
        local slider = EterniumUI_HoveredSlider
        if not slider or UserInputService:GetFocusedTextBox() then return end
        local left = i.KeyCode == Enum.KeyCode.Left or i.KeyCode == Enum.KeyCode.DPadLeft
        local right = i.KeyCode == Enum.KeyCode.Right or i.KeyCode == Enum.KeyCode.DPadRight
        if not left and not right then return end
        if not slider.isVisible() then
            if EterniumUI_HoveredSlider == slider then EterniumUI_HoveredSlider = nil end
            return
        end
        if left then slider.dec() else slider.inc() end
    end)
end

EterniumUI._Internal.EterniumUI_Paint = function(fn, element)
    local entry = { fn = fn, element = element }
    table.insert(EterniumUI_Painters, entry)
    if element then
        if not EterniumUI_PaintersByElement[element] then
            EterniumUI_PaintersByElement[element] = {}
        end
        table.insert(EterniumUI_PaintersByElement[element], entry)
    end
    return entry
end

EterniumUI._Internal.EterniumUI_ClearPaintersFor = function(elementOrElements)
    local elements = typeof(elementOrElements) == "Instance" and { elementOrElements } or elementOrElements
    local removed, any = {}, false
    for _, element in ipairs(elements) do
        local list = EterniumUI_PaintersByElement[element]
        if list then
            for _, entry in ipairs(list) do removed[entry] = true end
            EterniumUI_PaintersByElement[element] = nil
            any = true
        end
    end
    if not any then return end
    local count, write = #EterniumUI_Painters, 1
    for read = 1, count do
        local entry = EterniumUI_Painters[read]
        if not removed[entry] then
            if read ~= write then EterniumUI_Painters[write] = entry end
            write = write + 1
        end
    end
    for i = write, count do EterniumUI_Painters[i] = nil end
end

EterniumUI._Internal.EterniumUI_Connect = function(element, signal, fn)
    local conn = signal:Connect(function(...)
        if not EterniumUI_Destroyed then fn(...) end
    end)
    if not EterniumUI_Connections[element] then EterniumUI_Connections[element] = {} end
    table.insert(EterniumUI_Connections[element], conn)
    return conn
end

EterniumUI._Internal.EterniumUI_RegTrans = function(inst, factor)
    local f = factor or 0.55
    table.insert(EterniumUI_TransSurf, inst)
    EterniumUI_TransFactors[inst] = f
    inst.BackgroundTransparency = EterniumUI_GlobalTransparency * f
    return inst
end

EterniumUI._Internal.EterniumUI_OnThemeChange = function(fn)
    table.insert(EterniumUI_ThemeListeners, fn)
    return fn
end

local EterniumUI_RepaintQueued = false
EterniumUI._Internal.EterniumUI_Repaint = function()
    if EterniumUI_RepaintQueued then return end
    EterniumUI_RepaintQueued = true
    task.defer(function()
        EterniumUI_RepaintQueued = false
        for i = #EterniumUI_Painters, 1, -1 do
            local entry = EterniumUI_Painters[i]
            local ok = pcall(entry.fn)
            if not ok then table.remove(EterniumUI_Painters, i) end
        end
    end)
end

EterniumUI._Internal.EterniumUI_OnLocaleChange(function() EterniumUI._Internal.EterniumUI_Repaint() end)

EterniumUI._Internal.EterniumUI_ColorsEqual = function(a, b)
    return typeof(a) == "Color3" and typeof(b) == "Color3" and
        math.abs(a.R - b.R) < 0.00001 and math.abs(a.G - b.G) < 0.00001 and math.abs(a.B - b.B) < 0.00001
end

EterniumUI._Internal.EterniumUI_SyncAccentControls = function(cancelPending)
    for _, window in ipairs(EterniumUI_Windows) do
        local picker = window._accentPicker
        if picker and picker._row and picker._row.Parent and (not EterniumUI._Internal.EterniumUI_ColorsEqual(picker.Value, EterniumUI_Theme.Accent) or (cancelPending and window._pendingColorUpdates and window._pendingColorUpdates[picker])) then
            picker:Set(EterniumUI_Theme.Accent, true)
        end
    end
end

EterniumUI._Internal.EterniumUI_SetAccentColor = function(color, useThemeAccent)
    if typeof(color) ~= "Color3" then return false, "Expected a Color3" end
    EterniumUI_AccentMode = useThemeAccent and "theme" or "custom"
    EterniumUI_Theme.Accent = color
    local original = EterniumUI_Themes[EterniumUI_CurrentThemeName] or EterniumUI_Themes.Default
    if EterniumUI._Internal.EterniumUI_ColorsEqual(color, original.Accent) then
        EterniumUI_Theme.AccentDim = original.AccentDim
    else
        EterniumUI_Theme.AccentDim = EterniumUI._Internal.EterniumUI_C(math.floor(color.R * 255 * 0.75), math.floor(color.G * 255 * 0.75), math.floor(color.B * 255 * 0.75))
    end
    EterniumUI._Internal.EterniumUI_Repaint()
    EterniumUI._Internal.EterniumUI_SyncAccentControls(useThemeAccent)
    return true
end

EterniumUI._Internal.EterniumUI_ApplyThemeAndRepaint = function(name)
    local clean = tostring(name):lower():gsub("^%s+", ""):gsub("%s+$", "")
    local resolved = EterniumUI_ThemeAliases[clean] or name
    local t = EterniumUI_Themes[resolved] or EterniumUI_Themes.Default
    EterniumUI_CurrentThemeName = resolved
    EterniumUI_AccentMode = "theme"
    for k, v in pairs(t) do EterniumUI_Theme[k] = v end
    if not EterniumUI_Theme.Radius then EterniumUI_Theme.Radius = 6 end
    if not EterniumUI_Theme.RadiusWindow then EterniumUI_Theme.RadiusWindow = 10 end
    EterniumUI._Internal.EterniumUI_Repaint()
    EterniumUI._Internal.EterniumUI_SyncAccentControls(true)
    for _, fn in ipairs(EterniumUI_ThemeListeners) do
        pcall(fn, EterniumUI_CurrentThemeName)
    end
end

function EterniumUI:SetTheme(name)
    if EterniumUI_Destroyed then return false, "Library was destroyed" end
    EterniumUI._Internal.EterniumUI_ApplyThemeAndRepaint(name)
end

function EterniumUI:OnThemeChanged(callback)
    if EterniumUI_Destroyed or type(callback) ~= "function" then return false end
    return EterniumUI._Internal.EterniumUI_OnThemeChange(callback)
end

function EterniumUI:GetTheme()
    return EterniumUI_CurrentThemeName
end

function EterniumUI:SetCornerRadius(value)
    if EterniumUI_Destroyed then return false, "Library was destroyed" end
    local radius = tonumber(value)
    if not radius or radius ~= radius then return false, "Expected a number" end
    radius = math.clamp(radius, 0, 20)
    EterniumUI_CornerRadiusOverride = radius
    for corner, themeField in pairs(EterniumUI_CornerSurfaces) do
        if corner.Parent then
            corner.CornerRadius = UDim.new(0, radius)
        else
            EterniumUI_CornerSurfaces[corner] = nil
        end
    end
    return true
end

function EterniumUI:SetNotifyPosition(position)
    if EterniumUI_Destroyed then return false, "Library was destroyed" end
    local value = tostring(position or "BottomRight")
    local normalized = value:lower():gsub("[^a-z]", "")
    local positions = {
        bottomleft = "BottomLeft",
        bottomright = "BottomRight",
        topleft = "TopLeft",
        topright = "TopRight",
        left = "BottomLeft",
        right = "BottomRight",
    }
    local resolved = positions[normalized]
    if not resolved then return false, "Unsupported notification position" end
    EterniumUI_Notify.Position = resolved
    EterniumUI_Notify.UpdatePosition()
    return true
end

function EterniumUI:ListThemes()
    return table.clone(EterniumUI_ThemeNames)
end

function EterniumUI:RegisterTheme(name, colors, base)
    if EterniumUI_Destroyed then return false, "Library was destroyed" end
    if type(name) ~= "string" or type(colors) ~= "table" then return false, "Expected a theme name and a table of colors" end
    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" or #name > 80 then return false, "Invalid theme name" end
    local key = name:lower()
    local existing = EterniumUI_ThemeAliases[key]
    if existing and not EterniumUI_CustomThemes[existing] then return false, "A built-in theme or alias already uses this name" end
    if existing then name = existing end
    local baseName = type(base) == "string" and (EterniumUI_ThemeAliases[base:lower()] or base) or "Default"
    local parent = EterniumUI_Themes[baseName]
    if not parent then return false, "Unknown base theme" end
    local result = {}
    for k, v in pairs(parent) do result[k] = v end
    for k, v in pairs(colors) do
        if EterniumUI_Themes.Default[k] == nil then return false, "Unknown theme field: " .. tostring(k) end
        if typeof(v) ~= typeof(EterniumUI_Themes.Default[k]) then return false, "Invalid value for theme field: " .. tostring(k) end
        if type(v) == "number" and (v ~= v or v < 0 or v > 100) then return false, "Invalid radius: " .. tostring(k) end
        result[k] = v
    end
    if colors.Accent and colors.AccentDim == nil then
        result.AccentDim = Color3.new(colors.Accent.R * 0.75, colors.Accent.G * 0.75, colors.Accent.B * 0.75)
    end
    if not EterniumUI_CustomThemes[name] then table.insert(EterniumUI_ThemeNames, name) end
    EterniumUI_CustomThemes[name] = true
    EterniumUI_Themes[name] = result
    EterniumUI_ThemeAliases[key] = name
    for _, fn in ipairs(EterniumUI_ThemeListListeners) do pcall(fn, table.clone(EterniumUI_ThemeNames)) end
    if EterniumUI_CurrentThemeName == name then EterniumUI._Internal.EterniumUI_ApplyThemeAndRepaint(name) end
    return true
end

function EterniumUI:SetAccent(color)
    if EterniumUI_Destroyed then return false, "Library was destroyed" end
    return EterniumUI._Internal.EterniumUI_SetAccentColor(color)
end

local function EterniumUI_HasFunction(value)
    return type(value) == "function"
end
local EterniumUI_HasHttpRequest = EterniumUI_HasFunction(request)
    or EterniumUI_HasFunction(http_request)
    or (type(syn) == "table" and EterniumUI_HasFunction(syn.request))
    or (type(http) == "table" and EterniumUI_HasFunction(http.request))
EterniumUI.Compat = {
    files = EterniumUI_HasFunction(writefile) and EterniumUI_HasFunction(readfile) and EterniumUI_HasFunction(isfile),
    folders = EterniumUI_HasFunction(makefolder) and EterniumUI_HasFunction(isfolder),
    list = EterniumUI_HasFunction(listfiles),
    delete = EterniumUI_HasFunction(delfile) and EterniumUI_HasFunction(isfile),
    configSave = EterniumUI_HasFunction(writefile) and EterniumUI_HasFunction(makefolder) and EterniumUI_HasFunction(isfolder),
    configLoad = EterniumUI_HasFunction(readfile) and EterniumUI_HasFunction(isfile),
    configList = EterniumUI_HasFunction(listfiles) and EterniumUI_HasFunction(isfolder),
    configDelete = EterniumUI_HasFunction(delfile) and EterniumUI_HasFunction(isfile),
    clipboard = EterniumUI_HasFunction(setclipboard) or EterniumUI_HasFunction(toclipboard),
    hui = EterniumUI_HasFunction(gethui),
    protect = EterniumUI_HasFunction(protectgui),
    http = EterniumUI_HasHttpRequest,
    hooks = EterniumUI_HasFunction(hookmetamethod) and EterniumUI_HasFunction(getnamecallmethod),
    drawing = type(Drawing) == "table" and EterniumUI_HasFunction(Drawing.new),
}

local EterniumUI_DefaultLogoData = "iVBORw0KGgoAAAANSUhEUgAAAQsAAAE6CAYAAAABc3daAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAOdEVYdFNvZnR3YXJlAEZpZ21hnrGWYwAABWpJREFUeAHt3NFRI0cUQNGWi3/IYJWBCWlDWWdiZ+AUnIGdgTORh7XGKyiJvawRmpHOqepqSRR/cKv7IbTZTQbAd/w0AAKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxABKxAJK7waV92Ww2vwxYOCcLIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELIBELILkbwFXZ7XbbaXuY1rx/Ong87182m81v4w3EAlbgSADux/MAzI8fxpmIBVzIFID5l3u7X/fjeRAO94sTC3hnr1wDnjyObyeAs50CzkEsIDhxCtiOD7wGXJpYcLPWdg24NLHg6py4BrwMw1WfAs5BLFiN/UlgO/699x9eAx72r43hFHA2YsFinIjB/NxJ4MLEgg9zcD0QgxUSC97NkRg8HjwXg5UTCzIxuG1iwX9exODw/wnEALG4Jd+JwXbAK8TiiuxjMC8x4F2JxYqciMHhgrMRiwURA5ZMLC7v8xSJz0MMWDixuLztgBXwGZxAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAIhZAcje4tF/3Cz7SX+ONxOLy/t5sNn8MWDjXECARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyARCyC5GwAHdrvddtoepvU4rftpfX0uFnBDphA8RWC7X5/2++Fr21PfKxZwJfYhmE8ET/scg3nNX/8hYgEr8EoIDl/74RAUYgELsJ8TzOt+PD8RPK2zhqAQCzizUwPD8e1EsB0rIBbwPxyE4Gk/djXYjishFnDCuQeGayMW3KQlDAzXRiy4Si8GhsfeTyAEbyQWrM61DAzXRixYlFsaGK6NWPBhXrzV+NjAcDtYLLHgXRgYXj+xIHllYCgEN0IsODUwnJc5AV+JxZXzlwPei1is2JGB4c8jfjYBvJVYLJSBIUuzmX4od4NL+n1afw4hYOHEAkh8ujeQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQiAWQ/APUH6mCV+sc5wAAAABJRU5ErkJggg=="

EterniumUI._Internal.EterniumUI_DecodeLogo = function(value)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local bytes, accumulator, bits = {}, 0, 0
    for i = 1, #value do
        local character = value:sub(i, i)
        if character == "=" then break end
        local index = alphabet:find(character, 1, true)
        if not index then return nil end
        accumulator = accumulator * 64 + index - 1
        bits = bits + 6
        if bits >= 8 then
            bits = bits - 8
            local divisor = 2 ^ bits
            table.insert(bytes, string.char(math.floor(accumulator / divisor)))
            accumulator = accumulator % divisor
        end
    end
    return table.concat(bytes)
end

EterniumUI._Internal.EterniumUI_SetLogoAsset = function(asset)
    if type(asset) ~= "string" or asset == "" then return false end
    EterniumUI_LogoAsset = asset
    for owner, callback in pairs(EterniumUI_LogoWatchers) do
        if owner.Parent then EterniumUI._Internal.EterniumUI_SafeCall(callback, asset) end
    end
    table.clear(EterniumUI_LogoWatchers)
    return true
end

EterniumUI._Internal.EterniumUI_CancelTask = function(pending)
    if not pending then return end
    if type(pending) == "thread" and (pending == coroutine.running() or coroutine.status(pending) ~= "suspended") then return end
    pcall(task.cancel, pending)
end

EterniumUI._Internal.EterniumUI_CancelLogoTask = function()
    local pending = EterniumUI_LogoTask
    EterniumUI_LogoTask = nil
    EterniumUI._Internal.EterniumUI_CancelTask(pending)
end

EterniumUI._Internal.EterniumUI_LoadLogo = function(options)
    local supplied = options.LogoAsset
    if type(supplied) == "number" then supplied = "rbxassetid://" .. tostring(supplied) end
    if type(supplied) == "string" and supplied ~= "" then
        EterniumUI_LogoRequest = EterniumUI_LogoRequest + 1
        EterniumUI._Internal.EterniumUI_CancelLogoTask()
        EterniumUI_LogoLoading = false
        EterniumUI._Internal.EterniumUI_SetLogoAsset(supplied)
        return
    end
    if options.LoadLogo == false or EterniumUI_LogoAsset or EterniumUI_LogoLoading then return end
    local customAsset = type(getcustomasset) == "function" and getcustomasset or
        (type(getsynasset) == "function" and getsynasset or nil)
    if not customAsset or type(isfile) ~= "function" then return end
    local url = "eazyui-embedded-logo"
    local maxBytes = math.clamp(tonumber(options.LogoMaxBytes) or 4 * 1024 * 1024, 1024, 16 * 1024 * 1024)
    local hash = 0
    for i = 1, #url do hash = (hash * 131 + string.byte(url, i)) % 2147483647 end
    local filename = type(options.LogoCacheFile) == "string" and options.LogoCacheFile ~= "" and options.LogoCacheFile or
        ("eazyui_logo_" .. tostring(hash) .. ".png")
    local cached, existing = pcall(function()
        if isfile(filename) then return customAsset(filename) end
    end)
    if cached and type(existing) == "string" and existing ~= "" then
        EterniumUI._Internal.EterniumUI_SetLogoAsset(existing)
        return
    end
    if type(writefile) ~= "function" then return end
    EterniumUI_LogoRequest = EterniumUI_LogoRequest + 1
    local requestId = EterniumUI_LogoRequest
    EterniumUI_LogoLoading = true
    EterniumUI_LogoTask = task.defer(function()
        if EterniumUI_Destroyed or requestId ~= EterniumUI_LogoRequest then return end
        local ok, result = pcall(function()
            local data
            local data = EterniumUI._Internal.EterniumUI_DecodeLogo(EterniumUI_DefaultLogoData)
            if type(data) ~= "string" or data:sub(1, 8) ~= string.char(137, 80, 78, 71, 13, 10, 26, 10) then
                error("The logo response is not a PNG image")
            end
            if #data > maxBytes then error("The logo exceeds the configured size limit") end
            if EterniumUI_Destroyed or requestId ~= EterniumUI_LogoRequest then return nil end
            writefile(filename, data)
            return customAsset(filename)
        end)
        if EterniumUI_Destroyed or requestId ~= EterniumUI_LogoRequest then return end
        EterniumUI_LogoTask = nil
        EterniumUI_LogoLoading = false
        if ok and EterniumUI._Internal.EterniumUI_SetLogoAsset(result) then return end
        table.clear(EterniumUI_LogoWatchers)

    end)
end

EterniumUI._Internal.EterniumUI_CreateLogo = function(parent, size, color)
    local root = Instance.new("Frame")
    root.Name = "EterniumUI_Logo"
    root.Size = UDim2.fromOffset(size, size)
    root.BackgroundTransparency = 1
    root.Parent = parent
    local mark = Instance.new("Frame")
    mark.Name = "EterniumUI_LogoFallback"
    mark.AnchorPoint = Vector2.new(0.5, 0.5)
    mark.Position = UDim2.fromScale(0.5, 0.5)
    mark.Size = UDim2.fromScale(0.85, 1)
    mark.BackgroundTransparency = 1
    mark.Parent = root
    local bars = {}
    local function bar(x, y, w, h)
        local part = Instance.new("Frame")
        part.Position = UDim2.fromScale(x, y)
        part.Size = UDim2.fromScale(w, h)
        part.BorderSizePixel = 0
        part.Parent = mark
        table.insert(bars, part)
    end
    bar(0, 0, 0.36, 1)
    bar(0, 0, 1, 0.233)
    bar(0, 0.425, 0.95, 0.22)
    bar(0, 0.77, 1, 0.23)
    local image = Instance.new("ImageLabel")
    image.Name = "EterniumUI_LogoImage"
    image.Size = UDim2.fromScale(1, 1)
    image.BackgroundTransparency = 1
    image.ScaleType = Enum.ScaleType.Fit
    image.Active = false
    image.Image = ""
    image.Visible = false
    image.Parent = root
    local function repaint()
        local shade = color()
        image.ImageColor3 = shade
        for _, part in ipairs(bars) do part.BackgroundColor3 = shade end
    end
    repaint()
    EterniumUI._Internal.EterniumUI_Paint(repaint, root)
    local fetchConnection
    local function setImage(asset)
        if not image.Parent then return end
        if fetchConnection then fetchConnection:Disconnect(); fetchConnection = nil end
        mark.Visible = false
        image.Image = asset
        image.Visible = true
        if asset:match("^rbxassetid://%d+$") then
            pcall(function()
                local provider = game:GetService("ContentProvider")
                local function updateStatus(status)
                    if not image.Parent or image.Image ~= asset then return end
                    if status == Enum.AssetFetchStatus.Failure then
                        image.Visible = false
                        mark.Visible = true
                    else
                        mark.Visible = false
                        image.Visible = true
                    end
                end
                fetchConnection = provider:GetAssetFetchStatusChangedSignal(asset):Connect(updateStatus)
                updateStatus(provider:GetAssetFetchStatus(asset))
            end)
        end
    end
    if EterniumUI_LogoAsset then
        setImage(EterniumUI_LogoAsset)
    elseif EterniumUI_LogoLoading then
        EterniumUI_LogoWatchers[root] = setImage
    end
    root.Destroying:Connect(function()
        if fetchConnection then fetchConnection:Disconnect(); fetchConnection = nil end
        EterniumUI_LogoWatchers[root] = nil
        EterniumUI._Internal.EterniumUI_ClearPaintersFor(root)
    end)
    return root
end

local _ICON_LICENSE = [=[
MIT License
Copyright (c) 2025 Footages
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:
The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]=]

local EterniumUI_IconSets = { lucide = {
    ["house"] = "rbxassetid://98755624629571",
    ["crosshair"] = "rbxassetid://134242818164054",
    ["palette"] = "rbxassetid://86350350950064",
    ["eye"] = "rbxassetid://100033680381365",
    ["trending-up"] = "rbxassetid://81819858538839",
    ["zap"] = "rbxassetid://130551565616516",
    ["navigation"] = "rbxassetid://79308213542922",
    ["users"] = "rbxassetid://115398113982385",
    ["globe"] = "rbxassetid://114238209622913",
    ["star"] = "rbxassetid://136141469398409",
    ["sliders-horizontal"] = "rbxassetid://85538382643347",
    ["sliders"] = "rbxassetid://85538382643347",
    ["info"] = "rbxassetid://124560466474914",
}, phosphor = {} }
local EterniumUI_IconAliases = {
    home = "house",
    edit = "pencil",
    refresh = "refresh-cw",
    sliders = "sliders-horizontal",
    warning = "triangle-alert",
    unlock = "lock-open",
    error = "circle-x",
    success = "circle-check",
    target = "crosshair",
    dashboard = "layout-dashboard",
    gym = "dumbbell",
    auto = "activity",
}
EterniumUI._Internal.EterniumUI_NormalizeIcon = function(icon)
    if type(icon) ~= "string" then return nil end
    local _, name = icon:match("^(%w+):(.+)$")
    name = (name or icon):lower():gsub("^%s+", ""):gsub("%s+$", "")
    name = name:gsub("[%s_]+", "-")
    return EterniumUI_IconAliases[name] or name
end
local EterniumUI_IconState, EterniumUI_Lucide = "idle", nil
local EterniumUI_IconWatchers = setmetatable({}, { __mode = "k" })
local EterniumUI_LucideSource = "https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/d64d9e669ba2b9aad9491dbbf6a8443b3ffd173d/source.lua"

EterniumUI._Internal.EterniumUI_ResolveIcon = function(icon)
    if type(icon) == "string" then
        if icon:match("^rbxassetid://%d+$") then return { Url = icon } end
        local set = icon:match("^(%w+):")
        set = (set or "lucide"):lower()
        local name = EterniumUI._Internal.EterniumUI_NormalizeIcon(icon)
        if set == "lucide" and EterniumUI_IconState == "ready" and EterniumUI_Lucide then
            local success, data = pcall(EterniumUI_Lucide.GetAsset, name)
            if success and type(data) == "table" and type(data.Url) == "string" and data.Url ~= "" then
                return data
            end
        end
        local iconSet = EterniumUI_IconSets[set]
        if not iconSet then return nil end
        local asset = iconSet[name]
        if not asset and set == "lucide" then
            local alias = EterniumUI_IconAliases[name]
            asset = alias and iconSet[alias] or nil
        end
        return asset and { Url = asset } or nil
    elseif type(icon) == "number" then
        return { Url = "rbxassetid://" .. tostring(icon) }
    end
    return nil
end

EterniumUI._Internal.EterniumUI_SetIconImage = function(image, icon)
    local resolved = EterniumUI._Internal.EterniumUI_ResolveIcon(icon)
    local asset = resolved and resolved.Url
    image.Image = asset or ""
    image.ImageRectSize = resolved and resolved.ImageRectSize or Vector2.new(0, 0)
    image.ImageRectOffset = resolved and resolved.ImageRectOffset or Vector2.new(0, 0)
    local placeholder = image:FindFirstChild("EterniumUI_IconPlaceholder")
    if asset then
        image.BackgroundTransparency = 1
        if placeholder then placeholder:Destroy() end
    else
        image.BackgroundColor3 = EterniumUI_Theme.TextDim
        image.BackgroundTransparency = 0.7
        if not placeholder then
            placeholder = Instance.new("UICorner")
            placeholder.Name = "EterniumUI_IconPlaceholder"
            placeholder.CornerRadius = UDim.new(0, 3)
            placeholder.Parent = image
        end
    end
    if EterniumUI_IconState == "loading" and type(icon) == "string" and not icon:match("^rbxassetid://%d+$") then
        EterniumUI_IconWatchers[image] = icon
    else
        EterniumUI_IconWatchers[image] = nil
    end
end

EterniumUI._Internal.EterniumUI_LoadIconList = function()
    if EterniumUI_IconState ~= "idle" then return end
    EterniumUI_IconState = "loading"
    task.spawn(function()
        local success, library = pcall(function()
            local source
            local folder = "Eternium"
            local iconFolder = "Eternium/Assets"
            local iconFile = iconFolder .. "/lucide.lua"
            if type(isfolder) == "function" and type(makefolder) == "function" then
                if not isfolder(folder) then pcall(makefolder, folder) end
                if not isfolder(iconFolder) then pcall(makefolder, iconFolder) end
            end
            if type(readfile) == "function" and type(isfile) == "function" and isfile(iconFile) then
                local ok, cached = pcall(readfile, iconFile)
                if ok and type(cached) == "string" and #cached > 100 then source = cached end
            end
            if not source then
                source = game:HttpGet(EterniumUI_LucideSource)
                if type(source) ~= "string" or source == "" then error("Lucide source unavailable") end
                if type(writefile) == "function" then pcall(writefile, iconFile, source) end
            end
            if type(source) ~= "string" or source == "" then error("Lucide source unavailable") end
            if type(loadstring) ~= "function" then error("Dynamic compilation unavailable") end
            local chunk = loadstring(source, "@Eternium/Assets/lucide.lua")
            if type(chunk) ~= "function" then error("Lucide source could not be compiled") end
            local result = chunk()
            if type(result) ~= "table" or type(result.GetAsset) ~= "function" then error("Lucide library is invalid") end
            return result
        end)
        if success then
            EterniumUI_Lucide = library
            EterniumUI_IconState = "ready"
        else
            EterniumUI_IconState = "failed"
        end
        local pending = {}
        for image, icon in pairs(EterniumUI_IconWatchers) do
            table.insert(pending, { image, icon })
            EterniumUI_IconWatchers[image] = nil
        end
        for _, entry in ipairs(pending) do
            local image, icon = entry[1], entry[2]
            if image and image.Parent then
                pcall(EterniumUI._Internal.EterniumUI_SetIconImage, image, icon)
            end
        end
    end)
end

EterniumUI._Internal.EterniumUI_CreateIcon = function(parent, icon, size)
    local img = Instance.new("ImageLabel")
    img.BackgroundTransparency = 1
    img.Size = UDim2.fromOffset(size or 16, size or 16)
    img.ScaleType = Enum.ScaleType.Fit
    img.Parent = parent
    if type(icon) == "string" and not icon:match("^rbxassetid://%d+$") then EterniumUI._Internal.EterniumUI_LoadIconList() end
    EterniumUI._Internal.EterniumUI_SetIconImage(img, icon)
    if EterniumUI_IconWatchers[img] then
        img.Destroying:Connect(function() EterniumUI_IconWatchers[img] = nil end)
    end
    return img
end

EterniumUI._Internal.EterniumUI_HasIcon = function(icon)
    if not icon then return false end
    return icon.Image ~= ""
end

EterniumUI._Internal.EterniumUI_CreateButtonIcon = function(button, icon, size, color)
    local img = EterniumUI._Internal.EterniumUI_CreateIcon(button, icon, size)
    img.Name = "EterniumUI_ButtonIcon"
    img.AnchorPoint = Vector2.new(0.5, 0.5)
    img.Position = UDim2.fromScale(0.5, 0.5)
    img.ImageColor3 = color or EterniumUI_Theme.TextDim
    img.ZIndex = button.ZIndex
    return img
end
EterniumUI._Internal.EterniumUI_ButtonIcon = function(button)
    return button:FindFirstChild("EterniumUI_ButtonIcon")
end
EterniumUI._Internal.EterniumUI_SetButtonIconColor = function(button, color)
    local img = EterniumUI._Internal.EterniumUI_ButtonIcon(button)
    if img then img.ImageColor3 = color end
end

local EterniumUI_Visual = {
    RowInset = 14,
    RowHeight = 52,
    ControlText = 14,
    DetailText = 12,
    SectionHeight = 44,
    SectionPadding = 4,
}
local EterniumUI_TITLEBAR_HEIGHT = 54
local EterniumUI_NOTIFY_WIDTH = 300
local EterniumUI_ConfigFolder = "Eternium_Data"

EterniumUI._Internal.EterniumUI_KeyFilePath = function(configId)
    local safeId = tostring(configId or "global"):gsub("[^%w%-_]", "_")
    return "eazyui_key_" .. safeId .. ".json"
end

EterniumUI._Internal.EterniumUI_RandName = function(base)
    return base .. "_" .. tostring(math.random(10000000, 99999999))
end

EterniumUI._Internal.EterniumUI_GuiParent = function()
    if type(gethui) == "function" then
        local ok, parent = pcall(gethui)
        if ok and parent then return parent end
    end
    local playerGui
    pcall(function()
        local player = game:GetService("Players").LocalPlayer
        if player then playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui") end
    end)
    return playerGui or CoreGui
end

EterniumUI._Internal.EterniumUI_InitGui = function(gui, order)
    gui.DisplayOrder = 1000 + order
    local applied = pcall(function() gui.OnTopOfCoreBlur = true end)
    if applied then
        local readable, value = pcall(function() return gui.OnTopOfCoreBlur end)
        if readable and value == false then applied = false end
    end
    if not applied and type(sethiddenproperty) == "function" then
        applied = pcall(sethiddenproperty, gui, "OnTopOfCoreBlur", true)
        if applied and type(gethiddenproperty) == "function" then
            local readable, value = pcall(gethiddenproperty, gui, "OnTopOfCoreBlur")
            if readable and value == false then applied = false end
        end
    end
    if not applied and type(setscriptable) == "function" and type(isscriptable) == "function" then
        local known, previous = pcall(isscriptable, gui, "OnTopOfCoreBlur")
        if known and type(previous) == "boolean" then
            local opened = pcall(setscriptable, gui, "OnTopOfCoreBlur", true)
            if opened then pcall(function() gui.OnTopOfCoreBlur = true end) end
            pcall(setscriptable, gui, "OnTopOfCoreBlur", previous)
        end
    end
    gui.Parent = EterniumUI._Internal.EterniumUI_GuiParent()
    if protectgui then pcall(function() protectgui(gui) end) end
end

EterniumUI._Internal.EterniumUI_Clamp = function(v, lo, hi) return math.clamp(v, lo, hi) end
EterniumUI._Internal.EterniumUI_ResponsiveMinimum = function(base, available)
    return math.min(base, available, math.max(1, available - 96))
end

EterniumUI._Internal.EterniumUI_Snap = function(v, minimum, maximum, step)
    v = EterniumUI._Internal.EterniumUI_Clamp(tonumber(v) or minimum, minimum, maximum)
    if step <= 0 then return v end
    local snapped = minimum + math.floor((v - minimum) / step + 0.5) * step
    return EterniumUI._Internal.EterniumUI_Clamp(snapped, minimum, maximum)
end

EterniumUI._Internal.EterniumUI_NumberPrecision = function(number)
    local decimals, scaled = 0, math.abs(number)
    while decimals < 15 do
        local difference = math.abs(scaled - math.floor(scaled + 0.5))
        local tolerance = math.max(1, scaled) * 0.000000000000002
        if difference <= tolerance and (scaled == 0 or scaled >= 0.5) then break end
        decimals = decimals + 1
        scaled = scaled * 10
    end
    return decimals
end

EterniumUI._Internal.EterniumUI_FormatStep = function(value, step)
    local decimals = math.max(EterniumUI._Internal.EterniumUI_NumberPrecision(step), EterniumUI._Internal.EterniumUI_NumberPrecision(value))
    local text = string.format("%." .. decimals .. "f", value)
    if value ~= 0 and tonumber(text) == 0 then return string.format("%.15g", value) end
    return text
end

local EterniumUI_SearchParents = {}
local EterniumUI_SearchRefresh = {}
local EterniumUI_SearchAccents = {
    ["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["ä"] = "a", ["Á"] = "a", ["À"] = "a", ["Â"] = "a", ["Ã"] = "a", ["Ä"] = "a",
    ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Ë"] = "e",
    ["í"] = "i", ["ì"] = "i", ["î"] = "i", ["ï"] = "i", ["Í"] = "i", ["Ì"] = "i", ["Î"] = "i", ["Ï"] = "i",
    ["ó"] = "o", ["ò"] = "o", ["ô"] = "o", ["õ"] = "o", ["ö"] = "o", ["Ó"] = "o", ["Ò"] = "o", ["Ô"] = "o", ["Õ"] = "o", ["Ö"] = "o",
    ["ú"] = "u", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["Ú"] = "u", ["Ù"] = "u", ["Û"] = "u", ["Ü"] = "u",
    ["ç"] = "c", ["Ç"] = "c", ["ñ"] = "n", ["Ñ"] = "n",
}
EterniumUI._Internal.EterniumUI_SearchText = function(value)
    local text = tostring(value or ""):lower()
    return (text:gsub("[\194-\244][\128-\191]*", function(c) return EterniumUI_SearchAccents[c] or c end))
end
local EterniumUI_UpperAccents = {
    ["á"] = "Á", ["à"] = "À", ["â"] = "Â", ["ã"] = "Ã", ["ä"] = "Ä", ["ç"] = "Ç",
    ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["í"] = "Í", ["ì"] = "Ì", ["î"] = "Î", ["ï"] = "Ï",
    ["ó"] = "Ó", ["ò"] = "Ò", ["ô"] = "Ô", ["õ"] = "Õ", ["ö"] = "Ö", ["ñ"] = "Ñ",
    ["ú"] = "Ú", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü",
}
EterniumUI._Internal.EterniumUI_Upper = function(value)
    return (tostring(value or ""):upper():gsub("[\194-\244][\128-\191]*", function(c) return EterniumUI_UpperAccents[c] or c end))
end
EterniumUI._Internal.EterniumUI_SetSearchText = function(row, title, description, originalTitle, originalDescription)
    if not row then return end
    local displayTitle, displayDescription = tostring(title or ""), tostring(description or "")
    local previousTitle, previousDescription = row:GetAttribute("EterniumUI_SearchTitle"), row:GetAttribute("EterniumUI_SearchDescription")
    row:SetAttribute("EterniumUI_SearchTitle", displayTitle)
    row:SetAttribute("EterniumUI_SearchDescription", displayDescription)
    local text = displayTitle .. " " .. displayDescription .. " " .. EterniumUI._Internal.EterniumUI_SearchOriginal(originalTitle) .. " " .. EterniumUI._Internal.EterniumUI_SearchOriginal(originalDescription)
    if row:GetAttribute("EterniumUI_SearchText") == text and previousTitle == displayTitle and previousDescription == displayDescription then return end
    row:SetAttribute("EterniumUI_SearchText", text)
    row:SetAttribute("EterniumUI_SearchFolded", EterniumUI._Internal.EterniumUI_SearchText(text))
    local refresh = EterniumUI_SearchRefresh[row]
    if refresh then refresh() end
end
EterniumUI._Internal.EterniumUI_LayoutChild = function(parent, child, skipSearch)
    local order = (parent:GetAttribute("EterniumUI_LayoutOrder") or 0) + 1
    parent:SetAttribute("EterniumUI_LayoutOrder", order)
    child.LayoutOrder = order
    child.Parent = parent
    local register = EterniumUI_SearchParents[parent]
    if register and not skipSearch then register(child) end
end

EterniumUI._Internal.EterniumUI_Normalize = function(a, b)
    if type(a) == "string" then
        b = type(b) == "table" and b or {}
        b.Title = b.Title or a
        return b
    end
    return type(a) == "table" and a or {}
end

local EterniumUI_Environment
EterniumUI._Internal.EterniumUI_TryEnvironment = function(candidate)
    if type(candidate) ~= "table" then return false end
    local ok = pcall(function()
        if type(candidate.EazyUIInstances) ~= "table" then candidate.EazyUIInstances = {} end
        candidate.EazyUI = candidate.EazyUI
    end)
    if ok then EterniumUI_Environment = candidate end
    return ok
end
pcall(function() if type(getgenv) == "function" then EterniumUI._Internal.EterniumUI_TryEnvironment(getgenv()) end end)
if not EterniumUI_Environment then pcall(function() EterniumUI._Internal.EterniumUI_TryEnvironment(shared) end) end
if not EterniumUI_Environment then pcall(function() EterniumUI._Internal.EterniumUI_TryEnvironment(_G) end) end
EterniumUI.Compat.instances = EterniumUI_Environment ~= nil
local EterniumUI_PreviousInstance = EterniumUI_Environment and EterniumUI_Environment.EazyUI or nil
local EterniumUI_InstanceRegistry
if EterniumUI_Environment then
    EterniumUI_InstanceRegistry = EterniumUI_Environment.EazyUIInstances
    if EterniumUI_PreviousInstance then
        local found = false
        for _, instance in ipairs(EterniumUI_InstanceRegistry) do if instance == EterniumUI_PreviousInstance then found = true; break end end
        if not found then table.insert(EterniumUI_InstanceRegistry, EterniumUI_PreviousInstance) end
    end
end
local EterniumUI_InstancePrepared = false
EterniumUI._Internal.EterniumUI_PrepareInstance = function(allowMultiple)
    if EterniumUI_InstancePrepared then return 0 end
    EterniumUI_InstancePrepared = true
    local previous = {}
    if EterniumUI_InstanceRegistry then
        for _, instance in ipairs(EterniumUI_InstanceRegistry) do
            if instance ~= EterniumUI and type(instance) == "table" and type(instance.Destroy) == "function" then table.insert(previous, instance) end
        end
    elseif EterniumUI_PreviousInstance and EterniumUI_PreviousInstance ~= EterniumUI then
        table.insert(previous, EterniumUI_PreviousInstance)
    end
    if not allowMultiple then
        local failures = {}
        for _, instance in ipairs(previous) do
            local ok, result, reason = pcall(instance.Destroy, instance)
            local failure
            if not ok then
                failure = tostring(result)
            elseif result == false then
                failure = tostring(reason or "Cleanup is already in progress")
            elseif EterniumUI_InstanceRegistry then
                local tracked = false
                for _, registered in ipairs(EterniumUI_InstanceRegistry) do
                    if registered == instance then tracked = true; break end
                end
                if tracked then
                    if result == true or type(instance._Windows) ~= "table" then
                        for i = #EterniumUI_InstanceRegistry, 1, -1 do
                            if EterniumUI_InstanceRegistry[i] == instance then table.remove(EterniumUI_InstanceRegistry, i) end
                        end
                    else
                        failure = "Previous execution did not confirm cleanup and remains registered"
                    end
                end
            end
            if failure then

                table.insert(failures, failure)
            end
        end
        pcall(function()
            if EterniumUI_Environment and EterniumUI_Environment.EazyUI == nil then EterniumUI_Environment.EazyUI = EterniumUI end
        end)
        EterniumUI_PreviousInstance = nil
        if #failures > 0 then
            EterniumUI_InstancePrepared = false
            return 0, table.concat(failures, "; ")
        end
        return 0
    end
    EterniumUI_PreviousInstance = nil
    return #previous
end

local EterniumUI_Gui = Instance.new("ScreenGui")
EterniumUI_Gui.Name = EterniumUI._Internal.EterniumUI_RandName("UI")
EterniumUI_Gui.ResetOnSpawn = false
EterniumUI_Gui.IgnoreGuiInset = true
EterniumUI_Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
EterniumUI._Internal.EterniumUI_InitGui(EterniumUI_Gui, 0)

EterniumUI._Internal.EterniumUI_IsVisible = function()
    if EterniumUI_Destroyed then return false end

    local gui = EterniumUI_Gui
    local guiOk, guiReady = pcall(function()
        return gui.Parent ~= nil and gui.Enabled
    end)
    if not guiOk or not guiReady then return false end

    local viewport = Vector2.new(1280, 720)
    pcall(function()
        local camera = workspace.CurrentCamera
        if camera then viewport = camera.ViewportSize end
    end)

    for _, window in ipairs(EterniumUI_Windows) do
        local frame = window and window.Frame
        if frame then
            local visibleOk, visible = pcall(function()
                local groupTransparency = 0
                pcall(function()
                    groupTransparency = frame.GroupTransparency
                end)
                return frame:IsDescendantOf(gui)
                    and frame.Visible
                    and groupTransparency < 0.995
                    and frame.AbsoluteSize.X > 2
                    and frame.AbsoluteSize.Y > 2
            end)
            if visibleOk and visible then
                local position = frame.AbsolutePosition
                local size = frame.AbsoluteSize
                local intersectsViewport = position.X < viewport.X
                    and position.Y < viewport.Y
                    and position.X + size.X > 0
                    and position.Y + size.Y > 0
                if intersectsViewport then return true end
            end
        end
    end

    return false
end

EterniumUI_Notify.Gui = Instance.new("ScreenGui")
EterniumUI_Notify.Gui.Name = EterniumUI._Internal.EterniumUI_RandName("Notify")
EterniumUI_Notify.Gui.ResetOnSpawn = false
EterniumUI_Notify.Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
EterniumUI._Internal.EterniumUI_InitGui(EterniumUI_Notify.Gui, 100)

EterniumUI_Notify.Container = Instance.new("Frame")
EterniumUI_Notify.Container.Size = UDim2.fromOffset(EterniumUI_NOTIFY_WIDTH, 600)
EterniumUI_Notify.Container.BackgroundTransparency = 1
EterniumUI_Notify.Container.Parent = EterniumUI_Notify.Gui

EterniumUI_Notify.Layout = Instance.new("UIListLayout")
EterniumUI_Notify.Layout.Padding = UDim.new(0, 8)
EterniumUI_Notify.Layout.Parent = EterniumUI_Notify.Container

function EterniumUI_Notify.UpdatePosition()
    local viewport = Vector2.new(1280, 720)
    pcall(function() viewport = workspace.CurrentCamera.ViewportSize end)
    EterniumUI_NOTIFY_WIDTH = math.min(300, math.max(1, viewport.X - 32))
    EterniumUI_Notify.Container.Size = UDim2.new(0, EterniumUI_NOTIFY_WIDTH, 1, -40)
    for _, entry in ipairs(EterniumUI_Notify.Visible) do
        if not entry.closed and entry.holder and entry.holder.Parent then
            if entry.resize then
                entry.resize(EterniumUI_NOTIFY_WIDTH)
            else
                entry.holder.Size = UDim2.fromOffset(EterniumUI_NOTIFY_WIDTH, entry.height)
                if entry.card then entry.card.Size = UDim2.fromOffset(EterniumUI_NOTIFY_WIDTH, entry.height) end
            end
        end
    end
    local insetY = 0
    pcall(function()
        local top, bottom = GuiService:GetGuiInset()
        insetY = (top and top.Y or 0) + (bottom and bottom.Y or 0)
    end)
    local available = math.max(1, viewport.Y - insetY - 40)
    local function usedHeight()
        local height = 0
        for _, entry in ipairs(EterniumUI_Notify.Visible) do height = height + entry.height + 8 end
        return height
    end
    while #EterniumUI_Notify.Visible > 1 and usedHeight() - 8 > available do
        local oldest = EterniumUI_Notify.Visible[1]
        if oldest and oldest.destroy then oldest.destroy("Overflow") else break end
        if EterniumUI_Destroyed then break end
    end
    local pos = EterniumUI_Notify.Position
    if pos == "BottomRight" then
        EterniumUI_Notify.Container.AnchorPoint = Vector2.new(1, 1)
        EterniumUI_Notify.Container.Position = UDim2.new(1, -20, 1, -20)
        EterniumUI_Notify.Layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        EterniumUI_Notify.Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    elseif pos == "BottomLeft" then
        EterniumUI_Notify.Container.AnchorPoint = Vector2.new(0, 1)
        EterniumUI_Notify.Container.Position = UDim2.new(0, 20, 1, -20)
        EterniumUI_Notify.Layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        EterniumUI_Notify.Layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    elseif pos == "TopRight" then
        EterniumUI_Notify.Container.AnchorPoint = Vector2.new(1, 0)
        EterniumUI_Notify.Container.Position = UDim2.new(1, -20, 0, 20)
        EterniumUI_Notify.Layout.VerticalAlignment = Enum.VerticalAlignment.Top
        EterniumUI_Notify.Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    elseif pos == "TopLeft" then
        EterniumUI_Notify.Container.AnchorPoint = Vector2.new(0, 0)
        EterniumUI_Notify.Container.Position = UDim2.new(0, 20, 0, 20)
        EterniumUI_Notify.Layout.VerticalAlignment = Enum.VerticalAlignment.Top
        EterniumUI_Notify.Layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    end
end
EterniumUI._Internal.EterniumUI_OnLocaleChange(EterniumUI_Notify.UpdatePosition)
EterniumUI_Notify.UpdatePosition()

EterniumUI._Internal.EterniumUI_AddStroke = function(parent, color, thickness, owner, colorProvider)
    local s = Instance.new("UIStroke")
    s.Color = colorProvider and colorProvider() or color or EterniumUI_Theme.Border
    local fixedColor = color and color ~= EterniumUI_Theme.Border and color or nil
    s.Thickness = thickness or 1
    local isTextObj = parent:IsA("TextBox") or parent:IsA("TextLabel") or parent:IsA("TextButton")
    s.ApplyStrokeMode = isTextObj and Enum.ApplyStrokeMode.Border or Enum.ApplyStrokeMode.Contextual
    s.Parent = parent
    table.insert(EterniumUI_StrokeSurf, s)
    s.Transparency = 0.72
    EterniumUI._Internal.EterniumUI_Paint(function()
        if colorProvider then
            s.Color = colorProvider()
        elseif isTextObj and parent:IsA("TextBox") then
            if UserInputService:GetFocusedTextBox() ~= parent then s.Color = EterniumUI_Theme.Border end
        else
            s.Color = fixedColor or EterniumUI_Theme.Border
        end
    end, owner or parent)
    return s
end

EterniumUI._Internal.EterniumUI_AddRadius = function(parent, radius, owner)
    local c = Instance.new("UICorner")
    local themeField = radius == "Window" and "RadiusWindow" or (radius == "Theme" and "Radius" or nil)
    local value = themeField and EterniumUI_Theme[themeField] or radius or EterniumUI_Theme.Radius
    if themeField and EterniumUI_CornerRadiusOverride ~= nil then value = EterniumUI_CornerRadiusOverride end
    c.CornerRadius = UDim.new(0, value)
    c.Parent = parent
    if themeField then
        EterniumUI_CornerSurfaces[c] = themeField
        EterniumUI._Internal.EterniumUI_Paint(function()
            local current = EterniumUI_CornerRadiusOverride
            if current == nil then current = EterniumUI_Theme[themeField] end
            c.CornerRadius = UDim.new(0, current)
        end, owner or parent)
    end
    return c
end

EterniumUI._Internal.EterniumUI_ApplyTransparency = function(t)
    EterniumUI_GlobalTransparency = EterniumUI._Internal.EterniumUI_Clamp(t, 0, 0.9)
    for _, inst in ipairs(EterniumUI_TransSurf) do
        if inst.Parent then
            inst.BackgroundTransparency = EterniumUI_GlobalTransparency * (EterniumUI_TransFactors[inst] or 0.55)
        end
    end
    for _, s in ipairs(EterniumUI_StrokeSurf) do
        if s.Parent then
            s.Transparency = EterniumUI._Internal.EterniumUI_Clamp(0.72 + EterniumUI_GlobalTransparency * 0.1, 0, 1)
        end
    end
    for _, window in ipairs(EterniumUI_Windows) do
        if window._refreshTabTransparency then window:_refreshTabTransparency() end
    end
end

local EterniumUI_DropdownPopup = Instance.new("Frame")
EterniumUI_DropdownPopup.Name = "EterniumUI_DropdownPopup"
EterniumUI_DropdownPopup.BackgroundColor3 = EterniumUI_Theme.Background
EterniumUI_DropdownPopup.BorderSizePixel = 0
EterniumUI_DropdownPopup.ClipsDescendants = true
EterniumUI_DropdownPopup.Visible = false
EterniumUI_DropdownPopup.ZIndex = 60
EterniumUI_DropdownPopup.Parent = EterniumUI_Gui
EterniumUI._Internal.EterniumUI_AddStroke(EterniumUI_DropdownPopup, EterniumUI_Theme.Border)
EterniumUI._Internal.EterniumUI_AddRadius(EterniumUI_DropdownPopup, "Theme")
EterniumUI._Internal.EterniumUI_RegTrans(EterniumUI_DropdownPopup)
EterniumUI._Internal.EterniumUI_Paint(function()
    EterniumUI_DropdownPopup.BackgroundColor3 = EterniumUI_Theme.Background
end)

local EterniumUI_DropdownList = Instance.new("ScrollingFrame")
EterniumUI_DropdownList.Size = UDim2.new(1, 0, 1, 0)
EterniumUI_DropdownList.BackgroundTransparency = 1
EterniumUI_DropdownList.ClipsDescendants = true
EterniumUI_DropdownList.ZIndex = 61
EterniumUI_DropdownList.ScrollBarThickness = 3
EterniumUI_DropdownList.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover
EterniumUI_DropdownList.AutomaticCanvasSize = Enum.AutomaticSize.Y
EterniumUI_DropdownList.CanvasSize = UDim2.new(0, 0, 0, 0)
EterniumUI_DropdownList.Visible = false
EterniumUI_DropdownList.Parent = EterniumUI_DropdownPopup

local EterniumUI_DropdownLayout = Instance.new("UIListLayout")
EterniumUI_DropdownLayout.Padding = UDim.new(0, 0)
EterniumUI_DropdownLayout.SortOrder = Enum.SortOrder.LayoutOrder
EterniumUI_DropdownLayout.Parent = EterniumUI_DropdownList

local EterniumUI_DropdownPad = Instance.new("UIPadding")
EterniumUI_DropdownPad.PaddingTop = UDim.new(0, 4)
EterniumUI_DropdownPad.PaddingBottom = UDim.new(0, 4)
EterniumUI_DropdownPad.Parent = EterniumUI_DropdownList

local EterniumUI_DropdownCurrent = nil
local EterniumUI_DropdownVirtualRefresh
local EterniumUI_DropdownTransition = { Version = 0, Tween = nil }
EterniumUI_DropdownList:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
    if EterniumUI_DropdownCurrent and EterniumUI_DropdownVirtualRefresh then
        EterniumUI_DropdownVirtualRefresh()
    end
end)
function EterniumUI_DropdownTransition.CancelTween()
    local tween = EterniumUI_DropdownTransition.Tween
    EterniumUI_DropdownTransition.Tween = nil
    if tween then pcall(function() tween:Cancel() end) end
end
function EterniumUI_DropdownTransition.HideBar()
    local state = EterniumUI_DropdownTransition.BarState
    if not state then
        state = { thickness = EterniumUI_DropdownList.ScrollBarThickness, transparency = EterniumUI_DropdownList.ScrollBarImageTransparency }
        EterniumUI_DropdownTransition.BarState = state
    else
        if EterniumUI_DropdownList.ScrollBarThickness ~= 0 then state.thickness = EterniumUI_DropdownList.ScrollBarThickness end
        if EterniumUI_DropdownList.ScrollBarImageTransparency ~= 1 then state.transparency = EterniumUI_DropdownList.ScrollBarImageTransparency end
    end
    EterniumUI_DropdownList.ScrollBarThickness = 0
    EterniumUI_DropdownList.ScrollBarImageTransparency = 1
end
function EterniumUI_DropdownTransition.RestoreBar()
    local state = EterniumUI_DropdownTransition.BarState
    if not state then return end
    EterniumUI_DropdownTransition.BarState = nil
    if EterniumUI_DropdownList.ScrollBarThickness ~= 0 then state.thickness = EterniumUI_DropdownList.ScrollBarThickness end
    if EterniumUI_DropdownList.ScrollBarImageTransparency ~= 1 then state.transparency = EterniumUI_DropdownList.ScrollBarImageTransparency end
    EterniumUI_DropdownList.ScrollBarThickness = state.thickness
    EterniumUI_DropdownList.ScrollBarImageTransparency = state.transparency
end
EterniumUI._Internal.EterniumUI_Paint(function()
    EterniumUI_DropdownList.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover
    if EterniumUI_DropdownCurrent and EterniumUI_DropdownCurrent.refreshTheme then EterniumUI_DropdownCurrent.refreshTheme() end
end, EterniumUI_DropdownPopup)
EterniumUI._Internal.EterniumUI_OnLocaleChange(function()
    local search = EterniumUI_DropdownList:FindFirstChild("EterniumUI_DropdownSearch")
    if search then search.PlaceholderText = EterniumUI_Locale.Search end
    if EterniumUI_DropdownCurrent and EterniumUI_DropdownCurrent.refreshOptions then EterniumUI_DropdownCurrent.refreshOptions() end
end)

EterniumUI._Internal.EterniumUI_CloseDropdown = function(immediate)
    local prev = EterniumUI_DropdownCurrent
    if not prev and not immediate then return end
    EterniumUI_DropdownCurrent = nil
    EterniumUI_DropdownVirtualRefresh = nil
    EterniumUI_DropdownTransition.Version = EterniumUI_DropdownTransition.Version + 1
    local version = EterniumUI_DropdownTransition.Version
    EterniumUI_DropdownTransition.CancelTween()
    EterniumUI_DropdownTransition.HideBar()
    if prev then
        prev.refreshOptions, prev.refreshTheme = nil, nil
        local focused = UserInputService:GetFocusedTextBox()
        if focused and focused:IsDescendantOf(EterniumUI_DropdownPopup) then focused:ReleaseFocus() end
        if prev.sign and prev.sign.Parent then
            EterniumUI._Internal.EterniumUI_Animate(prev.sign, EterniumUI_Ease.Med, { Rotation = 0 }):Play()
        end
    end
    if immediate then
        EterniumUI_DropdownList.Visible = false
        EterniumUI_DropdownPopup.Visible = false
        return
    end
    local w = EterniumUI_DropdownPopup.Size.X.Offset
    local tween = EterniumUI._Internal.EterniumUI_Animate(EterniumUI_DropdownPopup, TweenInfo.new(0.15, Enum.EasingStyle.Quint), { Size = UDim2.fromOffset(w, 0) })
    EterniumUI_DropdownTransition.Tween = tween
    tween.Completed:Connect(function(state)
        if state == Enum.PlaybackState.Completed and not EterniumUI_Destroyed and version == EterniumUI_DropdownTransition.Version and not EterniumUI_DropdownCurrent then
            EterniumUI_DropdownList.Visible = false
            EterniumUI_DropdownPopup.Visible = false
            if EterniumUI_DropdownTransition.Tween == tween then EterniumUI_DropdownTransition.Tween = nil end
        end
    end)
    tween:Play()
end

EterniumUI._Internal.EterniumUI_OpenDropdown = function(entry)
    if not entry or not entry.trigger or not entry.trigger.Parent then return end
    if EterniumUI_DropdownCurrent == entry then
        EterniumUI._Internal.EterniumUI_CloseDropdown()
        return
    end
    if EterniumUI_DropdownCurrent then
        if EterniumUI_DropdownCurrent.sign and EterniumUI_DropdownCurrent.sign.Parent then
            EterniumUI._Internal.EterniumUI_Animate(EterniumUI_DropdownCurrent.sign, EterniumUI_Ease.Med, { Rotation = 0 }):Play()
        end
        EterniumUI_DropdownCurrent.refreshOptions, EterniumUI_DropdownCurrent.refreshTheme = nil, nil
    end
    EterniumUI_DropdownCurrent = entry
    EterniumUI_DropdownTransition.Version = EterniumUI_DropdownTransition.Version + 1
    local version = EterniumUI_DropdownTransition.Version
    EterniumUI_DropdownTransition.CancelTween()
    EterniumUI_DropdownTransition.HideBar()
    for _, child in ipairs(EterniumUI_DropdownList:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextBox") or child.Name == "EterniumUI_VirtualOptions" then child:Destroy() end
    end
    local optionButtons = {}
    local searchBox
    local values = entry.getValues()
    local optionHeight
    local virtualHolder
    local virtualFilteredValues = {}
    local virtualRefreshRows
    local isSelected
    local function isDisabledValue(value)
        return type(entry.isDisabled) == "function" and entry.isDisabled(value) == true
    end
    local function filterOptions()
        local q = searchBox and EterniumUI._Internal.EterniumUI_SearchText(searchBox.Text) or ""
        if entry.virtualized then
            table.clear(virtualFilteredValues)
            for _, value in ipairs(values) do
                local display = entry.getDisplay(value)
                local folded = EterniumUI._Internal.EterniumUI_SearchText(EterniumUI._Internal.EterniumUI_SearchOriginal(value) .. " " .. display)
                if q == "" or folded:find(q, 1, true) then
                    table.insert(virtualFilteredValues, value)
                end
            end
            if virtualHolder then virtualHolder.Size = UDim2.new(1, 0, 0, #virtualFilteredValues * optionHeight) end
            EterniumUI_DropdownList.CanvasPosition = Vector2.new(0, 0)
            if virtualRefreshRows then virtualRefreshRows() end
            return
        end
        for _, data in ipairs(optionButtons) do
            local visible = true
            if q ~= "" then
                local display = data.btn.Text
                if not data.folded or data.foldedDisplay ~= display then
                    data.foldedDisplay = display
                    data.folded = EterniumUI._Internal.EterniumUI_SearchText(EterniumUI._Internal.EterniumUI_SearchOriginal(data.name) .. " " .. display)
                end
                visible = data.folded:find(q, 1, true) ~= nil
            end
            if data.btn.Visible ~= visible then data.btn.Visible = visible end
            local disabled = entry.isDisabled and entry.isDisabled(data.value) or false
            data.btn.Active = not disabled
            local color = disabled and EterniumUI_Theme.TextDim or data.btn.TextColor3
            data.btn.TextColor3 = color
            data.label.TextColor3 = color
        end
        EterniumUI_DropdownList.CanvasPosition = Vector2.new(0, 0)
    end
    entry.refreshOptions = function()
        if entry.virtualized then
            filterOptions()
            return
        end
        for _, data in ipairs(optionButtons) do
            local display = entry.getDisplay(data.value)
            data.btn.Text = display
            data.label.Text = display
            local disabled = entry.isDisabled and entry.isDisabled(data.value) or false
            data.btn.Active = not disabled
            local selected = isSelected(data.value)
            local color = disabled and EterniumUI_Theme.TextDim or (selected and EterniumUI_Theme.Accent or EterniumUI_Theme.Text)
            data.btn.TextColor3 = color
            data.label.TextColor3 = color
            if data.image and entry.getImage then
                local ok, image = pcall(entry.getImage, data.value)
                if ok and type(image) == "string" and image ~= "" then data.image.Image = image end
            end
            data.folded, data.foldedDisplay = nil, nil
        end
        filterOptions()
    end
    local popupScale = math.clamp(tonumber(entry.windowFrame:GetAttribute("EterniumUI_Scale")) or 1, 0.1, 1.2)
    local function px(value) return math.max(1, math.floor(value * popupScale + 0.5)) end
    EterniumUI_DropdownPad.PaddingTop = UDim.new(0, px(4))
    EterniumUI_DropdownPad.PaddingBottom = UDim.new(0, px(4))
    optionHeight = px(entry.optionHeight or (UserInputService.TouchEnabled and 40 or 30))
    if entry.searchable then
        local search = Instance.new("TextBox")
        search.Name = "EterniumUI_DropdownSearch"
        search.Size = UDim2.new(1, 0, 0, optionHeight)
        search.LayoutOrder = 0
        search.BackgroundColor3 = EterniumUI_Theme.Card
        search.BorderSizePixel = 0
        search.Text = ""
        search.PlaceholderText = EterniumUI_Locale.Search
        search.Font = EterniumUI_Brand.FontBody
        search.TextSize = px(13)
        search.TextColor3 = EterniumUI_Theme.Text
        search.PlaceholderColor3 = EterniumUI_Theme.TextDim
        search.TextXAlignment = Enum.TextXAlignment.Left
        search.ClearTextOnFocus = false
        search.ZIndex = 61
        search.Parent = EterniumUI_DropdownList
        searchBox = search
        local sp = Instance.new("UIPadding")
        sp.PaddingLeft = UDim.new(0, px(10))
        sp.Parent = search
        search:GetPropertyChangedSignal("Text"):Connect(filterOptions)
    end
    isSelected = function(v)
        local selected = entry.getValue()
        if type(selected) == "table" then
            for _, sv in ipairs(selected) do if sv == v then return true end end
            return false
        end
        return v == selected
    end
    entry.refreshTheme = function()
        if searchBox then
            searchBox.BackgroundColor3 = EterniumUI_Theme.Card
            searchBox.TextColor3 = EterniumUI_Theme.Text
            searchBox.PlaceholderColor3 = EterniumUI_Theme.TextDim
        end
        for _, data in ipairs(optionButtons) do
            local selected = data.value ~= nil and isSelected(data.value)
            local disabled = data.value ~= nil and entry.isDisabled and entry.isDisabled(data.value)
            data.btn.Active = not disabled
            data.btn.TextColor3 = disabled and EterniumUI_Theme.TextDim or (selected and EterniumUI_Theme.Accent or EterniumUI_Theme.Text)
            data.label.TextColor3 = data.btn.TextColor3
            data.btn.BackgroundColor3 = EterniumUI_Theme.CardHover
            data.indicator.BackgroundColor3 = EterniumUI_Theme.Accent
            data.indicator.Visible = selected
        end
    end
    if entry.virtualized then
        virtualHolder = Instance.new("Frame")
        virtualHolder.Name = "EterniumUI_VirtualOptions"
        virtualHolder.Size = UDim2.new(1, 0, 0, #values * optionHeight)
        virtualHolder.BackgroundTransparency = 1
        virtualHolder.BorderSizePixel = 0
        virtualHolder.LayoutOrder = 1
        virtualHolder.Parent = EterniumUI_DropdownList
        local function createVirtualRow()
            local op = Instance.new("TextButton")
            op.Size = UDim2.new(1, 0, 0, optionHeight)
            op.BackgroundTransparency = 1
            op.Text = ""
            op.TextTransparency = 1
            op.Font = EterniumUI_Brand.FontBody
            op.TextSize = px(13)
            op.TextColor3 = EterniumUI_Theme.Text
            op.TextXAlignment = Enum.TextXAlignment.Left
            op.TextTruncate = Enum.TextTruncate.AtEnd
            op.AutoButtonColor = false
            op.ZIndex = 61
            op.Parent = virtualHolder
            local optionLabel = Instance.new("TextLabel")
            optionLabel.Name = "EterniumUI_OptionLabel"
            optionLabel.Position = UDim2.fromOffset(px(12), 0)
            optionLabel.Size = UDim2.new(1, -px(38), 1, 0)
            optionLabel.BackgroundTransparency = 1
            optionLabel.Text = ""
            optionLabel.Font = op.Font
            optionLabel.TextSize = op.TextSize
            optionLabel.TextColor3 = op.TextColor3
            optionLabel.TextXAlignment = Enum.TextXAlignment.Left
            optionLabel.TextTruncate = Enum.TextTruncate.AtEnd
            optionLabel.ZIndex = 62
            optionLabel.Parent = op
            local selectedDot = Instance.new("Frame")
            selectedDot.Name = "EterniumUI_SelectedDot"
            selectedDot.AnchorPoint = Vector2.new(0.5, 0.5)
            selectedDot.Position = UDim2.new(1, -px(14), 0.5, 0)
            selectedDot.Size = UDim2.fromOffset(px(6), px(6))
            selectedDot.BackgroundColor3 = EterniumUI_Theme.Accent
            selectedDot.BorderSizePixel = 0
            selectedDot.Visible = false
            selectedDot.ZIndex = 62
            selectedDot.Parent = op
            EterniumUI._Internal.EterniumUI_AddRadius(selectedDot, px(3))
            local data = { btn = op, label = optionLabel, value = nil, name = "", indicator = selectedDot }
            table.insert(optionButtons, data)
            op.MouseEnter:Connect(function()
                if data.value == nil or (entry.isDisabled and entry.isDisabled(data.value)) then return end
                EterniumUI._Internal.EterniumUI_Animate(op, TweenInfo.new(0.1), { BackgroundTransparency = 0, BackgroundColor3 = EterniumUI_Theme.CardHover }):Play()
                if not isSelected(data.value) then
                    EterniumUI._Internal.EterniumUI_Animate(op, TweenInfo.new(0.1), { TextColor3 = EterniumUI_Theme.Text }):Play()
                    EterniumUI._Internal.EterniumUI_Animate(optionLabel, TweenInfo.new(0.1), { TextColor3 = EterniumUI_Theme.Text }):Play()
                end
            end)
            op.MouseLeave:Connect(function()
                local disabled = data.value ~= nil and entry.isDisabled and entry.isDisabled(data.value)
                local color = disabled and EterniumUI_Theme.TextDim or (data.value ~= nil and isSelected(data.value) and EterniumUI_Theme.Accent or EterniumUI_Theme.Text)
                EterniumUI._Internal.EterniumUI_Animate(op, TweenInfo.new(0.1), { TextColor3 = color, BackgroundTransparency = 1 }):Play()
                EterniumUI._Internal.EterniumUI_Animate(optionLabel, TweenInfo.new(0.1), { TextColor3 = color }):Play()
            end)
            op.Activated:Connect(function()
                local value = data.value
                if value == nil or (entry.isDisabled and entry.isDisabled(value)) then return end
                entry.pick(value)
                if not entry.multi then
                    EterniumUI._Internal.EterniumUI_CloseDropdown()
                elseif entry.refreshTheme then
                    entry.refreshTheme()
                end
            end)
        end
        for _ = 1, 20 do createVirtualRow() end
        virtualRefreshRows = function()
            if not virtualHolder or not virtualHolder.Parent or EterniumUI_DropdownCurrent ~= entry then return end
            local searchOffset = searchBox and optionHeight or 0
            local contentOffset = math.max(0, EterniumUI_DropdownList.CanvasPosition.Y - searchOffset - px(4))
            local firstIndex = math.floor(contentOffset / optionHeight) + 1
            for slot, data in ipairs(optionButtons) do
                local index = firstIndex + slot - 1
                local value = virtualFilteredValues[index]
                data.value = value
                if value ~= nil then
                    local display = entry.getDisplay(value)
                    local selected = isSelected(value)
                    data.name = tostring(value)
                    data.btn.Position = UDim2.fromOffset(0, (index - 1) * optionHeight)
                    data.btn.Visible = true
                    data.btn.Text = display
                    local disabled = entry.isDisabled and entry.isDisabled(value) or false
                    data.btn.Active = not disabled
                    data.btn.TextColor3 = disabled and EterniumUI_Theme.TextDim or (selected and EterniumUI_Theme.Accent or EterniumUI_Theme.Text)
                    data.btn.BackgroundColor3 = EterniumUI_Theme.CardHover
                    data.btn.BackgroundTransparency = 1
                    data.label.Text = display
                    data.label.TextColor3 = data.btn.TextColor3
                    data.indicator.Visible = selected
                    data.indicator.BackgroundColor3 = EterniumUI_Theme.Accent
                else
                    data.name = ""
                    data.btn.Visible = false
                    data.indicator.Visible = false
                end
            end
        end
        EterniumUI_DropdownVirtualRefresh = virtualRefreshRows
        filterOptions()
    else
    for index, v in ipairs(values) do
        local op = Instance.new("TextButton")
        op.LayoutOrder = index
        op.Size = UDim2.new(1, 0, 0, optionHeight)
        op.BackgroundTransparency = 1
        op.Text = entry.getDisplay(v)
        op.TextTransparency = 1
        op.Font = EterniumUI_Brand.FontBody
        op.TextSize = px(13)
        local disabled = isDisabledValue(v)
        op.Active = not disabled
        op.TextColor3 = disabled and EterniumUI_Theme.TextDim or (isSelected(v) and EterniumUI_Theme.Accent or EterniumUI_Theme.Text)
        op.TextXAlignment = Enum.TextXAlignment.Left
        op.TextTruncate = Enum.TextTruncate.AtEnd
        op.AutoButtonColor = false
        op.ZIndex = 61
        op.Parent = EterniumUI_DropdownList
        local optionImage
        local labelLeft = px(12)
        local labelRight = px(38)
        if entry.getImage or entry.loadImage then
            local imageSize = px(entry.optionImageSize or 32)
            optionImage = Instance.new("ImageLabel")
            optionImage.Name = "EterniumUI_OptionImage"
            optionImage.AnchorPoint = Vector2.new(0, 0.5)
            optionImage.Position = UDim2.new(0, px(8), 0.5, 0)
            optionImage.Size = UDim2.fromOffset(imageSize, imageSize)
            optionImage.BackgroundColor3 = EterniumUI_Theme.Background
            optionImage.BackgroundTransparency = 0
            optionImage.BorderSizePixel = 0
            optionImage.Image = ""
            optionImage.ScaleType = Enum.ScaleType.Crop
            optionImage.ZIndex = 62
            optionImage.Parent = op
            local imageCorner = Instance.new("UICorner")
            imageCorner.CornerRadius = UDim.new(1, 0)
            imageCorner.Parent = optionImage
            labelLeft = px(48)
            labelRight = px(74)
            if entry.getImage then
                local ok, image = pcall(entry.getImage, v)
                if ok and type(image) == "string" and image ~= "" then optionImage.Image = image end
            end
            if optionImage.Image == "" and entry.loadImage then
                task.spawn(function()
                    local ok, image = pcall(entry.loadImage, v)
                    if ok and type(image) == "string" and image ~= "" and optionImage.Parent and EterniumUI_DropdownCurrent == entry then
                        optionImage.Image = image
                    end
                end)
            end
        end
        local optionLabel = Instance.new("TextLabel")
        optionLabel.Name = "EterniumUI_OptionLabel"
        optionLabel.Position = UDim2.fromOffset(labelLeft, 0)
        optionLabel.Size = UDim2.new(1, -labelRight, 1, 0)
        optionLabel.BackgroundTransparency = 1
        optionLabel.Text = op.Text
        optionLabel.Font = op.Font
        optionLabel.TextSize = op.TextSize
        optionLabel.TextColor3 = op.TextColor3
        optionLabel.TextXAlignment = Enum.TextXAlignment.Left
        optionLabel.TextTruncate = Enum.TextTruncate.AtEnd
        optionLabel.ZIndex = 62
        optionLabel.Parent = op
        local selectedDot = Instance.new("Frame")
        selectedDot.Name = "EterniumUI_SelectedDot"
        selectedDot.AnchorPoint = Vector2.new(0.5, 0.5)
        selectedDot.Position = UDim2.new(1, -px(14), 0.5, 0)
        selectedDot.Size = UDim2.fromOffset(px(6), px(6))
        selectedDot.BackgroundColor3 = EterniumUI_Theme.Accent
        selectedDot.BorderSizePixel = 0
        selectedDot.Visible = isSelected(v)
        selectedDot.ZIndex = 62
        selectedDot.Parent = op
        EterniumUI._Internal.EterniumUI_AddRadius(selectedDot, px(3))
        table.insert(optionButtons, { btn = op, label = optionLabel, image = optionImage, name = tostring(v), value = v, indicator = selectedDot })
        op.MouseEnter:Connect(function()
            if isDisabledValue(v) then return end
            EterniumUI._Internal.EterniumUI_Animate(op, TweenInfo.new(0.1), { BackgroundTransparency = 0, BackgroundColor3 = EterniumUI_Theme.CardHover }):Play()
            if not isSelected(v) then
                EterniumUI._Internal.EterniumUI_Animate(op, TweenInfo.new(0.1), { TextColor3 = EterniumUI_Theme.Text }):Play()
                EterniumUI._Internal.EterniumUI_Animate(optionLabel, TweenInfo.new(0.1), { TextColor3 = EterniumUI_Theme.Text }):Play()
            end
        end)
        op.MouseLeave:Connect(function()
            local color = isDisabledValue(v) and EterniumUI_Theme.TextDim or (isSelected(v) and EterniumUI_Theme.Accent or EterniumUI_Theme.Text)
            EterniumUI._Internal.EterniumUI_Animate(op, TweenInfo.new(0.1), { TextColor3 = color, BackgroundTransparency = 1 }):Play()
            EterniumUI._Internal.EterniumUI_Animate(optionLabel, TweenInfo.new(0.1), { TextColor3 = color }):Play()
        end)
        op.Activated:Connect(function()
            if isDisabledValue(v) then return end
            entry.pick(v)
            if not entry.multi then
                EterniumUI._Internal.EterniumUI_CloseDropdown()
            else
                if entry.refreshTheme then entry.refreshTheme() end
            end
        end)
    end
    end
    local trigPos = entry.trigger.AbsolutePosition
    local trigSize = entry.trigger.AbsoluteSize
    local guiPos = EterniumUI_Gui.AbsolutePosition
    local winPos = entry.windowFrame.AbsolutePosition
    local winSize = entry.windowFrame.AbsoluteSize
    local popH = math.min(#values * optionHeight + px(entry.searchable and (UserInputService.TouchEnabled and 48 or 38) or 8), px(240), math.max(8, winSize.Y - px(12)))
    local popW = math.min(math.max(px(entry.width or 160), trigSize.X), math.max(1, winSize.X - px(12)))
    local winX = winPos.X - guiPos.X
    local winY = winPos.Y - guiPos.Y
    local x = trigPos.X - guiPos.X + trigSize.X - popW
    local y = trigPos.Y - guiPos.Y + trigSize.Y + px(4)
    if y + popH > winY + winSize.Y - px(6) then
        y = trigPos.Y - guiPos.Y - popH - px(4)
    end
    x = EterniumUI._Internal.EterniumUI_Clamp(x, winX + px(6), winX + winSize.X - popW - px(6))
    y = EterniumUI._Internal.EterniumUI_Clamp(y, winY + px(6), winY + winSize.Y - popH - px(6))
    EterniumUI_DropdownList.CanvasPosition = Vector2.new(0, 0)
    EterniumUI_DropdownPopup.Position = UDim2.fromOffset(x, y)
    EterniumUI_DropdownList.Visible = true
    EterniumUI_DropdownPopup.Visible = true
    EterniumUI_DropdownPopup.Size = UDim2.fromOffset(popW, 0)
    if entry.sign then
        EterniumUI._Internal.EterniumUI_Animate(entry.sign, EterniumUI_Ease.Med, { Rotation = 180 }):Play()
    end
    local tween = EterniumUI._Internal.EterniumUI_Animate(EterniumUI_DropdownPopup, EterniumUI_Ease.Med, { Size = UDim2.fromOffset(popW, popH) })
    EterniumUI_DropdownTransition.Tween = tween
    tween.Completed:Connect(function(state)
        if EterniumUI_DropdownTransition.Tween == tween then
            EterniumUI_DropdownTransition.Tween = nil
            if state == Enum.PlaybackState.Completed and version == EterniumUI_DropdownTransition.Version and EterniumUI_DropdownCurrent == entry and EterniumUI_DropdownPopup.Visible then
                EterniumUI_DropdownTransition.RestoreBar()
            end
        end
    end)
    tween:Play()
end

EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputBegan, function(input, processed)
    if not EterniumUI_DropdownCurrent then return end
    if input.KeyCode == Enum.KeyCode.Escape then
        EterniumUI._Internal.EterniumUI_CloseDropdown()
        return
    end
    if EterniumUI_DropdownCurrent and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        local current = EterniumUI_DropdownCurrent
        if not current.trigger or not current.trigger.Parent then
            EterniumUI._Internal.EterniumUI_CloseDropdown(true)
            return
        end
        local pos = input.Position
        local popPos = EterniumUI_DropdownPopup.AbsolutePosition
        local popSize = EterniumUI_DropdownPopup.AbsoluteSize
        local inPopup = pos.X >= popPos.X and pos.X <= popPos.X + popSize.X and pos.Y >= popPos.Y and pos.Y <= popPos.Y + popSize.Y
        local trigPos = current.trigger.AbsolutePosition
        local trigSize = current.trigger.AbsoluteSize
        local inTrig = pos.X >= trigPos.X and pos.X <= trigPos.X + trigSize.X and pos.Y >= trigPos.Y and pos.Y <= trigPos.Y + trigSize.Y
        if not inPopup and not inTrig then
            EterniumUI._Internal.EterniumUI_CloseDropdown()
        end
    end
end)

EterniumUI._Internal.EterniumUI_ViewportUsable = function()
    local vp = Vector2.new(1280, 720)
    pcall(function() vp = workspace.CurrentCamera.ViewportSize end)
    local inset, bottom = Vector2.new(0, 0), Vector2.new(0, 0)
    pcall(function()
        local a, b = GuiService:GetGuiInset()
        inset, bottom = a or inset, b or bottom
    end)
    return Vector2.new(math.max(1, vp.X - inset.X - bottom.X), math.max(1, vp.Y - inset.Y - bottom.Y)), inset, bottom
end

EterniumUI._Internal.EterniumUI_MobileViewport = function(usable)
    return UserInputService.TouchEnabled and (not UserInputService.MouseEnabled or math.min(usable.X, usable.Y) <= 600)
end

EterniumUI._Internal.EterniumUI_AutoViewportScale = function(usable)
    if EterniumUI._Internal.EterniumUI_MobileViewport(usable) or (math.min(usable.X, usable.Y) <= 420 and math.max(usable.X, usable.Y) <= 900) then return 0.85 end
    return 1
end

EterniumUI._Internal.EterniumUI_ViewportMargin = function(usable, frame)
    if EterniumUI._Internal.EterniumUI_AutoViewportScale(usable) >= 1 then return 24 end
    local padding = frame and math.max(0, tonumber(frame:GetAttribute("EterniumUI_ViewportPadding")) or 0) or 0
    local limit = math.max(8, math.min(usable.X, usable.Y) - 1)
    return math.min(math.max(24, padding * 2), limit)
end

EterniumUI._Internal.EterniumUI_BaseLogicalSize = function(baseSize, autoScale)
    local widthFactor = autoScale < 1 and 0.95 or 1
    return Vector2.new(baseSize.X * widthFactor / autoScale, baseSize.Y / autoScale)
end

EterniumUI._Internal.EterniumUI_RebaseDesiredSize = function(frame, autoScale, fallbackSize)
    local previous = tonumber(frame:GetAttribute("EterniumUI_AutoScaleFactor"))
    if previous and previous > 0 and previous ~= autoScale and frame:GetAttribute("EterniumUI_UserResized") then
        local ratio = previous / autoScale
        local width = tonumber(frame:GetAttribute("EterniumUI_DesiredWidth")) or (fallbackSize and fallbackSize.X.Offset)
        local height = tonumber(frame:GetAttribute("EterniumUI_DesiredHeight")) or (fallbackSize and fallbackSize.Y.Offset)
        if width then frame:SetAttribute("EterniumUI_DesiredWidth", width * ratio) end
        if height then frame:SetAttribute("EterniumUI_DesiredHeight", height * ratio) end
    end
    frame:SetAttribute("EterniumUI_AutoScaleFactor", autoScale)
end

EterniumUI._Internal.EterniumUI_ApplyResponsiveScale = function(frame, baseSize)
    local usable, inset, bottom = EterniumUI._Internal.EterniumUI_ViewportUsable()
    local margin = EterniumUI._Internal.EterniumUI_ViewportMargin(usable, frame)
    local autoScale = EterniumUI._Internal.EterniumUI_AutoViewportScale(usable)
    EterniumUI._Internal.EterniumUI_RebaseDesiredSize(frame, autoScale, frame.Size)
    local scale = math.clamp(tonumber(frame:GetAttribute("EterniumUI_UserScale")) or 1, 0.8, 1.2) * autoScale
    local maxW, maxH = math.max(1, (usable.X - margin) / scale), math.max(1, (usable.Y - margin) / scale)
    local base = EterniumUI._Internal.EterniumUI_BaseLogicalSize(baseSize, autoScale)
    local desiredW = frame:GetAttribute("EterniumUI_UserResized") and (frame:GetAttribute("EterniumUI_DesiredWidth") or frame.Size.X.Offset) or base.X
    local desiredH = frame:GetAttribute("EterniumUI_UserResized") and (frame:GetAttribute("EterniumUI_DesiredHeight") or frame.Size.Y.Offset) or base.Y
    frame.Size = UDim2.fromOffset(math.min(math.max(1, desiredW), maxW), math.min(math.max(1, desiredH), maxH))
    local scaler = frame:FindFirstChild("EterniumUI_WindowScale")
    if not scaler then
        scaler = Instance.new("UIScale")
        scaler.Name = "EterniumUI_WindowScale"
        scaler.Parent = frame
    end
    frame:SetAttribute("EterniumUI_Scale", scale)
    if not frame:GetAttribute("EterniumUI_ScaleTweening") then
        scaler.Scale = scale * (tonumber(frame:GetAttribute("EterniumUI_FadeFactor")) or 1)
    end
    if not frame:GetAttribute("EterniumUI_Moved") then
        frame.Position = UDim2.new(0.5, (inset.X - bottom.X) / 2, 0.5, (inset.Y - bottom.Y) / 2)
    end
    return scale
end

local EterniumUI_Canvas = {}
function EterniumUI_Canvas.FrameVisualScale(frame)
    local scaler = frame:FindFirstChild("EterniumUI_WindowScale")
    return math.max(0.01, tonumber(scaler and scaler.Scale) or tonumber(frame:GetAttribute("EterniumUI_Scale")) or 1)
end

function EterniumUI_Canvas.CreateManager(frame, window)
    local manager = { suspended = false }
    local entries, byScroll, snapshots = {}, {}, {}
    local pending, flushQueued, generation, visibilityRefreshQueued = {}, false, 0, false
    local observed = {}
    local beganConnection, changedConnection
    local queuePendingRestore
    local heldBars = {}
    local barAddedConnection, barRemovingConnection
    local function releaseBar(scroll)
        local state = heldBars[scroll]
        if not state then return end
        heldBars[scroll] = nil
        state.thicknessConnection:Disconnect()
        state.transparencyConnection:Disconnect()
        pcall(function()
            if scroll.ScrollBarThickness ~= 0 then state.thickness = scroll.ScrollBarThickness end
            if scroll.ScrollBarImageTransparency ~= 1 then state.transparency = scroll.ScrollBarImageTransparency end
            scroll.ScrollBarThickness = state.thickness
            scroll.ScrollBarImageTransparency = state.transparency
            if not byScroll[scroll] and state.position then scroll.CanvasPosition = state.position end
        end)
    end
    local function holdBar(scroll)
        if heldBars[scroll] or not scroll:IsA("ScrollingFrame") then return end
        local state = {
            thickness = scroll.ScrollBarThickness,
            transparency = scroll.ScrollBarImageTransparency,
            position = scroll.CanvasPosition,
        }
        heldBars[scroll] = state
        state.thicknessConnection = scroll:GetPropertyChangedSignal("ScrollBarThickness"):Connect(function()
            if heldBars[scroll] ~= state then return end
            local value = scroll.ScrollBarThickness
            if value ~= 0 then state.thickness = value; scroll.ScrollBarThickness = 0 end
        end)
        state.transparencyConnection = scroll:GetPropertyChangedSignal("ScrollBarImageTransparency"):Connect(function()
            if heldBars[scroll] ~= state then return end
            local value = scroll.ScrollBarImageTransparency
            if value ~= 1 then state.transparency = value; scroll.ScrollBarImageTransparency = 1 end
        end)
        scroll.ScrollBarThickness = 0
        scroll.ScrollBarImageTransparency = 1
    end
    local function holdBars()
        if not barAddedConnection then
            barAddedConnection = frame.DescendantAdded:Connect(function(node)
                if manager.suspended and node:IsA("ScrollingFrame") and node:IsDescendantOf(frame) then holdBar(node) end
            end)
            barRemovingConnection = frame.DescendantRemoving:Connect(function(node)
                if not heldBars[node] then return end
                task.defer(function()
                    if heldBars[node] and not node:IsDescendantOf(frame) then releaseBar(node) end
                end)
            end)
        end
        for _, node in ipairs(frame:GetDescendants()) do
            if node:IsA("ScrollingFrame") then holdBar(node) end
        end
    end
    local function releaseBars()
        if barAddedConnection then barAddedConnection:Disconnect(); barAddedConnection = nil end
        if barRemovingConnection then barRemovingConnection:Disconnect(); barRemovingConnection = nil end
        for scroll in pairs(heldBars) do releaseBar(scroll) end
    end
    local function actuallyVisible(scroll)
        local current = scroll
        while current and current ~= frame do
            if current:IsA("GuiObject") and not current.Visible then return false end
            current = current.Parent
        end
        return current == frame and frame.Visible
    end

    local function canMeasure(entry)
        return not EterniumUI_Destroyed and frame.Parent and frame.Visible and not manager.suspended and
            not window.Minimized and entry.scroll.Parent and entry.scroll.Visible
    end
    local function updateNow(entry)
        if not canMeasure(entry) then entry.dirty = true; return false end
        local size = entry.layout.AbsoluteContentSize
        if not size or size.Y ~= size.Y then entry.dirty = true; return false end
        local scale = EterniumUI_Canvas.FrameVisualScale(frame)
        local top = entry.padding.PaddingTop.Offset
        local bottom = entry.padding.PaddingBottom.Offset
        local height = math.max(0, math.ceil(size.Y / scale)) + top + bottom
        local canvas = entry.scroll.CanvasSize
        if canvas.X.Scale ~= 0 or canvas.X.Offset ~= 0 or canvas.Y.Scale ~= 0 or canvas.Y.Offset ~= height then
            entry.scroll.CanvasSize = UDim2.fromOffset(0, height)
        end
        entry.dirty = false
        return true
    end
    local function flush()
        flushQueued = false
        local batch = pending
        pending = {}
        for entry in pairs(batch) do updateNow(entry) end
    end
    local function requestCanvas(entry)
        entry.dirty = true
        if not canMeasure(entry) then return end
        pending[entry] = true
        if flushQueued then return end
        flushQueued = true
        task.defer(flush)
    end

    local function disconnectObservers()
        if beganConnection then
            beganConnection:Disconnect()
            EterniumUI_ServiceConnections[beganConnection] = nil
            beganConnection = nil
        end
        if changedConnection then
            changedConnection:Disconnect()
            EterniumUI_ServiceConnections[changedConnection] = nil
            changedConnection = nil
        end
    end
    local function unobserve(snapshot)
        if snapshot then observed[snapshot] = nil end
        if not next(observed) then disconnectObservers() end
    end
    local function stopObserving()
        table.clear(observed)
        disconnectObservers()
    end
    local function cancelFromInput(input, keyboard)
        if not frame.Parent or not frame.Visible or window.Minimized then return end
        local point = input.Position
        for snapshot, entry in pairs(observed) do
            local scroll = entry.scroll
            if actuallyVisible(scroll) then
                local hit = keyboard
                if not hit and point then
                    local pos, size = scroll.AbsolutePosition, scroll.AbsoluteSize
                    hit = point.X >= pos.X and point.X <= pos.X + size.X and
                        point.Y >= pos.Y and point.Y <= pos.Y + size.Y
                end
                if hit then snapshot.cancelled = true end
            end
        end
    end
    local function observe(entry, snapshot)
        if not snapshot or snapshot.cancelled then return end
        observed[snapshot] = entry
        if beganConnection then return end
        beganConnection = EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputBegan, function(input)
            local kind, key = input.UserInputType, input.KeyCode
            if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
                cancelFromInput(input, false)
            elseif key == Enum.KeyCode.Up or key == Enum.KeyCode.Down or key == Enum.KeyCode.PageUp or
                   key == Enum.KeyCode.PageDown or key == Enum.KeyCode.Home or key == Enum.KeyCode.End or
                   key == Enum.KeyCode.DPadUp or key == Enum.KeyCode.DPadDown then
                cancelFromInput(input, true)
            end
        end)
        changedConnection = EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseWheel or input.UserInputType == Enum.UserInputType.Touch then
                cancelFromInput(input, false)
            end
        end)
    end
    local function capture(entry)
        local scroll = entry.scroll
        local position = scroll.CanvasPosition
        local atBottom = false
        if position.Y > 0 and scroll.Visible and frame.Visible and scroll.AbsoluteWindowSize.Y > 0 then
            local lastBottom
            for _, child in ipairs(scroll:GetChildren()) do
                if child:IsA("GuiObject") and child.Visible then
                    local y = child.AbsolutePosition.Y + child.AbsoluteSize.Y
                    lastBottom = lastBottom and math.max(lastBottom, y) or y
                end
            end
            if lastBottom then
                local scale = EterniumUI_Canvas.FrameVisualScale(frame)
                local visibleBottom = scroll.AbsolutePosition.Y + scroll.AbsoluteWindowSize.Y
                local paddedBottom = lastBottom + entry.padding.PaddingBottom.Offset * scale
                atBottom = math.abs(visibleBottom - paddedBottom) <= math.max(4, scale * 3)
            end
        end
        return { position = position, atBottom = atBottom }
    end
    local function applySnapshot(entry)
        local snapshot = snapshots[entry]
        if not snapshot then return end
        if snapshot.cancelled then
            snapshots[entry] = nil
            unobserve(snapshot)
            return
        end
        if not canMeasure(entry) then return end
        local scroll = entry.scroll
        local target = snapshot.position
        if snapshot.atBottom then
            local endPosition = math.max(scroll.CanvasSize.Y.Offset, scroll.AbsoluteCanvasSize.Y) + 4
            target = Vector2.new(target.X, endPosition)
        end
        scroll.CanvasPosition = target
        snapshots[entry] = nil
        unobserve(snapshot)
    end
    queuePendingRestore = function(entry)
        local snapshot = snapshots[entry]
        if not snapshot or entry.restoreQueued or not canMeasure(entry) then return end
        if snapshot.cancelled then applySnapshot(entry); return end
        entry.restoreQueued = true
        local serial = generation
        observe(entry, snapshot)
        task.spawn(function()
            task.wait(); task.wait()
            if serial == generation and snapshots[entry] == snapshot and canMeasure(entry) then
                updateNow(entry)
                task.wait()
                if serial == generation and snapshots[entry] == snapshot and canMeasure(entry) then
                    applySnapshot(entry)
                end
            end
            entry.restoreQueued = false
            unobserve(snapshot)
            if snapshots[entry] and snapshots[entry] ~= snapshot then queuePendingRestore(entry) end
        end)
    end

    function manager:Register(scroll, layout, padding)
        local entry = { scroll = scroll, layout = layout, padding = padding, dirty = true }
        table.insert(entries, entry)
        byScroll[scroll] = entry
        if self.suspended then holdBar(scroll) end
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() requestCanvas(entry) end)
        scroll:GetPropertyChangedSignal("Visible"):Connect(function()
            entry.visibilityVersion = (entry.visibilityVersion or 0) + 1
            if scroll.Visible then
                requestCanvas(entry)
                queuePendingRestore(entry)
                local version = entry.visibilityVersion
                task.delay(0.05, function()
                    if entry.visibilityVersion == version and scroll.Parent and scroll.Visible then requestCanvas(entry) end
                end)
            end
        end)
        requestCanvas(entry)
    end
    function manager:Forget(scroll)
        local entry = byScroll[scroll]
        local snapshot = entry and snapshots[entry]
        if snapshot then snapshots[entry] = nil; unobserve(snapshot) end
    end
    function manager:GetPosition(scroll)
        local entry = byScroll[scroll]
        local snapshot = entry and snapshots[entry]
        if snapshot and not snapshot.cancelled then return snapshot.position end
        return scroll and scroll.CanvasPosition
    end
    function manager:RestorePosition(scroll, position)
        local entry = byScroll[scroll]
        if not entry or not position then return end
        local previous = snapshots[entry]
        if previous then unobserve(previous) end
        local snapshot = { position = position, atBottom = false }
        snapshots[entry] = snapshot
        if canMeasure(entry) then
            observe(entry, snapshot)
            scroll.CanvasPosition = position
        end
        requestCanvas(entry)
        task.defer(function()
            if snapshots[entry] == snapshot and not snapshot.cancelled and canMeasure(entry) then
                scroll.CanvasPosition = position
            end
        end)
        queuePendingRestore(entry)
    end
    function manager:Suspend()
        generation = generation + 1
        stopObserving()
        for _, entry in ipairs(entries) do
            local previous = snapshots[entry]
            if entry.scroll.Parent and (not previous or previous.cancelled) then
                snapshots[entry] = capture(entry)
            end
        end
        self.suspended = true
        holdBars()
    end
    function manager:WatchRestoration()
        for _, entry in ipairs(entries) do
            local snapshot = snapshots[entry]
            if snapshot and entry.scroll.Visible then observe(entry, snapshot) end
        end
    end
    function manager:Resume(isCurrent)
        generation = generation + 1
        local serial = generation
        self:WatchRestoration()
        task.spawn(function()
            task.wait(); task.wait()
            if serial ~= generation or not isCurrent() then return end
            manager.suspended = false
            releaseBars()
            for _, update in ipairs(window._responsiveItems or {}) do update(window._compact, window._twoColumns) end
            for _, entry in ipairs(entries) do requestCanvas(entry) end
            task.wait(); task.wait()
            if serial ~= generation or not isCurrent() then return end
            for _, entry in ipairs(entries) do updateNow(entry) end
            task.wait()
            if serial ~= generation or not isCurrent() then return end
            for _, entry in ipairs(entries) do
                local snapshot = snapshots[entry]
                if snapshot then
                    if snapshot.cancelled or canMeasure(entry) then applySnapshot(entry) else unobserve(snapshot) end
                end
            end
        end)
    end
    frame:GetPropertyChangedSignal("Visible"):Connect(function()
        if not frame.Visible or manager.suspended or window.Minimized then return end
        for _, entry in ipairs(entries) do
            if entry.dirty then requestCanvas(entry) end
            if snapshots[entry] then queuePendingRestore(entry) end
        end
        if not visibilityRefreshQueued then
            visibilityRefreshQueued = true
            task.delay(0.05, function()
                visibilityRefreshQueued = false
                if not frame.Parent or not frame.Visible or manager.suspended or window.Minimized then return end
                for _, entry in ipairs(entries) do
                    if entry.scroll.Visible then requestCanvas(entry) end
                end
            end)
        end
    end)
    return manager
end

EterniumUI._Internal.EterniumUI_ViewportLimits = function(frame)
    local origin, screenSize = EterniumUI_Gui.AbsolutePosition, EterniumUI_Gui.AbsoluteSize
    if screenSize.X <= 1 or screenSize.Y <= 1 then
        local ok, area = pcall(function() return GuiService:GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets) end)
        if ok and area and area.Max.X > area.Min.X and area.Max.Y > area.Min.Y then
            origin = area.Min
            screenSize = area.Max - area.Min
        else
            local usable, inset, bottom = EterniumUI._Internal.EterniumUI_ViewportUsable()
            origin = Vector2.new(-inset.X, -inset.Y)
            screenSize = Vector2.new(usable.X + inset.X + bottom.X, usable.Y + inset.Y + bottom.Y)
        end
    end
    local padding = math.max(0, tonumber(frame:GetAttribute("EterniumUI_ViewportPadding")) or 0)
    padding = math.min(padding, screenSize.X / 2, screenSize.Y / 2)
    local size = frame.AbsoluteSize
    local minX, minY = origin.X + padding, origin.Y + padding
    local maxX = math.max(minX, origin.X + screenSize.X - size.X - padding)
    local maxY = math.max(minY, origin.Y + screenSize.Y - size.Y - padding)
    return minX, maxX, minY, maxY
end

EterniumUI._Internal.EterniumUI_ClampToViewport = function(frame)
    local minX, maxX, minY, maxY = EterniumUI._Internal.EterniumUI_ViewportLimits(frame)
    local abs = frame.AbsolutePosition
    local dx = math.clamp(abs.X, minX, maxX) - abs.X
    local dy = math.clamp(abs.Y, minY, maxY) - abs.Y
    if dx ~= 0 or dy ~= 0 then
        local pos = frame.Position
        frame.Position = UDim2.new(pos.X.Scale, pos.X.Offset + dx, pos.Y.Scale, pos.Y.Offset + dy)
    end
end

EterniumUI._Internal.EterniumUI_CleanupTransientGui = function(gui)
    local data = EterniumUI_TransientGuis[gui]
    if not data then return end
    EterniumUI_TransientGuis[gui] = nil
    EterniumUI_ClearTextBindings(gui)
    if data.connection then
        if data.connection.Connected then data.connection:Disconnect() end
        EterniumUI_ServiceConnections[data.connection] = nil
    end
    local painterOwners = gui:GetDescendants()
    table.insert(painterOwners, gui)
    EterniumUI._Internal.EterniumUI_ClearPaintersFor(painterOwners)
    for i = #EterniumUI_TransSurf, 1, -1 do
        local inst = EterniumUI_TransSurf[i]
        if inst:IsDescendantOf(gui) then EterniumUI_TransFactors[inst] = nil; table.remove(EterniumUI_TransSurf, i) end
    end
    for i = #EterniumUI_StrokeSurf, 1, -1 do
        if EterniumUI_StrokeSurf[i]:IsDescendantOf(gui) then table.remove(EterniumUI_StrokeSurf, i) end
    end
end
EterniumUI._Internal.EterniumUI_CloseTransientGui = function(gui)
    EterniumUI._Internal.EterniumUI_CleanupTransientGui(gui)
    gui:Destroy()
end
EterniumUI._Internal.EterniumUI_TrackTransientGui = function(gui, card, width, height)
    local data = {}
    EterniumUI_TransientGuis[gui] = data
    local scaler = Instance.new("UIScale")
    scaler.Name = "EterniumUI_DialogScale"
    scaler.Parent = card
    local function update()
        local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
        scaler.Scale = math.min(1, math.max(0.1, (usable.X - 24) / width), math.max(0.1, (usable.Y - 24) / height))
    end
    update()
    pcall(function() data.connection = EterniumUI._Internal.EterniumUI_ConnectGlobal(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), update) end)
    gui.Destroying:Connect(function() EterniumUI._Internal.EterniumUI_CleanupTransientGui(gui) end)
end

EterniumUI._Internal.EterniumUI_TopResizeDirection = function(frame, input)
    if frame:GetAttribute("EterniumUI_ShrinkBusy") then return nil end
    local rightMouse = input.UserInputType == Enum.UserInputType.MouseButton2
    local altMouse = input.UserInputType == Enum.UserInputType.MouseButton1 and
        (UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt))
    if not rightMouse and not altMouse then return nil end
    local x = input.Position.X - frame.AbsolutePosition.X
    local y = input.Position.Y - frame.AbsolutePosition.Y
    local width = frame.AbsoluteSize.X
    if x < 0 or x > width or y < 0 then return nil end
    if y < 24 and x < 24 then return "NW" end
    if y < 24 and x >= width - 24 then return "NE" end
    if y < 10 then return "N" end
    return nil
end

EterniumUI._Internal.EterniumUI_SamePointer = function(started, ended)
    return started and (started == ended or
        ((started.UserInputType == Enum.UserInputType.MouseButton1 or started.UserInputType == Enum.UserInputType.MouseButton2) and
            ended.UserInputType == started.UserInputType))
end

EterniumUI._Internal.EterniumUI_OverTitleControl = function(input, controls)
    if not input.Position then return false end
    for _, control in ipairs(controls) do
        if control.Visible then
            local position, size = control.AbsolutePosition, control.AbsoluteSize
            if input.Position.X >= position.X and input.Position.X < position.X + size.X and
               input.Position.Y >= position.Y and input.Position.Y < position.Y + size.Y then return true end
        end
    end
    return false
end

EterniumUI._Internal.EterniumUI_MakeDraggable = function(frame, handle, interaction, controls)
    handle.Active = true
    local dragging, start, startPos, startAbsolute, dragInput = false, nil, nil, nil, nil
    local function finish()
        if not dragging then return end
        local finished = dragInput
        dragging, dragInput = false, nil
        if interaction.input == finished then interaction.mode, interaction.input, interaction.cancel = nil, nil, nil end
    end
    local function stop(i)
        if dragging and EterniumUI._Internal.EterniumUI_SamePointer(dragInput, i) then finish() end
    end
    handle.InputBegan:Connect(function(i)
        if dragging or interaction.mode or EterniumUI._Internal.EterniumUI_OverTitleControl(i, controls) or EterniumUI._Internal.EterniumUI_TopResizeDirection(frame, i) then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragInput = true, i
            interaction.mode, interaction.input, interaction.cancel = "drag", i, finish
            start, startPos, startAbsolute = i.Position, frame.Position, frame.AbsolutePosition
            frame:SetAttribute("EterniumUI_Moved", true)
            EterniumUI._Internal.EterniumUI_CloseDropdown()
        end
    end)
    handle.InputEnded:Connect(stop)
    EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputEnded, stop)
    EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputChanged, function(i)
        if not dragging or not frame.Parent then return end
        if (dragInput.UserInputType == Enum.UserInputType.Touch and i == dragInput) or
           (dragInput.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - start
            local minX, maxX, minY, maxY = EterniumUI._Internal.EterniumUI_ViewportLimits(frame)
            local x = math.clamp(startAbsolute.X + d.X, minX, maxX) - startAbsolute.X
            local y = math.clamp(startAbsolute.Y + d.Y, minY, maxY) - startAbsolute.Y
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + x, startPos.Y.Scale, startPos.Y.Offset + y)
        end
    end)
end

local EterniumUI_RESIZE_DEFS = {
    { id = "S",  pos = UDim2.new(0, 24, 1, -10), size = UDim2.new(1, -48, 0, 10) },
    { id = "W",  pos = UDim2.new(0, 0, 0, EterniumUI_TITLEBAR_HEIGHT), size = UDim2.new(0, 10, 1, -(EterniumUI_TITLEBAR_HEIGHT + 24)) },
    { id = "E",  pos = UDim2.new(1, -14, 0, EterniumUI_TITLEBAR_HEIGHT), size = UDim2.new(0, 10, 1, -(EterniumUI_TITLEBAR_HEIGHT + 24)) },
    { id = "SW", pos = UDim2.new(0, 0, 1, -24),  size = UDim2.fromOffset(24, 24) },
    { id = "SE", pos = UDim2.new(1, -28, 1, -24),size = UDim2.fromOffset(24, 24) },
}

EterniumUI._Internal.EterniumUI_MakeResizable = function(frame, titlebar, interaction, controls, baseSize)
    local resizing, direction, startInput, startPoint, startSize, startPos, startAnchor = false, nil, nil, nil, nil, nil, nil
    local function finish()
        if not resizing then return end
        local finished = startInput
        resizing, direction, startInput = false, nil, nil
        if interaction.input == finished then interaction.mode, interaction.input, interaction.cancel = nil, nil, nil end
        if frame.Parent then EterniumUI._Internal.EterniumUI_ClampToViewport(frame) end
    end
    local function stop(i)
        if resizing and EterniumUI._Internal.EterniumUI_SamePointer(startInput, i) then finish() end
    end
    local function begin(i, dir, allowRight)
        if resizing or interaction.mode or frame:GetAttribute("EterniumUI_ShrinkBusy") then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch and
           not (allowRight and i.UserInputType == Enum.UserInputType.MouseButton2) then return end
        resizing, direction, startInput = true, dir, i
        interaction.mode, interaction.input, interaction.cancel = "resize", i, finish
        startPoint = i.Position
        startSize = Vector2.new(frame.Size.X.Offset, frame.Size.Y.Offset)
        startPos, startAnchor = frame.Position, frame.AnchorPoint
        if not frame:GetAttribute("EterniumUI_UserResized") then
            local base = EterniumUI._Internal.EterniumUI_BaseLogicalSize(baseSize, tonumber(frame:GetAttribute("EterniumUI_AutoScaleFactor")) or 1)
            frame:SetAttribute("EterniumUI_DesiredWidth", base.X)
            frame:SetAttribute("EterniumUI_DesiredHeight", base.Y)
        end
        frame:SetAttribute("EterniumUI_UserResized", true)
        frame:SetAttribute("EterniumUI_Moved", true)
        EterniumUI._Internal.EterniumUI_CloseDropdown()
    end
    for _, def in ipairs(EterniumUI_RESIZE_DEFS) do
        local h = Instance.new("Frame")
        h.Name = "EterniumUI_Resize_" .. def.id
        h.Active = true
        h.BackgroundTransparency = 1
        h.Position, h.Size = def.pos, def.size
        h.ZIndex = 200
        h.Parent = frame
        h.InputBegan:Connect(function(i) begin(i, def.id) end)
        h.InputEnded:Connect(stop)
    end
    titlebar.InputBegan:Connect(function(i)
        if EterniumUI._Internal.EterniumUI_OverTitleControl(i, controls) then return end
        local direction = EterniumUI._Internal.EterniumUI_TopResizeDirection(frame, i)
        if direction then begin(i, direction, true) end
    end)
    EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputEnded, stop)
    EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputChanged, function(i)
        if not resizing or not frame.Parent then return end
        if frame:GetAttribute("EterniumUI_ShrinkBusy") then finish(); return end
        if not ((startInput.UserInputType == Enum.UserInputType.Touch and i == startInput) or
                ((startInput.UserInputType == Enum.UserInputType.MouseButton1 or startInput.UserInputType == Enum.UserInputType.MouseButton2) and
                 i.UserInputType == Enum.UserInputType.MouseMovement)) then return end
        local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
        local scale = frame:GetAttribute("EterniumUI_Scale") or 1
        local margin = EterniumUI._Internal.EterniumUI_AutoViewportScale(usable) < 1 and EterniumUI._Internal.EterniumUI_ViewportMargin(usable, frame) or 8
        local maxW, maxH = math.max(1, (usable.X - margin) / scale), math.max(1, (usable.Y - margin) / scale)
        local minW, minH = EterniumUI._Internal.EterniumUI_ResponsiveMinimum(EterniumUI_MIN_SIZE.X, maxW), EterniumUI._Internal.EterniumUI_ResponsiveMinimum(EterniumUI_MIN_SIZE.Y, maxH)
        local d = i.Position - startPoint
        local w, hgt, dx, dy = startSize.X, startSize.Y, 0, 0
        if direction:find("E") then w = EterniumUI._Internal.EterniumUI_Clamp(startSize.X + d.X / scale, minW, maxW); dx = (w - startSize.X) * scale * startAnchor.X end
        if direction:find("W") then w = EterniumUI._Internal.EterniumUI_Clamp(startSize.X - d.X / scale, minW, maxW); dx = -(w - startSize.X) * scale * (1 - startAnchor.X) end
        if direction:find("S") then hgt = EterniumUI._Internal.EterniumUI_Clamp(startSize.Y + d.Y / scale, minH, maxH); dy = (hgt - startSize.Y) * scale * startAnchor.Y end
        if direction:find("N") then hgt = EterniumUI._Internal.EterniumUI_Clamp(startSize.Y - d.Y / scale, minH, maxH); dy = -(hgt - startSize.Y) * scale * (1 - startAnchor.Y) end
        if direction:find("E") or direction:find("W") then frame:SetAttribute("EterniumUI_DesiredWidth", w) end
        if direction:find("S") or direction:find("N") then frame:SetAttribute("EterniumUI_DesiredHeight", hgt) end
        frame.Size = UDim2.fromOffset(w, hgt)
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + dx, startPos.Y.Scale, startPos.Y.Offset + dy)
    end)
end

EterniumUI._Internal.EterniumUI_NewRow = function(page, height, element, useHitbox)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, height)
    row.BackgroundColor3 = EterniumUI_Theme.CardHover
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.ClipsDescendants = true
    EterniumUI._Internal.EterniumUI_LayoutChild(page, row)
    EterniumUI._Internal.EterniumUI_AddRadius(row, "Theme")
    local divider = Instance.new("ImageLabel")
    divider.Name = "EterniumUI_RowDivider"
    divider.Position = UDim2.new(0, EterniumUI_Visual.RowInset, 1, -1)
    divider.Size = UDim2.new(1, -2 * EterniumUI_Visual.RowInset, 0, 1)
    divider.BackgroundColor3 = EterniumUI_Theme.Border
    divider.BackgroundTransparency = 0.55
    divider.BorderSizePixel = 0
    divider.Image = ""
    divider.Active = false
    divider.Parent = row

    local hoverTarget = row
    local hitbox = nil
    if useHitbox then
        hitbox = Instance.new("TextButton")
        hitbox.Name = "Hitbox"
        hitbox.Size = UDim2.new(1, 0, 1, 0)
        hitbox.BackgroundTransparency = 1
        hitbox.Text = ""
        hitbox.ZIndex = 2
        hitbox.AutoButtonColor = false
        hitbox.Parent = row
        hoverTarget = hitbox
    end

    local hovering = false
    local hoverTween
    local function setHover(value)
        hovering = value and not (element and element.Disabled)
        if hoverTween then pcall(function() hoverTween:Cancel() end) end
        hoverTween = EterniumUI._Internal.EterniumUI_Animate(row, EterniumUI_Ease.Fast, { BackgroundTransparency = hovering and (0.65 + EterniumUI_GlobalTransparency * 0.2) or 1 })
        hoverTween:Play()
    end
    if element then
        element._clearRowHover = function()
            hovering = false
            if hoverTween then pcall(function() hoverTween:Cancel() end); hoverTween = nil end
            row.BackgroundTransparency = 1
        end
    end
    EterniumUI._Internal.EterniumUI_Paint(function()
        if hoverTween then pcall(function() hoverTween:Cancel() end); hoverTween = nil end
        row.BackgroundColor3 = EterniumUI_Theme.CardHover
        row.BackgroundTransparency = hovering and not (element and element.Disabled) and (0.65 + EterniumUI_GlobalTransparency * 0.2) or 1
        divider.BackgroundColor3 = EterniumUI_Theme.Border
    end, element)
    EterniumUI._Internal.EterniumUI_Connect(hoverTarget, hoverTarget.MouseEnter, function() setHover(true) end)
    EterniumUI._Internal.EterniumUI_Connect(hoverTarget, hoverTarget.MouseLeave, function() setHover(false) end)
    return row, hitbox
end

EterniumUI._Internal.EterniumUI_RowTitle = function(row, text, desc, rightPad, element)
    local pad = rightPad or 130
    local hasDescription = desc and desc ~= ""
    local l = Instance.new("TextLabel")
    l.Position = UDim2.fromOffset(EterniumUI_Visual.RowInset, hasDescription and 9 or 0)
    l.Size = hasDescription and UDim2.new(1, -pad, 0, 16) or UDim2.new(1, -pad, 1, 0)
    l.BackgroundTransparency = 1
    l.Text = EterniumUI._Internal.EterniumUI_NormalizeText(text)
    l.Font = EterniumUI_Brand.FontMedium
    l.TextSize = EterniumUI_Visual.ControlText
    l.TextColor3 = EterniumUI_Theme.Text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Parent = row
    if element then element._titleLabel = l end
    EterniumUI._Internal.EterniumUI_Paint(function() l.TextColor3 = EterniumUI_Theme.Text end, element)
    local descriptionLabel
    if hasDescription then
        local d = Instance.new("TextLabel")
        descriptionLabel = d
        d.Position = UDim2.fromOffset(EterniumUI_Visual.RowInset, 27)
        d.Size = UDim2.new(1, -pad, 0, 14)
        d.BackgroundTransparency = 1
        d.Text = EterniumUI._Internal.EterniumUI_NormalizeText(desc)
        d.Font = EterniumUI_Brand.FontBody
        d.TextSize = EterniumUI_Visual.DetailText
        d.TextColor3 = EterniumUI_Theme.TextDim
        d.TextXAlignment = Enum.TextXAlignment.Left
        d.TextTruncate = Enum.TextTruncate.AtEnd
        d.Parent = row
        if element then element._descriptionLabel = d end
        EterniumUI._Internal.EterniumUI_Paint(function() d.TextColor3 = EterniumUI_Theme.TextDim end, element)
    end
    local function updateSearch()
        EterniumUI._Internal.EterniumUI_SetSearchText(row, l.Text, descriptionLabel and descriptionLabel.Text or "", text, desc)
    end
    EterniumUI._Internal.EterniumUI_BindText(l, "Text", text, row, updateSearch)
    if descriptionLabel then EterniumUI._Internal.EterniumUI_BindText(descriptionLabel, "Text", desc, row, updateSearch) end
    return l, descriptionLabel
end

EterniumUI._Internal.EterniumUI_InstallDisabled = function(element, row, options, render)
    local initial = options.Disabled == true or options.Enabled == false
    function element:SetDisabled(disabled)
        if EterniumUI_Destroyed or not row.Parent then return false, "Control was destroyed" end
        if type(disabled) ~= "boolean" then return false, "Expected a boolean" end
        self.Disabled = disabled
        row:SetAttribute("EterniumUI_Disabled", disabled)
        if self._titleLabel then self._titleLabel.TextTransparency = disabled and 0.5 or 0 end
        if self._descriptionLabel then self._descriptionLabel.TextTransparency = disabled and 0.5 or 0 end
        if self._clearRowHover then self._clearRowHover() end
        if render then render(disabled) end
        return true
    end
    function element:SetEnabled(enabled)
        if type(enabled) ~= "boolean" then return false, "Expected a boolean" end
        return self:SetDisabled(not enabled)
    end
    function element:IsDisabled() return self.Disabled == true end
    element:SetDisabled(initial)
end

EterniumUI._Internal.EterniumUI_ValidConfigName = function(name)
    if type(name) ~= "string" then return false end
    if name == "" or name == "_autoload" or #name > 80 or name:match("^%s*$") then return false end
    if name:find("..", 1, true) or name:find('[\\/%c:*?"<>|]') then return false end
    return true
end

EterniumUI._Internal.EterniumUI_ConfigDirectory = function(configId)
    return EterniumUI_ConfigFolder .. "/" .. tostring(configId)
end
EterniumUI._Internal.EterniumUI_ConfigPath = function(configId, name)
    return EterniumUI_ConfigFolder .. "/" .. tostring(configId) .. ".json"
end
EterniumUI._Internal.EterniumUI_LegacyConfigPath = function(configId, name)
    return EterniumUI_ConfigFolder .. "/" .. tostring(configId) .. ".json"
end
EterniumUI._Internal.EterniumUI_EnsureConfigDirectory = function(configId)
    if not isfolder(EterniumUI_ConfigFolder) then makefolder(EterniumUI_ConfigFolder) end
    local dir = EterniumUI._Internal.EterniumUI_ConfigDirectory(configId)
    if not isfolder(dir) then makefolder(dir) end
end

EterniumUI._Internal.EterniumUI_SaveConfig = function(placeId, configName, data)
    if not EterniumUI._Internal.EterniumUI_ValidConfigName(configName) then return false, "Invalid config name" end
    if type(writefile) ~= "function" or type(isfolder) ~= "function" or type(makefolder) ~= "function" then
        return false, "Filesystem is unavailable"
    end
    local ok, err = pcall(function()
        EterniumUI._Internal.EterniumUI_EnsureConfigDirectory(placeId)
        writefile(EterniumUI._Internal.EterniumUI_ConfigPath(placeId, configName), HttpService:JSONEncode(data))
    end)
    if not ok then return false, tostring(err) end
    return true
end

EterniumUI._Internal.EterniumUI_LoadConfig = function(placeId, configName)
    if not EterniumUI._Internal.EterniumUI_ValidConfigName(configName) then return nil, "Invalid config name" end
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return nil, "Filesystem is unavailable" end
    local ok, data = pcall(function()
        local path = EterniumUI._Internal.EterniumUI_ConfigPath(placeId, configName)
        if not isfile(path) then path = EterniumUI._Internal.EterniumUI_LegacyConfigPath(placeId, configName) end
        if not isfile(path) then return nil end
        return HttpService:JSONDecode(readfile(path))
    end)
    if not ok then return nil, tostring(data) end
    if type(data) ~= "table" then return nil, "Config not found or invalid" end
    return data
end

EterniumUI._Internal.EterniumUI_DeleteConfig = function(placeId, configName)
    if not EterniumUI._Internal.EterniumUI_ValidConfigName(configName) then return false, "Invalid config name" end
    if type(delfile) ~= "function" or type(isfile) ~= "function" then return false, "Filesystem is unavailable" end
    local ok, err = pcall(function()
        local path = EterniumUI._Internal.EterniumUI_ConfigPath(placeId, configName)
        local legacy = EterniumUI._Internal.EterniumUI_LegacyConfigPath(placeId, configName)

        if isfile(legacy) then error("Legacy file must be removed manually: " .. legacy) end
        if not isfile(path) then error("Config not found") end
        delfile(path)
    end)
    if not ok then return false, tostring(err) end
    return true
end

EterniumUI._Internal.EterniumUI_ListConfigs = function(placeId)
    if type(listfiles) ~= "function" or type(isfolder) ~= "function" then return {} end
    local configs, seen = {}, {}
    local function add(name)
        if EterniumUI._Internal.EterniumUI_ValidConfigName(name) and not seen[name] then seen[name] = true; table.insert(configs, name) end
    end
    local ok, files = pcall(function()
        local dir = EterniumUI._Internal.EterniumUI_ConfigDirectory(placeId)
        return isfolder(dir) and listfiles(dir) or {}
    end)
    if ok then
        for _, file in ipairs(files) do
            local name = file:match("([^/\\]+)$") or file
            if name:sub(-5) == ".json" then add(name:sub(1, #name - 5)) end
        end
    end

    local legacyOk, legacyFiles = pcall(function()
        return isfolder(EterniumUI_ConfigFolder) and listfiles(EterniumUI_ConfigFolder) or {}
    end)
    if legacyOk then
        local base = tostring(placeId) .. "_"
        for _, file in ipairs(legacyFiles) do
            local name = file:match("([^/\\]+)$") or file
            if name:sub(1, #base) == base and name:sub(-5) == ".json" then add(name:sub(#base + 1, #name - 5)) end
        end
    end
    table.sort(configs)
    return configs
end

EterniumUI._Internal.EterniumUI_AutoloadPath = function(configId)
    return EterniumUI._Internal.EterniumUI_ConfigDirectory(configId) .. "/_autoload.json"
end
EterniumUI._Internal.EterniumUI_LegacyAutoloadPath = function(configId)
    return EterniumUI_ConfigFolder .. "/" .. tostring(configId) .. "__autoload.json"
end
EterniumUI._Internal.EterniumUI_GetAutoloadName = function(configId)
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return nil end
    local ok, name = pcall(function()
        local path = EterniumUI._Internal.EterniumUI_AutoloadPath(configId)
        if not isfile(path) then path = EterniumUI._Internal.EterniumUI_LegacyAutoloadPath(configId) end
        if isfile(path) then
            local data = HttpService:JSONDecode(readfile(path))
            return type(data) == "table" and data.name or nil
        end
        return nil
    end)
    return ok and EterniumUI._Internal.EterniumUI_ValidConfigName(name) and name or nil
end
EterniumUI._Internal.EterniumUI_SetAutoloadName = function(configId, name)
    if not EterniumUI._Internal.EterniumUI_ValidConfigName(name) then return false, "Invalid config name" end
    if type(writefile) ~= "function" or type(isfolder) ~= "function" or type(makefolder) ~= "function" then
        return false, "Filesystem is unavailable"
    end
    local ok, err = pcall(function()
        EterniumUI._Internal.EterniumUI_EnsureConfigDirectory(configId)
        writefile(EterniumUI._Internal.EterniumUI_AutoloadPath(configId), HttpService:JSONEncode({ name = name }))
    end)
    if not ok then return false, tostring(err) end
    return true
end

EterniumUI._Internal.EterniumUI_SaveKey = function(key, duration, filename)
    if not writefile then return false end
    return pcall(function()
        writefile(filename, HttpService:JSONEncode({ key = key, timestamp = os.time(), expiresAt = os.time() + (duration or 86400) }))
    end)
end

EterniumUI._Internal.EterniumUI_ClearKey = function(filename)
    if not delfile then return false end
    return pcall(function() if isfile(filename) then delfile(filename) end end)
end

EterniumUI._Internal.EterniumUI_LoadKey = function(filename)
    if not readfile or not isfile then return nil end
    local ok, data = pcall(function()
        if isfile(filename) then
            local d = HttpService:JSONDecode(readfile(filename))
            if d.expiresAt and os.time() > d.expiresAt then EterniumUI._Internal.EterniumUI_ClearKey(filename) return nil end
            return d.key
        end
        return nil
    end)
    return ok and data or nil
end

local EterniumUI_Startup = {}

function EterniumUI_Startup.ValidateKey(key, validator)
    if not key or key == "" then return false end
    if type(validator) == "function" then
        local success, result = pcall(validator, key)
        return success and result == true
    end
    return false
end

function EterniumUI_Startup.ValidateCachedKey(key, validator)
    if not key or key == "" then return false end
    local resolved, valid, cancelled = false, false, false
    local start = tick()
    local pending = task.spawn(function()
        local result = EterniumUI_Startup.ValidateKey(key, validator)
        if cancelled or EterniumUI_Destroyed or tick() - start >= 5 then return end
        valid, resolved = result, true
    end)
    while not resolved and not EterniumUI_Destroyed and tick() - start < 5 do task.wait(0.05) end
    if not resolved then
        cancelled = true
        EterniumUI._Internal.EterniumUI_CancelTask(pending)
    end
    return resolved and valid
end

function EterniumUI_Startup.ShowDiscordPrompt(invite, callback)
    local gui = Instance.new("ScreenGui")
    gui.Name = EterniumUI._Internal.EterniumUI_RandName("Discord")
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    EterniumUI._Internal.EterniumUI_InitGui(gui, 250)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(460, 280)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame.BackgroundColor3 = EterniumUI_Theme.Background
    frame.BorderSizePixel = 0
    frame.Parent = gui
    EterniumUI._Internal.EterniumUI_TrackTransientGui(gui, frame, 460, 280)
    EterniumUI._Internal.EterniumUI_AddStroke(frame, EterniumUI_Theme.Border)
    EterniumUI._Internal.EterniumUI_AddRadius(frame, "Window")
    EterniumUI._Internal.EterniumUI_RegTrans(frame)
    EterniumUI._Internal.EterniumUI_Paint(function() frame.BackgroundColor3 = EterniumUI_Theme.Background end, gui)
    local iconFrame = Instance.new("Frame")
    iconFrame.Size = UDim2.fromOffset(44, 44)
    iconFrame.Position = UDim2.new(0.5, -22, 0, 20)
    iconFrame.BackgroundColor3 = EterniumUI_Theme.Accent
    iconFrame.BorderSizePixel = 0
    iconFrame.Parent = frame
    EterniumUI._Internal.EterniumUI_AddRadius(iconFrame, 10)
    EterniumUI._Internal.EterniumUI_Paint(function() iconFrame.BackgroundColor3 = EterniumUI_Theme.Accent end, gui)
    local iconLetter = EterniumUI._Internal.EterniumUI_CreateLogo(iconFrame, 34, function() return EterniumUI_Theme.Background end)
    iconLetter.Position = UDim2.fromOffset(5, 5)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 0, 24)
    title.Position = UDim2.new(0.5, 0, 0, 76)
    title.AnchorPoint = Vector2.new(0.5, 0)
    title.BackgroundTransparency = 1
    title.Text = EterniumUI_Locale.JoinDiscord
    title.Font = EterniumUI_Brand.Font
    title.TextSize = 18
    title.TextColor3 = EterniumUI_Theme.Text
    title.TextXAlignment = Enum.TextXAlignment.Center
    title.Parent = frame
    EterniumUI._Internal.EterniumUI_Paint(function() title.TextColor3 = EterniumUI_Theme.Text end, gui)
    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -40, 0, 36)
    sub.Position = UDim2.new(0.5, 0, 0, 108)
    sub.AnchorPoint = Vector2.new(0.5, 0)
    sub.BackgroundTransparency = 1
    sub.Text = EterniumUI_Locale.DiscordSubtitle
    sub.Font = EterniumUI_Brand.FontBody
    sub.TextSize = EterniumUI_Visual.DetailText
    sub.TextColor3 = EterniumUI_Theme.TextDim
    sub.TextXAlignment = Enum.TextXAlignment.Center
    sub.TextWrapped = true
    sub.Parent = frame
    EterniumUI._Internal.EterniumUI_Paint(function() sub.TextColor3 = EterniumUI_Theme.TextDim end, gui)
    local inviteLabel = Instance.new("Frame")
    inviteLabel.Size = UDim2.new(1, -40, 0, 44)
    inviteLabel.Position = UDim2.new(0.5, 0, 0, 156)
    inviteLabel.AnchorPoint = Vector2.new(0.5, 0)
    inviteLabel.BackgroundColor3 = EterniumUI_Theme.Card
    inviteLabel.BorderSizePixel = 0
    inviteLabel.Parent = frame
    EterniumUI._Internal.EterniumUI_AddStroke(inviteLabel, EterniumUI_Theme.Border)
    EterniumUI._Internal.EterniumUI_AddRadius(inviteLabel, "Theme")
    EterniumUI._Internal.EterniumUI_RegTrans(inviteLabel)
    EterniumUI._Internal.EterniumUI_Paint(function() inviteLabel.BackgroundColor3 = EterniumUI_Theme.Card end, gui)
    local inviteText = Instance.new("TextLabel")
    inviteText.Position = UDim2.fromOffset(12, 0)
    inviteText.Size = UDim2.new(1, -24, 1, 0)
    inviteText.BackgroundTransparency = 1
    inviteText.Text = "discord.gg/" .. invite
    inviteText.Font = EterniumUI_Brand.FontMono
    inviteText.TextSize = 14
    inviteText.TextColor3 = EterniumUI_Theme.Accent
    inviteText.TextXAlignment = Enum.TextXAlignment.Center
    inviteText.Parent = inviteLabel
    EterniumUI._Internal.EterniumUI_Paint(function() inviteText.TextColor3 = EterniumUI_Theme.Accent end, gui)
    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0.5, -24, 0, 44)
    copyBtn.Position = UDim2.new(0, 20, 0, 216)
    copyBtn.BackgroundColor3 = EterniumUI_Theme.Accent
    copyBtn.BorderSizePixel = 0
    copyBtn.Text = EterniumUI_Locale.CopyLink
    copyBtn.Font = EterniumUI_Brand.FontBody
    copyBtn.TextSize = 14
    copyBtn.TextColor3 = EterniumUI_Theme.Background
    copyBtn.AutoButtonColor = false
    copyBtn.Parent = frame
    EterniumUI._Internal.EterniumUI_AddRadius(copyBtn, "Theme")
    EterniumUI._Internal.EterniumUI_Paint(function() copyBtn.BackgroundColor3 = EterniumUI_Theme.Accent; copyBtn.TextColor3 = EterniumUI_Theme.Background end, gui)
    local skipBtn = Instance.new("TextButton")
    skipBtn.Size = UDim2.new(0.5, -24, 0, 44)
    skipBtn.Position = UDim2.new(0.5, 4, 0, 216)
    skipBtn.BackgroundColor3 = EterniumUI_Theme.Card
    skipBtn.BorderSizePixel = 0
    skipBtn.Text = EterniumUI_Locale.Skip
    skipBtn.Font = EterniumUI_Brand.FontBody
    skipBtn.TextSize = 14
    skipBtn.TextColor3 = EterniumUI_Theme.Text
    skipBtn.AutoButtonColor = false
    skipBtn.Parent = frame
    local showingLink = false
    EterniumUI._Internal.EterniumUI_BindLocaleRefresh(gui, function()
        title.Text = EterniumUI_Locale.JoinDiscord
        sub.Text = EterniumUI_Locale.DiscordSubtitle
        skipBtn.Text = EterniumUI_Locale.Skip
        if not showingLink then copyBtn.Text = EterniumUI_Locale.CopyLink end
    end)
    local skipSt = EterniumUI._Internal.EterniumUI_AddStroke(skipBtn, EterniumUI_Theme.Border)
    EterniumUI._Internal.EterniumUI_AddRadius(skipBtn, "Theme")
    EterniumUI._Internal.EterniumUI_Paint(function() skipBtn.BackgroundColor3 = EterniumUI_Theme.Card; skipBtn.TextColor3 = EterniumUI_Theme.Text end, gui)
    skipBtn.MouseEnter:Connect(function() EterniumUI._Internal.EterniumUI_Animate(skipSt, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.BorderHover }):Play() end)
    skipBtn.MouseLeave:Connect(function() EterniumUI._Internal.EterniumUI_Animate(skipSt, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.Border }):Play() end)
    copyBtn.Activated:Connect(function()
        local link = "https://discord.gg/" .. invite
        local copied = false
        if type(setclipboard) == "function" then copied = pcall(setclipboard, link)
        elseif type(toclipboard) == "function" then copied = pcall(toclipboard, link) end
        if copied then
            copyBtn.Text = EterniumUI_Locale.Copied
            task.delay(1.5, function()
                if copyBtn.Parent then copyBtn.Text = EterniumUI_Locale.CopyLink end
            end)
        else
            showingLink = true
            copyBtn.Text = link
            task.delay(3, function()
                showingLink = false
                if copyBtn.Parent then copyBtn.Text = EterniumUI_Locale.CopyLink end
            end)
            return
        end
        EterniumUI._Internal.EterniumUI_CloseTransientGui(gui)
        callback(true)
    end)
    skipBtn.Activated:Connect(function() EterniumUI._Internal.EterniumUI_CloseTransientGui(gui); callback(false) end)
    return gui
end

function EterniumUI_Startup.ShowKeyScreen(options, validator, callback)
    local gui = Instance.new("ScreenGui")
    gui.Name = EterniumUI._Internal.EterniumUI_RandName("Key")
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    EterniumUI._Internal.EterniumUI_InitGui(gui, 200)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(430, 280)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame.BackgroundColor3 = EterniumUI_Theme.Background
    frame.BorderSizePixel = 0
    frame.Parent = gui
    EterniumUI._Internal.EterniumUI_TrackTransientGui(gui, frame, 430, 280)
    EterniumUI._Internal.EterniumUI_AddStroke(frame, EterniumUI_Theme.Border)
    EterniumUI._Internal.EterniumUI_AddRadius(frame, "Window")
    EterniumUI._Internal.EterniumUI_RegTrans(frame)
    EterniumUI._Internal.EterniumUI_Paint(function() frame.BackgroundColor3 = EterniumUI_Theme.Background end, gui)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 24)
    title.Position = UDim2.fromOffset(16, 18)
    title.BackgroundTransparency = 1
    title.Text = options.Title and EterniumUI._Internal.EterniumUI_NormalizeText(options.Title) or EterniumUI_Locale.EnterKey
    title.Font = EterniumUI_Brand.Font
    title.TextSize = 16
    title.TextColor3 = EterniumUI_Theme.Text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame
    EterniumUI._Internal.EterniumUI_Paint(function() title.TextColor3 = EterniumUI_Theme.Text end, gui)
    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -24, 0, 18)
    sub.Position = UDim2.fromOffset(16, 46)
    sub.BackgroundTransparency = 1
    sub.Text = options.Subtitle and EterniumUI._Internal.EterniumUI_NormalizeText(options.Subtitle) or EterniumUI_Locale.EnterKeySubtitle
    sub.Font = EterniumUI_Brand.FontBody
    sub.TextSize = 12
    sub.TextColor3 = EterniumUI_Theme.TextDim
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = frame
    EterniumUI._Internal.EterniumUI_Paint(function() sub.TextColor3 = EterniumUI_Theme.TextDim end, gui)
    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -32, 0, 38)
    input.Position = UDim2.fromOffset(16, 80)
    input.BackgroundColor3 = EterniumUI_Theme.Card
    input.BorderSizePixel = 0
    input.Text = ""
    input.PlaceholderText = EterniumUI_Locale.EnterKeyPlaceholder
    input.Font = EterniumUI_Brand.FontMono
    input.TextSize = 13
    input.TextColor3 = EterniumUI_Theme.Text
    input.PlaceholderColor3 = EterniumUI_Theme.TextDim
    input.TextXAlignment = Enum.TextXAlignment.Left
    input.ClearTextOnFocus = false
    input.Parent = frame
    local ist = EterniumUI._Internal.EterniumUI_AddStroke(input, EterniumUI_Theme.Border)
    EterniumUI._Internal.EterniumUI_AddRadius(input, "Theme")
    EterniumUI._Internal.EterniumUI_RegTrans(input)
    EterniumUI._Internal.EterniumUI_Paint(function() input.BackgroundColor3 = EterniumUI_Theme.Card; input.TextColor3 = EterniumUI_Theme.Text; input.PlaceholderColor3 = EterniumUI_Theme.TextDim end, gui)
    local ip = Instance.new("UIPadding")
    ip.PaddingLeft = UDim.new(0, 12); ip.PaddingRight = UDim.new(0, 12); ip.Parent = input
    input.Focused:Connect(function() ist.Color = EterniumUI_Theme.BorderHover end)
    input.FocusLost:Connect(function() ist.Color = EterniumUI_Theme.Border end)
    local note = Instance.new("TextLabel")
    note.Size = UDim2.new(1, -32, 0, 18)
    note.Position = UDim2.fromOffset(16, 124)
    note.BackgroundTransparency = 1
    note.Text = EterniumUI._Internal.EterniumUI_NormalizeText(options.Note or "")
    note.Font = EterniumUI_Brand.FontBody
    note.TextSize = 11
    note.TextColor3 = EterniumUI_Theme.TextDim
    note.TextXAlignment = Enum.TextXAlignment.Left
    note.Parent = frame
    EterniumUI._Internal.EterniumUI_Paint(function() note.TextColor3 = EterniumUI_Theme.TextDim end, gui)
    local submit = Instance.new("TextButton")
    submit.Size = UDim2.new(0.5, -21, 0, 40)
    submit.Position = UDim2.new(0, 16, 0, 162)
    submit.BackgroundColor3 = EterniumUI_Theme.Accent
    submit.BorderSizePixel = 0
    submit.Text = EterniumUI_Locale.Submit
    submit.Font = EterniumUI_Brand.FontBody
    submit.TextSize = 13
    submit.TextColor3 = EterniumUI_Theme.Background
    submit.AutoButtonColor = false
    submit.Parent = frame
    EterniumUI._Internal.EterniumUI_AddRadius(submit, "Theme")
    EterniumUI._Internal.EterniumUI_Paint(function() submit.BackgroundColor3 = EterniumUI_Theme.Accent; submit.TextColor3 = EterniumUI_Theme.Background end, gui)
    local cancel = Instance.new("TextButton")
    cancel.Size = UDim2.new(0.5, -21, 0, 40)
    cancel.Position = UDim2.new(0.5, 5, 0, 162)
    cancel.BackgroundColor3 = EterniumUI_Theme.CardHover
    cancel.BorderSizePixel = 0
    cancel.Text = EterniumUI_Locale.Cancel
    cancel.Font = EterniumUI_Brand.FontBody
    cancel.TextSize = 13
    cancel.TextColor3 = EterniumUI_Theme.TextDim
    cancel.AutoButtonColor = false
    cancel.Parent = frame
    local cst = EterniumUI._Internal.EterniumUI_AddStroke(cancel, EterniumUI_Theme.Border)
    EterniumUI._Internal.EterniumUI_AddRadius(cancel, "Theme")
    EterniumUI._Internal.EterniumUI_Paint(function() cancel.BackgroundColor3 = EterniumUI_Theme.CardHover; cancel.TextColor3 = EterniumUI_Theme.TextDim end, gui)
    cancel.MouseEnter:Connect(function() EterniumUI._Internal.EterniumUI_Animate(cst, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.BorderHover }):Play() end)
    cancel.MouseLeave:Connect(function() EterniumUI._Internal.EterniumUI_Animate(cst, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.Border }):Play() end)
    local err = Instance.new("TextLabel")
    err.Size = UDim2.new(1, -32, 0, 20)
    err.Position = UDim2.fromOffset(16, 214)
    err.BackgroundTransparency = 1
    err.Text = ""
    err.Font = EterniumUI_Brand.FontBody
    err.TextSize = 11
    err.TextColor3 = EterniumUI_Theme.Error
    err.TextXAlignment = Enum.TextXAlignment.Left
    err.Parent = frame
    local statusKey
    EterniumUI._Internal.EterniumUI_BindLocaleRefresh(gui, function()
        title.Text = options.Title and EterniumUI._Internal.EterniumUI_NormalizeText(options.Title) or EterniumUI_Locale.EnterKey
        sub.Text = options.Subtitle and EterniumUI._Internal.EterniumUI_NormalizeText(options.Subtitle) or EterniumUI_Locale.EnterKeySubtitle
        note.Text = EterniumUI._Internal.EterniumUI_NormalizeText(options.Note or "")
        input.PlaceholderText = EterniumUI_Locale.EnterKeyPlaceholder
        submit.Text = EterniumUI_Locale.Submit
        cancel.Text = EterniumUI_Locale.Cancel
        err.Text = statusKey and EterniumUI_Locale[statusKey] or ""
    end)
    local submitting = false
    local validationTask, validationGeneration = nil, 0
    local function cancelValidation()
        validationGeneration = validationGeneration + 1
        local pending = validationTask
        validationTask = nil
        EterniumUI._Internal.EterniumUI_CancelTask(pending)
    end
    gui.Destroying:Connect(cancelValidation)
    local function doSubmit()
        if submitting or not gui.Parent then return end
        submitting = true
        validationGeneration = validationGeneration + 1
        local generation = validationGeneration
        local key = input.Text
        statusKey = "Validating"
        err.Text = EterniumUI_Locale[statusKey]
        err.TextColor3 = EterniumUI_Theme.TextDim
        task.spawn(function()
            if generation ~= validationGeneration or EterniumUI_Destroyed or not gui.Parent then return end
            local resolved = false
            local result = false
            local start = tick()
            validationTask = task.defer(function()
                if generation ~= validationGeneration or EterniumUI_Destroyed or not gui.Parent or tick() - start >= 5 then return end
                local value = EterniumUI_Startup.ValidateKey(key, validator)
                if generation ~= validationGeneration or EterniumUI_Destroyed or not gui.Parent or tick() - start >= 5 then return end
                result = value
                resolved = true
                validationTask = nil
            end)
            while not resolved and generation == validationGeneration and not EterniumUI_Destroyed and gui.Parent and tick() - start < 5 do task.wait(0.05) end
            if generation ~= validationGeneration or EterniumUI_Destroyed or not gui.Parent then return end
            submitting = false
            if not resolved then
                cancelValidation()
                statusKey = "KeyTimeout"
                err.Text = EterniumUI_Locale[statusKey]
                err.TextColor3 = EterniumUI_Theme.Error
                return
            end
            if result then
                EterniumUI._Internal.EterniumUI_SaveKey(key, options.Duration, options.FileName)
                EterniumUI._Internal.EterniumUI_CloseTransientGui(gui)
                callback(true, key)
            else
                statusKey = "InvalidKey"
                err.Text = EterniumUI_Locale[statusKey]
                err.TextColor3 = EterniumUI_Theme.Error
                input.Text = ""
            end
        end)
    end
    submit.Activated:Connect(doSubmit)
    input.FocusLost:Connect(function(enter) if enter then doSubmit() end end)
    cancel.Activated:Connect(function() EterniumUI._Internal.EterniumUI_CloseTransientGui(gui); callback(false, nil) end)
    input:CaptureFocus()
    return gui
end

function EterniumUI_Notify.TextHeight(text, size, width, font)
    local ok, bounds = pcall(function()
        return TextService:GetTextSize(tostring(text or ""), size, font or EterniumUI_Brand.FontBody, Vector2.new(math.max(1, width), 1000000))
    end)
    if ok and bounds and type(bounds.Y) == "number" and bounds.Y > 0 then return math.ceil(bounds.Y) end
    local chars = math.max(1, math.floor(math.max(1, width) / (size * 0.55)))
    local lines = 0
    for line in (tostring(text or "") .. "\n"):gmatch("(.-)\n") do
        lines = lines + math.max(1, math.ceil(#line / chars))
    end
    return math.max(size, math.ceil(lines * size * 1.2))
end

function EterniumUI_Notify.Metrics(title, content, hasInput, hasButtons, width, available)
    available = math.max(1, available)
    local titleHeight = math.min(42, math.max(16, EterniumUI_Notify.TextHeight(title, EterniumUI_Visual.ControlText, width - 72, EterniumUI_Brand.FontMedium)))
    local contentY = math.max(36, 13 + titleHeight + 4)
    local contentHeight = math.max(18, EterniumUI_Notify.TextHeight(content, EterniumUI_Visual.DetailText, width - 40))
    local extra = hasInput and 56 or (hasButtons and 54 or 14)
    local visibleHeight = math.min(contentHeight, math.max(1, available - contentY - extra))
    return {
        titleHeight = titleHeight, contentY = contentY, contentHeight = contentHeight,
        visibleHeight = visibleHeight, height = contentY + visibleHeight + extra,
    }
end

EterniumUI_Notify.Flushing = false
function EterniumUI_Notify.Flush()
    if EterniumUI_Notify.Flushing or EterniumUI_Destroyed then return end
    EterniumUI_Notify.Flushing = true
    local ok, err = pcall(function()
        while #EterniumUI_Notify.Queue > 0 and not EterniumUI_Destroyed do
            local nextEntry = EterniumUI_Notify.Queue[1]
            if nextEntry.measure then nextEntry.height = nextEntry.measure().height end
            local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
            local available = math.max(1, usable.Y - 40)
            local function usedHeight()
                local height = 0
                for _, entry in ipairs(EterniumUI_Notify.Visible) do height = height + entry.height + 8 end
                return height
            end
            while #EterniumUI_Notify.Visible > 0 and (#EterniumUI_Notify.Visible >= EterniumUI_Notify.Max or usedHeight() + nextEntry.height > available) do
                local oldest = EterniumUI_Notify.Visible[1]
                if oldest and oldest.destroy then oldest.destroy("Overflow") else break end
                if EterniumUI_Destroyed then break end
            end
            if EterniumUI_Destroyed then break end
            local data = table.remove(EterniumUI_Notify.Queue, 1)
            if data then data.render() end
        end
    end)
    EterniumUI_Notify.Flushing = false

end

function EterniumUI:Notify(options)
    if EterniumUI_Destroyed then return false, "Library was destroyed" end
    options = options or {}
    local titleSource = tostring(options.Title or "Eternium")
    local contentSource = tostring(options.Content or "")
    local t, c
    local d = options.Duration
    local automaticDuration = d == nil
    local style = (options.Style or "Info"):lower()
    if style == "error" and type(EterniumUI_Environment) == "table" and type(EterniumUI_Environment.__ETERNIUM_SHOW_ERROR) == "function" then
        local shown = pcall(EterniumUI_Environment.__ETERNIUM_SHOW_ERROR, titleSource .. "\n" .. contentSource)
        if shown then return true end
    end
    local buttons = options.Buttons or {}
    local onOpen = options.OnOpen
    local onClose = options.OnClose
    local inputCallback = options.InputCallback
    local hasInput = options.Input == true
    local hasButtons = #buttons > 0 or hasInput
    local cachedWidth, cachedAvailable, cachedMetrics
    local function resolveText(source, key, args, formatArg)
        local text = key and EterniumUI_Locale[key] or nil
        if text == nil then return EterniumUI._Internal.EterniumUI_NormalizeText(source) end
        if args then
            local formatted = table.clone(args)
            if formatArg and formatted[formatArg] ~= nil then
                formatted[formatArg] = EterniumUI._Internal.EterniumUI_FormatError(formatted[formatArg])
            end
            local ok, result = pcall(string.format, text, table.unpack(formatted))
            if ok then return result end
        end
        return text
    end
    local function updateText()
        local newTitle = resolveText(titleSource, options._TitleKey, options._TitleArgs)
        local newContent = resolveText(contentSource, options._ContentKey, options._ContentArgs, options._FormatArg)
        if t ~= newTitle or c ~= newContent then
            t, c = newTitle, newContent
            cachedWidth, cachedAvailable, cachedMetrics = nil, nil, nil
        end
    end
    local function measure(width)
        updateText()
        width = width or EterniumUI_NOTIFY_WIDTH
        local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
        local available = math.max(1, usable.Y - 40)
        if width ~= cachedWidth or available ~= cachedAvailable then
            cachedWidth, cachedAvailable = width, available
            cachedMetrics = EterniumUI_Notify.Metrics(t, c, hasInput, hasButtons, width, available)
        end
        return cachedMetrics
    end
    if d == nil then
        local metrics = measure()
        if metrics.contentHeight > metrics.visibleHeight then
            d = 0
        else
            d = math.clamp(math.ceil(#c / 20), 3, 20)
        end
    end
    local function styleColor()
        if style == "success" then return EterniumUI_Theme.Success end
        if style == "warning" then return EterniumUI_Theme.Warning end
        if style == "error" then return EterniumUI_Theme.Error end
        return EterniumUI_Theme.Info
    end
    local function borderColor()
        local base, tint = EterniumUI_Theme.Border, styleColor()
        return Color3.new((base.R + tint.R) * 0.5, (base.G + tint.G) * 0.5, (base.B + tint.B) * 0.5)
    end

    local function render()
        if EterniumUI_Destroyed then return end
        local destroyNotify, entry
        local holder = Instance.new("Frame")
        holder.Name = "EterniumUI_Notification"
        holder.Size = UDim2.fromOffset(0, measure().height)
        holder.BackgroundTransparency = 1
        holder.ClipsDescendants = true
        holder.Parent = EterniumUI_Notify.Container
        local card = Instance.new("Frame")
        card.Name = "EterniumUI_NotificationCard"
        card.BackgroundColor3 = EterniumUI_Theme.Card
        card.BorderSizePixel = 0
        card.Parent = holder
        EterniumUI._Internal.EterniumUI_AddStroke(card, nil, nil, holder, borderColor)
        EterniumUI._Internal.EterniumUI_AddRadius(card, "Window", holder)
        EterniumUI._Internal.EterniumUI_RegTrans(card)
        EterniumUI._Internal.EterniumUI_Paint(function() card.BackgroundColor3 = EterniumUI_Theme.Card end, holder)
        local tl = Instance.new("TextLabel")
        tl.Name = "EterniumUI_NotificationTitle"
        tl.Position = UDim2.fromOffset(16, 13)
        tl.BackgroundTransparency = 1
        tl.Text = t
        tl.Font = EterniumUI_Brand.FontMedium
        tl.TextSize = EterniumUI_Visual.ControlText
        tl.TextColor3 = EterniumUI_Theme.Text
        tl.TextXAlignment = Enum.TextXAlignment.Left
        tl.TextYAlignment = Enum.TextYAlignment.Top
        tl.TextWrapped = true
        tl.TextTruncate = Enum.TextTruncate.AtEnd
        tl.Parent = card
        EterniumUI._Internal.EterniumUI_Paint(function() tl.TextColor3 = EterniumUI_Theme.Text end, holder)
        local close = Instance.new("TextButton")
        close.Size = UDim2.fromOffset(40, 36)
        close.Position = UDim2.new(1, -48, 0, 0)
        close.BackgroundTransparency = 1
        close.Text = ""
        close.AutoButtonColor = false
        close.Parent = card
        EterniumUI._Internal.EterniumUI_CreateButtonIcon(close, "x", 18, EterniumUI_Theme.TextDim)
        EterniumUI._Internal.EterniumUI_Paint(function() EterniumUI._Internal.EterniumUI_SetButtonIconColor(close, EterniumUI_Theme.TextDim) end, holder)
        close.Activated:Connect(function() destroyNotify("Close") end)
        local scroll = Instance.new("ScrollingFrame")
        scroll.Name = "EterniumUI_NotificationScroll"
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ClipsDescendants = true
        scroll.ScrollingDirection = Enum.ScrollingDirection.Y
        scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
        scroll.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover
        scroll.Parent = card
        local cl = Instance.new("TextLabel")
        cl.Name = "EterniumUI_NotificationContent"
        cl.BackgroundTransparency = 1
        cl.Text = c
        cl.Font = EterniumUI_Brand.FontBody
        cl.TextSize = EterniumUI_Visual.DetailText
        cl.TextColor3 = EterniumUI_Theme.TextDim
        cl.TextXAlignment = Enum.TextXAlignment.Left
        cl.TextYAlignment = Enum.TextYAlignment.Top
        cl.TextWrapped = true
        cl.Parent = scroll
        EterniumUI._Internal.EterniumUI_Paint(function() cl.TextColor3 = EterniumUI_Theme.TextDim; scroll.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover end, holder)
        EterniumUI._Internal.EterniumUI_BindLocaleRefresh(holder, function()
            updateText()
            if tl.Parent then tl.Text = t end
            if cl.Parent then cl.Text = c end
        end)

        local inputBox, submit, btnRow
        if hasInput then
            inputBox = Instance.new("TextBox")
            inputBox.Size = UDim2.new(1, -112, 0, 36)
            inputBox.BackgroundColor3 = EterniumUI_Theme.Background
            inputBox.BorderSizePixel = 0
            inputBox.Text = ""
            inputBox.PlaceholderText = options.InputPlaceholder and EterniumUI._Internal.EterniumUI_NormalizeText(options.InputPlaceholder) or EterniumUI_Locale.InputPlaceholder
            inputBox.Font = EterniumUI_Brand.FontMono
            inputBox.TextSize = 12
            inputBox.TextColor3 = EterniumUI_Theme.Text
            inputBox.PlaceholderColor3 = EterniumUI_Theme.TextDim
            inputBox.TextXAlignment = Enum.TextXAlignment.Left
            inputBox.ClearTextOnFocus = false
            inputBox.Parent = card
            local ibst = EterniumUI._Internal.EterniumUI_AddStroke(inputBox, EterniumUI_Theme.Border, nil, holder)
            EterniumUI._Internal.EterniumUI_AddRadius(inputBox, 5)
            local ibpad = Instance.new("UIPadding")
            ibpad.PaddingLeft = UDim.new(0, 8); ibpad.PaddingRight = UDim.new(0, 8); ibpad.Parent = inputBox
            inputBox.Focused:Connect(function() ibst.Color = EterniumUI_Theme.BorderHover end)
            local function submitInput()
                if EterniumUI_Destroyed or not entry or entry.closed or entry.inputRunning then return end
                entry.inputRunning = true
                EterniumUI._Internal.EterniumUI_SafeUserCall(inputCallback, inputBox.Text)
                entry.inputRunning = false
                if options.CloseOnInput ~= false then destroyNotify("Input") end
            end
            inputBox.FocusLost:Connect(function(enter)
                if EterniumUI_Destroyed then return end
                ibst.Color = EterniumUI_Theme.Border
                if enter then submitInput() end
            end)
            submit = Instance.new("TextButton")
            submit.Size = UDim2.fromOffset(72, 36)
            submit.BackgroundColor3 = EterniumUI_Theme.Background
            submit.BorderSizePixel = 0
            submit.Text = EterniumUI_Locale.Submit
            submit.Font = EterniumUI_Brand.FontBody
            submit.TextSize = 12
            submit.TextColor3 = EterniumUI_Theme.Text
            submit.AutoButtonColor = false
            submit.Parent = card
            EterniumUI._Internal.EterniumUI_AddStroke(submit, EterniumUI_Theme.Border, nil, holder)
            EterniumUI._Internal.EterniumUI_AddRadius(submit, 5)
            EterniumUI._Internal.EterniumUI_Paint(function()
                submit.BackgroundColor3 = EterniumUI_Theme.Background
                submit.TextColor3 = EterniumUI_Theme.Text
                submit.Text = EterniumUI_Locale.Submit
                inputBox.PlaceholderText = options.InputPlaceholder and EterniumUI._Internal.EterniumUI_NormalizeText(options.InputPlaceholder) or EterniumUI_Locale.InputPlaceholder
            end, holder)
            submit.Activated:Connect(submitInput)
        end

        if hasButtons and not hasInput then
            btnRow = Instance.new("Frame")
            btnRow.Name = "EterniumUI_NotificationActions"
            btnRow.Size = UDim2.new(1, -32, 0, 34)
            btnRow.BackgroundTransparency = 1
            btnRow.Parent = card
            local btnLayout = Instance.new("UIListLayout")
            btnLayout.FillDirection = Enum.FillDirection.Horizontal
            btnLayout.Padding = UDim.new(0, 6)
            btnLayout.Parent = btnRow
            for _, btnData in ipairs(buttons) do
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1 / #buttons, -6 * (#buttons - 1) / #buttons, 1, 0)
                btn.BackgroundColor3 = EterniumUI_Theme.Background
                btn.BorderSizePixel = 0
                btn.Text = EterniumUI._Internal.EterniumUI_NormalizeText(btnData.Title or "")
                btn.Font = EterniumUI_Brand.FontBody
                btn.TextSize = 12
                btn.TextColor3 = EterniumUI_Theme.Text
                btn.AutoButtonColor = false
                btn.Parent = btnRow
                if btnData._TitleKey then
                    EterniumUI._Internal.EterniumUI_BindLocaleRefresh(holder, function()
                        if btn.Parent then btn.Text = EterniumUI_Locale[btnData._TitleKey] or tostring(btnData.Title or "") end
                    end)
                else
                    EterniumUI._Internal.EterniumUI_BindText(btn, "Text", btnData.Title or "", holder)
                end
                local bst = EterniumUI._Internal.EterniumUI_AddStroke(btn, EterniumUI_Theme.Border, nil, holder)
                EterniumUI._Internal.EterniumUI_AddRadius(btn, 5)
                EterniumUI._Internal.EterniumUI_Paint(function() btn.BackgroundColor3 = EterniumUI_Theme.Background; btn.TextColor3 = EterniumUI_Theme.Text end, holder)
                btn.MouseEnter:Connect(function() EterniumUI._Internal.EterniumUI_Animate(bst, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.BorderHover }):Play() end)
                btn.MouseLeave:Connect(function() EterniumUI._Internal.EterniumUI_Animate(bst, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.Border }):Play() end)
                btn.Activated:Connect(function()
                    if EterniumUI_Destroyed or not entry or entry.closed or entry.actionRunning then return end
                    entry.actionRunning = true
                    EterniumUI._Internal.EterniumUI_SafeUserCall(btnData.Callback)
                    destroyNotify("Action")
                end)
            end
        end

        local timer, timeoutTask, timerTween
        if d > 0 and not hasInput then
            timer = Instance.new("Frame")
            timer.Size = UDim2.new(1, -32, 0, 2)
            timer.Position = UDim2.new(0, 16, 1, -7)
            timer.BackgroundColor3 = styleColor()
            timer.BackgroundTransparency = 0.5
            timer.BorderSizePixel = 0
            timer.Parent = card
            EterniumUI._Internal.EterniumUI_AddRadius(timer, 1)
            EterniumUI._Internal.EterniumUI_Paint(function() timer.BackgroundColor3 = styleColor() end, holder)
        end
        entry = { holder = holder, card = card }
        entry.resize = function(width)
            if not holder.Parent then return end
            local metrics = measure(width)
            entry.height = metrics.height
            holder.Size = UDim2.fromOffset(width, metrics.height)
            card.Size = UDim2.fromOffset(width, metrics.height)
            tl.Size = UDim2.new(1, -72, 0, metrics.titleHeight)
            scroll.Position = UDim2.fromOffset(16, metrics.contentY)
            scroll.Size = UDim2.new(1, -32, 0, metrics.visibleHeight)
            scroll.CanvasSize = UDim2.fromOffset(0, metrics.contentHeight)
            scroll.ScrollBarThickness = metrics.contentHeight > metrics.visibleHeight and 3 or 0
            cl.Size = UDim2.new(1, -8, 0, metrics.contentHeight)
            local controlsY = metrics.contentY + metrics.visibleHeight + 8
            if inputBox then inputBox.Position = UDim2.fromOffset(16, controlsY) end
            if submit then submit.Position = UDim2.new(1, -88, 0, controlsY) end
            if btnRow then btnRow.Position = UDim2.fromOffset(16, controlsY) end
            if timer then timer.Visible = not (automaticDuration and metrics.contentHeight > metrics.visibleHeight) end
        end
        EterniumUI._Internal.EterniumUI_BindLocaleRefresh(holder, function()
            updateText()
            tl.Text, cl.Text = t, c
            if inputBox then inputBox.PlaceholderText = options.InputPlaceholder and EterniumUI._Internal.EterniumUI_NormalizeText(options.InputPlaceholder) or EterniumUI_Locale.InputPlaceholder end
            if submit then submit.Text = EterniumUI_Locale.Submit end
        end)
        entry.resize(EterniumUI_NOTIFY_WIDTH)
        table.insert(EterniumUI_Notify.Visible, entry)
        local closeRunning, closeComplete, closeNotified, closeReason = false, false, false, nil
        destroyNotify = function(reason)
            if closeComplete or closeRunning then return end
            closeRunning = true
            entry.closed = true
            closeReason = closeReason or reason or "Closed"
            local ok, err = pcall(function()
                if timeoutTask then pcall(task.cancel, timeoutTask); timeoutTask = nil end
                if timerTween then pcall(function() timerTween:Cancel() end); timerTween = nil end
                EterniumUI_ClearTextBindings(holder)
                for i, e in ipairs(EterniumUI_Notify.Visible) do
                    if e == entry then table.remove(EterniumUI_Notify.Visible, i); break end
                end
                if not closeNotified then
                    closeNotified = true
                    EterniumUI._Internal.EterniumUI_SafeUserCall(onClose, closeReason)
                end
                if holder.Parent then
                    if EterniumUI_Destroyed then
                        holder:Destroy()
                    else
                        EterniumUI._Internal.EterniumUI_Animate(holder, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Size = UDim2.fromOffset(0, entry.height) }):Play()
                        task.delay(0.22, function()
                            EterniumUI._Internal.EterniumUI_ClearPaintersFor(holder)
                            for i = #EterniumUI_TransSurf, 1, -1 do
                                local inst = EterniumUI_TransSurf[i]
                                if inst == holder or inst:IsDescendantOf(holder) then EterniumUI_TransFactors[inst] = nil; table.remove(EterniumUI_TransSurf, i) end
                            end
                            for i = #EterniumUI_StrokeSurf, 1, -1 do
                                if EterniumUI_StrokeSurf[i]:IsDescendantOf(holder) then table.remove(EterniumUI_StrokeSurf, i) end
                            end
                            holder:Destroy()
                            if not EterniumUI_Destroyed then EterniumUI_Notify.Flush() end
                        end)
                    end
                end
            end)
            closeRunning = false
            if not ok then error(err, 0) end
            closeComplete = true
        end
        entry.destroy = destroyNotify
        holder.Size = UDim2.fromOffset(0, entry.height)
        EterniumUI._Internal.EterniumUI_Animate(holder, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(EterniumUI_NOTIFY_WIDTH, entry.height) }):Play()
        if timer then
            timerTween = TweenService:Create(timer, TweenInfo.new(d, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })
            timerTween:Play()
        end
        if d > 0 and not hasInput then
            timeoutTask = task.delay(d, function()
                timeoutTask = nil
                if holder.Parent then
                    local metrics = measure()
                    if not automaticDuration or metrics.contentHeight <= metrics.visibleHeight then destroyNotify("Timeout") end
                end
            end)
        end
        EterniumUI._Internal.EterniumUI_SafeUserCall(onOpen)
    end

    table.insert(EterniumUI_Notify.Queue, { render = render, height = measure().height, measure = measure })
    EterniumUI_Notify.Flush()
end

function EterniumUI:CreateWindow(options)
    if EterniumUI_Destroyed then return nil, "Library was destroyed" end
    options = options or {}
    if type(options.ReducedMotion) == "boolean" then EterniumUI:SetReducedMotion(options.ReducedMotion) end
    local sidebarFont = options.SidebarFont
    if typeof(sidebarFont) ~= "EnumItem" or sidebarFont.EnumType ~= Enum.Font then sidebarFont = EterniumUI_Brand.FontSidebar end
    local sidebarTextSize = tonumber(options.SidebarTextSize)
    if not sidebarTextSize or sidebarTextSize ~= sidebarTextSize then sidebarTextSize = 14 end
    sidebarTextSize = math.clamp(sidebarTextSize, 12, 20)
    local sectionTextCase = type(options.SectionTextCase) == "string" and options.SectionTextCase:lower() or "original"
    local layoutOptions = type(options.Layout) == "table" and options.Layout or {}
    local EterniumUI_AllowTwoColumns = options.TwoColumns == true or layoutOptions.TwoColumns == true or tonumber(layoutOptions.Columns) == 2
    local EterniumUI_PagePadding = math.clamp(tonumber(layoutOptions.PagePadding) or 16, 8, 32)
    local EterniumUI_HeaderGap = math.max(4, math.floor(EterniumUI_PagePadding / 4))
    local EterniumUI_ColumnGap = math.clamp(tonumber(layoutOptions.ColumnGap) or 16, 6, 32)
    local EterniumUI_MinColumnWidth = math.clamp(tonumber(layoutOptions.MinColumnWidth) or 236, 180, 400)
    local EterniumUI_ColumnThreshold = EterniumUI_PagePadding * 2 + EterniumUI_ColumnGap + EterniumUI_MinColumnWidth * 2
    local searchEnabled = options.SearchEnabled ~= false and options.Search ~= false
    local EterniumUI_PreviousCount, EterniumUI_PreviousError = EterniumUI._Internal.EterniumUI_PrepareInstance(options.AllowMultiple == true)
    if EterniumUI_PreviousError then
        error("[Eternium UI] Cannot create a window while previous cleanup is incomplete: " .. EterniumUI_PreviousError .. ". Retry after restoring access, or rejoin the server if the previous execution is stuck.", 2)
    end
    local EterniumUI_Name = options.Name or "Eternium"
    local EterniumUI_SubTitle = options.SubTitle or ""
    if options.Theme then EterniumUI:SetTheme(options.Theme) end
    local EterniumUI_Size = options.Size or UDim2.fromOffset(760, 500)
    local EterniumUI_MinKey = options.MinimizeKey or Enum.KeyCode.Z
    local EterniumUI_MinMods = type(options.MinimizeModifiers) == "string" and options.MinimizeModifiers or ""
    local EterniumUI_MinMode = options.MinimizeMode or "fade"
    local EterniumUI_TransparencyStrength = math.clamp(tonumber(options.TransparencyStrength) or 0.4, 0, 1)
    local EterniumUI_ExpandedSidebarWidth = math.clamp(tonumber(options.SidebarWidth) or 178, 120, 300)
    local configId = options.ConfigId or game.PlaceId
    if options.ConfigId == nil and options.AllowMultiple == true then
        local base = tostring(game.PlaceId) .. "_" .. tostring(EterniumUI_Name):gsub("[^%w%-_]", "_")
        if #base > 100 then base = base:sub(1, 100) end
        local used = {}
        if EterniumUI_InstanceRegistry then
            for _, instance in ipairs(EterniumUI_InstanceRegistry) do
                if type(instance) == "table" and type(instance._Windows) == "table" then
                    for _, window in ipairs(instance._Windows) do if window.ConfigId then used[window.ConfigId] = true end end
                end
            end
        end
        configId = base
        local suffix = 2
        while used[tostring(configId)] do configId = base .. "_" .. suffix; suffix = suffix + 1 end
    end
    local EterniumUI_ConfigId = tostring(configId):gsub("[^%w%-%_ ]", "_")
    if EterniumUI_ConfigId == "" or EterniumUI_ConfigId:match("^%s*$") then EterniumUI_ConfigId = "global" end
    if options.AllowMultiple == true and options.ConfigId ~= nil and EterniumUI_InstanceRegistry then
        local duplicate = false
        for _, instance in ipairs(EterniumUI_InstanceRegistry) do
            if type(instance) == "table" and type(instance._Windows) == "table" then
                for _, window in ipairs(instance._Windows) do
                    if window.ConfigId == EterniumUI_ConfigId then duplicate = true; break end
                end
            end
            if duplicate then break end
        end

    end
    local EterniumUI_KeyFile = EterniumUI._Internal.EterniumUI_KeyFilePath(EterniumUI_ConfigId)
    local EterniumUI_KeyDuration = options.KeyDuration or 86400
    EterniumUI_GlobalTransparency = EterniumUI._Internal.EterniumUI_Clamp(options.Transparency or 0, 0, 0.9)
    local EterniumUI_AutoLoad = options.AutoLoad ~= false
    if options.NotifyPosition then
        EterniumUI_Notify.Position = options.NotifyPosition
        EterniumUI_Notify.UpdatePosition()
    end
    EterniumUI._Internal.EterniumUI_LoadLogo(options)

    if options.Discord and options.Discord.Enabled then
        local resolved = false
        local prompt = EterniumUI_Startup.ShowDiscordPrompt(options.Discord.Invite, function() resolved = true end)
        local start = tick()
        while not resolved and not EterniumUI_Destroyed and tick() - start < 30 do task.wait(0.1) end
        if prompt and prompt.Parent then EterniumUI._Internal.EterniumUI_CloseTransientGui(prompt) end
        if EterniumUI_Destroyed then return nil, "Library was destroyed" end
    end
    if options.KeySystem and options.KeySystem.Enabled then
        local keyOptions = { Title = options.KeySystem.Title, Subtitle = options.KeySystem.Subtitle, Note = options.KeySystem.Note, FileName = EterniumUI_KeyFile, Duration = EterniumUI_KeyDuration }
        local savedKey = EterniumUI._Internal.EterniumUI_LoadKey(EterniumUI_KeyFile)
        if EterniumUI_Destroyed then return nil, "Library was destroyed" end
        local savedKeyValid = savedKey and EterniumUI_Startup.ValidateCachedKey(savedKey, options.KeySystem.validator)
        if EterniumUI_Destroyed then return nil, "Library was destroyed" end
        if not savedKeyValid then
            local resolved, success = false, false
            local prompt = EterniumUI_Startup.ShowKeyScreen(keyOptions, options.KeySystem.validator, function(s) success = s; resolved = true end)
            local start = tick()
            while not resolved and not EterniumUI_Destroyed and tick() - start < 30 do task.wait(0.1) end
            if prompt and prompt.Parent then EterniumUI._Internal.EterniumUI_CloseTransientGui(prompt) end
            if EterniumUI_Destroyed then return nil, "Library was destroyed" end
            if not success then
                EterniumUI:Notify({ Title = "Eternium UI", _ContentKey = "AccessDenied", Style = "Error", Duration = 3 })
                return nil
            end
        end
    end

    local EterniumUI_Window = {}
    EterniumUI_Window.Minimized = false
    EterniumUI_Window.ConfigData = {}
    EterniumUI_Window.Elements = {}
    EterniumUI_Window.CurrentConfig = "default"
    EterniumUI_Window._pendingConfigSync = nil
    EterniumUI_Window.MinimizeMode = EterniumUI_MinMode
    EterniumUI_Window.UIScale = tonumber(options.UIScale) or 1
    if EterniumUI_Window.UIScale ~= EterniumUI_Window.UIScale then EterniumUI_Window.UIScale = 1 end
    EterniumUI_Window.UIScale = math.clamp(EterniumUI_Window.UIScale, 0.8, 1.2)
    EterniumUI_Window.ConfigId = EterniumUI_ConfigId
    EterniumUI_Window.AutoSave = true
    EterniumUI_Window._pendingSaves = {}
    EterniumUI_Window._pendingColorUpdates = {}
    EterniumUI_Window._configRevision = 0
    EterniumUI_Window._elementFlags = {}
    EterniumUI_Window._applying = false
    EterniumUI_Window._hasLoadedConfig = false
    table.insert(EterniumUI_Windows, EterniumUI_Window)
    EterniumUI_CurrentWindow = EterniumUI_Window

    function EterniumUI_Window:SetAccent(color)
        if EterniumUI_Destroyed then return false, "Window was destroyed" end
        return EterniumUI._Internal.EterniumUI_SetAccentColor(color)
    end

    function EterniumUI_Window:SetReducedMotion(enabled)
        return EterniumUI:SetReducedMotion(enabled)
    end

    function EterniumUI_Window:GetReducedMotion() return EterniumUI_ReducedMotion end

    function EterniumUI_Window:SetMinimizeMode(mode)
        if mode ~= "fade" and mode ~= "shrink" then return false end
        if mode == self.MinimizeMode then return true end
        local wasMinimized = self.Minimized
        if wasMinimized and self.SetMinimized then self:SetMinimized(false) end
        if self.MinimizeMode == "shrink" and self._finishShrink then self._finishShrink() end
        self.MinimizeMode = mode
        if self._minimizeModeDropdown then self._minimizeModeDropdown:Set(mode == "shrink" and "Shrink" or "Fade", true) end
        if wasMinimized and self.SetMinimized then self:SetMinimized(true) end
        return true
    end

    local function EterniumUI_SyncConfigDropdown(name)
        EterniumUI_Window._selectedConfig = name
        if not EterniumUI_Window._configDropdown then
            EterniumUI_Window._pendingConfigSync = name
            return
        end
        local currentValues = {}
        local getter = EterniumUI_Window._configDropdown.getValues
        if getter then
            for _, v in ipairs(getter()) do table.insert(currentValues, v) end
        end
        local found = false
        for _, v in ipairs(currentValues) do if v == name then found = true break end end
        if not found then
            table.insert(currentValues, name)
            EterniumUI_Window._configDropdown:SetValues(currentValues)
        end
        EterniumUI_Window._configDropdown:Set(name, true)
    end

    local function EterniumUI_ApplyElementData(el, data)
        if type(data) ~= "table" or data.type ~= el.Type then

            return false
        end
        local value = data.value
        local ok, err = pcall(function()
            if el.Type == "color" then
                if type(value) ~= "table" or type(value[1]) ~= "number" or type(value[2]) ~= "number" or type(value[3]) ~= "number" then error("invalid color") end
                el:Set(Color3.fromRGB(value[1], value[2], value[3]), false)
            elseif el.Type == "keybind" then
                el.Mods = type(data.mods) == "string" and data.mods or ""
                local key = type(value) == "string" and Enum.KeyCode[value] or nil
                el:Set(key, false)
                if el.Id == "_minimize_key" and key then EterniumUI_MinKey = key end
            elseif el.Type == "multi" or el.Type == "range" then
                if type(value) ~= "table" then error("expected an array") end
                el:Set(EterniumUI._Internal.EterniumUI_Copy(value), false)
            elseif el.Type == "toggle" then
                if type(value) ~= "boolean" then error("expected a boolean") end
                el:Set(value, false)
            elseif el.Type == "slider" then
                if type(value) ~= "number" then error("expected a number") end
                el:Set(value, false, true)
            elseif el.Type == "input" or el.Type == "textarea" then
                if type(value) ~= "string" then error("expected text") end
                el:Set(value, false)
            else
                el:Set(value, false)
            end
        end)

        return ok
    end

    function EterniumUI_Window:_RegisterElement(el)
        if not el.Flag then return end
        if type(el.Flag) ~= "string" or el.Flag == "" then error("[Eternium UI] Flag must be a non-empty string", 2) end
        if el.Flag == "_meta" then error("[Eternium UI] Flag _meta is reserved", 2) end
        if self._elementFlags[el.Flag] then error("[Eternium UI] Duplicate Flag: " .. el.Flag, 2) end
        self._elementFlags[el.Flag] = el
        table.insert(self.Elements, el)
        if self._hasLoadedConfig and self.ConfigData[el.Id] then
            local wasApplying = self._applying
            self._applying = true
            EterniumUI_ApplyElementData(el, self.ConfigData[el.Id])
            self._applying = wasApplying
        end
    end

    local function EterniumUI_ApplyConfigData(data, isAutoLoad)
        if type(data) ~= "table" then return false end
        EterniumUI._Internal.EterniumUI_UpgradeMinimizeKey(data)
        local ignored = 0
        if not isAutoLoad then
            for key in pairs(data) do
                if key ~= "_meta" and not EterniumUI_Window._elementFlags[key] then ignored = ignored + 1 end
            end
        end
        if type(data._meta) == "table" then
            local meta = data._meta
            if type(meta.theme) == "string" then EterniumUI._Internal.EterniumUI_ApplyThemeAndRepaint(meta.theme) end
            if meta.accentMode == "theme" then
                local theme = EterniumUI_Themes[EterniumUI_CurrentThemeName] or EterniumUI_Themes.Default
                EterniumUI._Internal.EterniumUI_SetAccentColor(theme.Accent, true)
            elseif type(meta.accent) == "table" then
                local r, g, b = tonumber(meta.accent[1]), tonumber(meta.accent[2]), tonumber(meta.accent[3])
                if r and g and b and r == r and g == g and b == b then
                    local legacyDefault = meta.accentMode == nil and type(meta.theme) == "string" and EterniumUI_CurrentThemeName == "Default" and (
                        (r == 255 and g == 139 and b == 64) or
                        (r == 247 and g == 147 and b == 82) or
                        (r == 235 and g == 235 and b == 237)
                    )
                    if legacyDefault then
                        local key, index = "legacyAccent", 1
                        while meta[key] ~= nil do
                            index = index + 1
                            key = "legacyAccent" .. tostring(index)
                        end
                        meta[key] = EterniumUI._Internal.EterniumUI_Copy(meta.accent)
                    else
                        local color = Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
                        local theme = EterniumUI_Themes[EterniumUI_CurrentThemeName]
                        local useThemeAccent = meta.accentMode == nil and type(meta.theme) == "string" and theme and EterniumUI._Internal.EterniumUI_ColorsEqual(color, theme.Accent)
                        EterniumUI._Internal.EterniumUI_SetAccentColor(color, useThemeAccent)
                    end
                end
            end
            if type(meta.transparency) == "number" then EterniumUI_Window:SetTransparency(meta.transparency) end
            if type(meta.autoSave) == "boolean" then
                EterniumUI_Window.AutoSave = meta.autoSave
            else
                EterniumUI_Window.AutoSave = true
            end
            if EterniumUI_Window._autoSaveToggle then EterniumUI_Window._autoSaveToggle:Set(EterniumUI_Window.AutoSave, true) end
            if type(meta.uiScale) == "number" then EterniumUI_Window:SetScale(meta.uiScale) end
            if type(meta.reducedMotion) == "boolean" then EterniumUI_Window:SetReducedMotion(meta.reducedMotion) end
            if type(meta.searchScope) == "string" and EterniumUI_Window.SetSearchScope then EterniumUI_Window:SetSearchScope(meta.searchScope, true) end
            if meta.minimizeMode == "fade" or meta.minimizeMode == "shrink" then EterniumUI_Window:SetMinimizeMode(meta.minimizeMode) end
            if type(meta.windowSize) == "table" and EterniumUI_Window.Frame then
                local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
                local scale = EterniumUI_Window.Frame:GetAttribute("EterniumUI_Scale") or 1
                local margin = EterniumUI._Internal.EterniumUI_AutoViewportScale(usable) < 1 and EterniumUI._Internal.EterniumUI_ViewportMargin(usable, EterniumUI_Window.Frame) or 8
                local maxW, maxH = math.max(1, (usable.X - margin) / scale), math.max(1, (usable.Y - margin) / scale)
                local autoScale = EterniumUI_Window._layoutAutoScale or 1
                local widthFactor = meta.windowSizeVersion ~= 2 and autoScale < 1 and 0.95 or 1
                local savedW, savedH = tonumber(meta.windowSize[1]) or 660, tonumber(meta.windowSize[2]) or 470
                if savedW ~= savedW or math.abs(savedW) == math.huge then savedW = 660 end
                if savedH ~= savedH or math.abs(savedH) == math.huge then savedH = 470 end
                local minW, minH = EterniumUI._Internal.EterniumUI_ResponsiveMinimum(EterniumUI_MIN_SIZE.X, maxW), EterniumUI._Internal.EterniumUI_ResponsiveMinimum(EterniumUI_MIN_SIZE.Y, maxH)
                local wantedW = math.max(minW, math.min(32768, savedW * widthFactor / autoScale))
                local wantedH = math.max(minH, math.min(32768, savedH / autoScale))
                local w, h = math.min(wantedW, maxW), math.min(wantedH, maxH)
                EterniumUI_Window.Frame:SetAttribute("EterniumUI_UserResized", true)
                EterniumUI_Window.Frame:SetAttribute("EterniumUI_DesiredWidth", wantedW)
                EterniumUI_Window.Frame:SetAttribute("EterniumUI_DesiredHeight", wantedH)
                if EterniumUI_Window._applyWindowSize then
                    EterniumUI_Window._applyWindowSize(w, h)
                else
                    EterniumUI_Window.Frame.Size = UDim2.fromOffset(w, h)
                end
            end
            if type(meta.windowPosition) == "table" and EterniumUI_Window.Frame then
                local savedX = tonumber(meta.windowPosition.x or meta.windowPosition[1])
                local savedY = tonumber(meta.windowPosition.y or meta.windowPosition[2])
                if savedX and savedY and savedX == savedX and savedY == savedY
                    and math.abs(savedX) ~= math.huge and math.abs(savedY) ~= math.huge then
                    local restoreWindow = EterniumUI_Window
                    restoreWindow._positionRestoreGeneration = (restoreWindow._positionRestoreGeneration or 0) + 1
                    local generation = restoreWindow._positionRestoreGeneration
                    restoreWindow._restoringWindowPosition = true
                    task.spawn(function()
                        task.wait(0.1)
                        local frame = restoreWindow.Frame
                        local gui = EterniumUI_Gui
                        if generation == restoreWindow._positionRestoreGeneration
                            and not EterniumUI_Destroyed and frame and frame.Parent and gui then
                            local guiOrigin = gui.AbsolutePosition
                            local guiSize = gui.AbsoluteSize
                            if guiSize.X > 1 and guiSize.Y > 1 then
                                local x = math.clamp(savedX, 0, 1)
                                local y = math.clamp(savedY, 0, 1)
                                local desiredTopLeft = Vector2.new(
                                    guiOrigin.X + guiSize.X * x - frame.AbsoluteSize.X * frame.AnchorPoint.X,
                                    guiOrigin.Y + guiSize.Y * y - frame.AbsoluteSize.Y * frame.AnchorPoint.Y
                                )
                                local delta = desiredTopLeft - frame.AbsolutePosition
                                local position = frame.Position
                                frame.Position = UDim2.new(
                                    position.X.Scale, position.X.Offset + delta.X,
                                    position.Y.Scale, position.Y.Offset + delta.Y
                                )
                                EterniumUI._Internal.EterniumUI_ClampToViewport(frame)
                            end
                        end
                        task.wait(0.2)
                        if generation == restoreWindow._positionRestoreGeneration then
                            restoreWindow._restoringWindowPosition = false
                        end
                    end)
                end
            end
        end
        if EterniumUI_Window._themeDropdown then EterniumUI_Window._themeDropdown:Set(EterniumUI_CurrentThemeName, true) end
        if EterniumUI_Window._transparencySlider then EterniumUI_Window._transparencySlider:Set(EterniumUI_GlobalTransparency * 100, true) end
        if EterniumUI_Window._minimizeModeDropdown then EterniumUI_Window._minimizeModeDropdown:Set(EterniumUI_Window.MinimizeMode == "shrink" and "Shrink" or "Fade", true) end
        if type(data._minimize_key) == "table" and type(data._minimize_key.value) == "string" then
            if data._minimize_key.value == "RightShift" or data._minimize_key.value == "RightControl" then
                data._minimize_key.value = "Z"
                data._minimize_key.mods = ""
            end
            local key = Enum.KeyCode[data._minimize_key.value]
            if key then EterniumUI_MinKey = key; EterniumUI_MinMods = type(data._minimize_key.mods) == "string" and data._minimize_key.mods or "" end
        end
        for _, el in ipairs(EterniumUI_Window.Elements) do
            if data[el.Id] then EterniumUI_ApplyElementData(el, data[el.Id]) end
        end
        if ignored > 0 and not isAutoLoad then
            task.defer(function()
                if not EterniumUI_Destroyed then EterniumUI:Notify({ Title = "Config", _ContentKey = "ConfigUnregistered", _ContentArgs = { ignored }, Style = "Warning", Duration = 3 }) end
            end)
        end
        return true
    end

    local function EterniumUI_BuildWindow()
        local frame = Instance.new("CanvasGroup")
        frame.Name = "Window"
        frame.Size = UDim2.fromOffset(EterniumUI_Size.X.Offset * 0.96, EterniumUI_Size.Y.Offset * 0.96)
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = UDim2.new(0.5, 0, 0.5, 0)
        frame.BackgroundColor3 = EterniumUI_Theme.Background
        frame.BorderSizePixel = 0
        frame.ClipsDescendants = true
        frame.GroupTransparency = 0
        frame:SetAttribute("EterniumUI_ViewportPadding", math.max(0, tonumber(options.ViewportPadding) or 0))
        frame:SetAttribute("EterniumUI_UserScale", EterniumUI_Window.UIScale)
        frame:SetAttribute("EterniumUI_FadeFactor", 1)
        frame.Parent = EterniumUI_Gui
        local canvasManager = EterniumUI_Canvas.CreateManager(frame, EterniumUI_Window)
        if EterniumUI_PreviousCount > 0 then
            local offset = math.min(EterniumUI_PreviousCount, 5) * 24
            frame.Position = UDim2.new(0.5, offset, 0.5, offset)
            frame:SetAttribute("EterniumUI_Moved", true)
        end
        frame.BackgroundTransparency = 1
        EterniumUI._Internal.EterniumUI_AddStroke(frame, EterniumUI_Theme.Border)
        EterniumUI._Internal.EterniumUI_AddRadius(frame, "Window")
        EterniumUI._Internal.EterniumUI_Paint(function() frame.BackgroundColor3 = EterniumUI_Theme.Background end)

        local titleSurface = Instance.new("Frame")
        titleSurface.Name = "EterniumUI_TitleSurface"
        titleSurface.Size = UDim2.new(1, 0, 0, EterniumUI_TITLEBAR_HEIGHT)
        titleSurface.BorderSizePixel = 0
        titleSurface.Parent = frame
        local contentSurface = Instance.new("Frame")
        contentSurface.Name = "EterniumUI_ContentSurface"
        contentSurface.Position = UDim2.fromOffset(0, EterniumUI_TITLEBAR_HEIGHT)
        contentSurface.Size = UDim2.new(1, 0, 1, -EterniumUI_TITLEBAR_HEIGHT)
        contentSurface.BorderSizePixel = 0
        contentSurface.Parent = frame
        local windowGradient = Instance.new("UIGradient")
        windowGradient.Name = "EterniumUI_WindowGlassGradient"
        windowGradient.Rotation = 90
        windowGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.96, 0.96, 0.96))
        windowGradient.Parent = contentSurface
        local function paintWindowGlass()
            local transparency = math.clamp(EterniumUI_GlobalTransparency * EterniumUI_TransparencyStrength, 0, 0.9)
            titleSurface.BackgroundColor3 = EterniumUI_Theme.Background:Lerp(EterniumUI_Theme.Card, 0.65)
            contentSurface.BackgroundColor3 = EterniumUI_Theme.Background:Lerp(EterniumUI_Theme.Text, 0.035)
            titleSurface.BackgroundTransparency = transparency
            contentSurface.BackgroundTransparency = transparency
            if frame:GetAttribute("EterniumUI_ShrinkBusy") then frame.BackgroundTransparency = transparency end
        end
        paintWindowGlass()
        EterniumUI._Internal.EterniumUI_Paint(paintWindowGlass, frame)

        local EterniumUI_BaseSize = Vector2.new(EterniumUI_Size.X.Offset > 0 and EterniumUI_Size.X.Offset or 760, EterniumUI_Size.Y.Offset > 0 and EterniumUI_Size.Y.Offset or 500)
        local windowInteraction = {}
        local updateResponsiveLayout
        local fab
        local clampQueued = false
        local function onViewportChanged()
            if not frame.Parent then return end
            if windowInteraction.cancel then windowInteraction.cancel() end
            local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
            local autoScale = EterniumUI._Internal.EterniumUI_AutoViewportScale(usable)
            EterniumUI_Window._layoutAutoScale = autoScale
            if EterniumUI_Window.Minimized and EterniumUI_Window.MinimizeMode == "shrink" and EterniumUI_Window._resizeShrinkForViewport then
                local scale = EterniumUI_Window.UIScale * autoScale
                frame:SetAttribute("EterniumUI_Scale", scale)
                local scaler = frame:FindFirstChild("EterniumUI_WindowScale")
                if scaler then scaler.Scale = scale end
                EterniumUI_Window._resizeShrinkForViewport()
            else
                if not EterniumUI_Window.Minimized and EterniumUI_Window._finishShrink then EterniumUI_Window._finishShrink() end
                EterniumUI._Internal.EterniumUI_ApplyResponsiveScale(frame, EterniumUI_BaseSize)
            end
            EterniumUI_Notify.UpdatePosition()
            local previous = EterniumUI_Window._compact
            EterniumUI_Window._mobile = EterniumUI._Internal.EterniumUI_MobileViewport(usable)
            local scale = tonumber(frame:GetAttribute("EterniumUI_Scale")) or EterniumUI_Window.UIScale
            EterniumUI_Window._compact = usable.X / scale < 700 or frame.Size.X.Offset < 560
            if updateResponsiveLayout then
                if previous ~= nil and not previous and EterniumUI_Window._compact and EterniumUI_Window._sidebarOpen and EterniumUI_Window.SetSidebarCollapsed then
                    EterniumUI_Window:SetSidebarCollapsed(true, true)
                end
                updateResponsiveLayout()
            end
            if EterniumUI_DropdownCurrent and EterniumUI_DropdownCurrent.windowFrame == frame then EterniumUI._Internal.EterniumUI_CloseDropdown() end
            local clampWindow = frame:GetAttribute("EterniumUI_Moved") or (EterniumUI_Window.Minimized and EterniumUI_Window.MinimizeMode == "shrink")
            if (clampWindow or fab) and not clampQueued then
                clampQueued = true
                task.defer(function()
                    clampQueued = false
                    if frame.Parent and (frame:GetAttribute("EterniumUI_Moved") or (EterniumUI_Window.Minimized and EterniumUI_Window.MinimizeMode == "shrink")) then EterniumUI._Internal.EterniumUI_ClampToViewport(frame) end
                    if fab and fab.Parent then EterniumUI._Internal.EterniumUI_ClampToViewport(fab) end
                end)
            end
        end
        local viewportQueued = false
        local function queueViewportChanged()
            if viewportQueued then return end
            viewportQueued = true
            task.defer(function()
                if not viewportQueued then return end
                viewportQueued = false
                onViewportChanged()
            end)
        end
        function EterniumUI_Window:SetScale(value)
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            local scale = tonumber(value)
            if not scale or scale ~= scale then return false, "Expected a number" end
            self.UIScale = math.clamp(scale, 0.8, 1.2)
            frame:SetAttribute("EterniumUI_UserScale", self.UIScale)
            if self._cancelScaleTween then self._cancelScaleTween() end
            viewportQueued = false
            onViewportChanged()
            if self._scaleSlider then self._scaleSlider:Set(self.UIScale * 100, true) end
            return true
        end

        function EterniumUI_Window:GetScale() return self.UIScale end

        EterniumUI_Window._responsiveItems = {}
        onViewportChanged()
        local cameraConnection
        local function bindCamera()
            if cameraConnection then
                if cameraConnection.Connected then cameraConnection:Disconnect() end
                EterniumUI_ScaleConns[cameraConnection] = nil
                cameraConnection = nil
            end
            pcall(function()
                cameraConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(queueViewportChanged)
                EterniumUI_ScaleConns[cameraConnection] = true
            end)
        end
        bindCamera()
        pcall(function()
            local conn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() bindCamera(); queueViewportChanged() end)
            EterniumUI_ScaleConns[conn] = true
        end)
        pcall(function()
            local conn = EterniumUI_Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(queueViewportChanged)
            EterniumUI_ScaleConns[conn] = true
        end)
        pcall(function()
            local conn = EterniumUI_Gui:GetPropertyChangedSignal("AbsolutePosition"):Connect(queueViewportChanged)
            EterniumUI_ScaleConns[conn] = true
        end)
        frame.GroupTransparency = 1
        EterniumUI._Internal.EterniumUI_Animate(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 0 }):Play()

        local titlebar = Instance.new("Frame")
        titlebar.Size = UDim2.new(1, 0, 0, EterniumUI_TITLEBAR_HEIGHT)
        titlebar.BackgroundTransparency = 1
        titlebar.BorderSizePixel = 0
        titlebar.Parent = frame

        local tline = Instance.new("Frame")
        tline.Name = "EterniumUI_TitleDivider"
        tline.Size = UDim2.new(1, 0, 0, 1)
        tline.Position = UDim2.new(0, 0, 1, -1)
        tline.BackgroundColor3 = EterniumUI_Theme.Border
        tline.BorderSizePixel = 0
        tline.Parent = titlebar
        EterniumUI._Internal.EterniumUI_RegTrans(tline, 1)
        EterniumUI._Internal.EterniumUI_Paint(function() tline.BackgroundColor3 = EterniumUI_Theme.Border end)

        local tholder = Instance.new("Frame")
        tholder.BackgroundTransparency = 1
        tholder.ClipsDescendants = true
        tholder.Position = UDim2.fromOffset(16, 0)
        tholder.Size = UDim2.new(0.4, -16, 1, 0)
        tholder.Parent = titlebar

        local tlabel = Instance.new("TextLabel")
        tlabel.BackgroundTransparency = 1
        tlabel.Position = UDim2.fromOffset(0, 7)
        tlabel.Size = UDim2.new(1, 0, 0, 20)
        tlabel.Text = EterniumUI._Internal.EterniumUI_NormalizeText(EterniumUI_Name)
        tlabel.Font = EterniumUI_Brand.FontMedium
        tlabel.TextSize = 15
        tlabel.TextColor3 = EterniumUI_Theme.Text
        tlabel.TextXAlignment = Enum.TextXAlignment.Left
        tlabel.TextTruncate = Enum.TextTruncate.AtEnd
        tlabel.Parent = tholder
        EterniumUI._Internal.EterniumUI_BindText(tlabel, "Text", EterniumUI_Name, frame)
        EterniumUI._Internal.EterniumUI_Paint(function() tlabel.TextColor3 = EterniumUI_Theme.Text end, tlabel)

        local slabel = Instance.new("TextLabel")
        slabel.Name = "EterniumUI_TitleSubtitle"
        slabel.Position = UDim2.fromOffset(16, 29)
        slabel.Size = UDim2.new(0.4, -16, 0, 15)
        slabel.BackgroundTransparency = 1
        slabel.Text = EterniumUI._Internal.EterniumUI_NormalizeText(EterniumUI_SubTitle)
        slabel.Font = EterniumUI_Brand.FontBody
        slabel.TextSize = 12
        slabel.TextColor3 = EterniumUI_Theme.TextDim
        slabel.TextXAlignment = Enum.TextXAlignment.Left
        slabel.TextTruncate = Enum.TextTruncate.AtEnd
        slabel.Parent = titlebar
        EterniumUI._Internal.EterniumUI_BindText(slabel, "Text", EterniumUI_SubTitle, frame)
        EterniumUI._Internal.EterniumUI_Paint(function() slabel.TextColor3 = EterniumUI_Theme.TextDim end, slabel)

        local titleVersion = Instance.new("TextLabel")
        titleVersion.Name = "EterniumUI_TitleVersion"
        titleVersion.Position = UDim2.new(1, -140, 0.5, -10)
        titleVersion.Size = UDim2.fromOffset(52, 20)
        titleVersion.BackgroundTransparency = 1
        titleVersion.BorderSizePixel = 0
        titleVersion.Text = "v" .. EterniumUI.Version
        titleVersion.Font = EterniumUI_Brand.FontMono
        titleVersion.TextSize = 10
        titleVersion.TextColor3 = EterniumUI_Theme.TextDim
        titleVersion.Parent = titlebar
        EterniumUI._Internal.EterniumUI_Paint(function() titleVersion.TextColor3 = EterniumUI_Theme.TextDim end, titleVersion)
        local mobileTabTitle = Instance.new("TextLabel")
        mobileTabTitle.Name = "EterniumUI_CompactTabTitle"
        mobileTabTitle.BackgroundTransparency = 1
        mobileTabTitle.Text = ""
        mobileTabTitle.Font = EterniumUI_Brand.Font
        mobileTabTitle.TextSize = 15
        mobileTabTitle.TextColor3 = EterniumUI_Theme.Text
        mobileTabTitle.TextXAlignment = Enum.TextXAlignment.Left
        mobileTabTitle.TextTruncate = Enum.TextTruncate.AtEnd
        mobileTabTitle.Active = false
        mobileTabTitle.Visible = false
        mobileTabTitle.Parent = titlebar

        local mobileTitleDivider = Instance.new("Frame")
        mobileTitleDivider.Name = "EterniumUI_CompactTitleDivider"
        mobileTitleDivider.Size = UDim2.fromOffset(1, 20)
        mobileTitleDivider.BackgroundColor3 = EterniumUI_Theme.Border
        mobileTitleDivider.BorderSizePixel = 0
        mobileTitleDivider.Active = false
        mobileTitleDivider.Visible = false
        mobileTitleDivider.Parent = titlebar
        EterniumUI._Internal.EterniumUI_RegTrans(mobileTitleDivider, 1)
        EterniumUI._Internal.EterniumUI_Paint(function()
            mobileTabTitle.TextColor3 = EterniumUI_Theme.Text
            mobileTitleDivider.BackgroundColor3 = EterniumUI_Theme.Border
        end, titlebar)

        local function updateTitleVersion()
            local width = math.max(1, frame.Size.X.Offset)
            local shrinking = EterniumUI_Window.Minimized and EterniumUI_Window.MinimizeMode == "shrink"
            local controlsWidth = searchEnabled and 130 or 86
            local showVersion = width >= 420 and not shrinking
            local right = math.max(16, width - controlsWidth - (showVersion and 64 or 0))
            local available = math.max(0, right - 16)
            local showSubtitle = width >= 220 and EterniumUI._Internal.EterniumUI_NormalizeText(EterniumUI_SubTitle) ~= "" and not shrinking
            tholder.Position = UDim2.fromOffset(16, 0)
            tholder.Size = UDim2.fromOffset(available, EterniumUI_TITLEBAR_HEIGHT)
            tlabel.Position = UDim2.fromOffset(0, showSubtitle and 7 or 0)
            tlabel.Size = showSubtitle and UDim2.new(1, 0, 0, 20) or UDim2.fromScale(1, 1)
            slabel.Position = UDim2.fromOffset(16, 29)
            slabel.Size = UDim2.fromOffset(available, 15)
            slabel.Visible = showSubtitle
            titleVersion.AnchorPoint = Vector2.new(1, 0.5)
            titleVersion.Position = UDim2.new(1, -(controlsWidth + 8), 0.5, 0)
            titleVersion.Size = UDim2.fromOffset(52, 18)
            titleVersion.TextXAlignment = Enum.TextXAlignment.Right
            titleVersion.Visible = showVersion
            mobileTitleDivider.Visible = false
            mobileTabTitle.Visible = false
        end
        EterniumUI._Internal.EterniumUI_BindLocaleRefresh(slabel, updateTitleVersion)
        updateTitleVersion()

        local exitbtn = Instance.new("TextButton")
        exitbtn.Name = "EterniumUI_ExitButton"
        local titleControlSize = 30
        exitbtn.Size = UDim2.fromOffset(titleControlSize, titleControlSize)
        exitbtn.Position = UDim2.new(1, -40, 0.5, -15)
        exitbtn.BackgroundColor3 = EterniumUI_Theme.CardHover
        exitbtn.BackgroundTransparency = 1
        exitbtn.Text = ""
        exitbtn.AutoButtonColor = false
        exitbtn.Parent = titlebar
        EterniumUI._Internal.EterniumUI_CreateButtonIcon(exitbtn, "x", 16, EterniumUI_Theme.TextDim)
        EterniumUI._Internal.EterniumUI_AddRadius(exitbtn, 6)
        local exitHovered = false
        EterniumUI._Internal.EterniumUI_Paint(function()
            exitbtn.BackgroundColor3 = EterniumUI_Theme.CardHover
            EterniumUI._Internal.EterniumUI_SetButtonIconColor(exitbtn, exitHovered and EterniumUI_Theme.Error or EterniumUI_Theme.TextDim)
        end, exitbtn)

        local minbtn = Instance.new("TextButton")
        minbtn.Name = "EterniumUI_MinimizeButton"
        minbtn.Size = UDim2.fromOffset(titleControlSize, titleControlSize)
        minbtn.Position = UDim2.new(1, -76, 0.5, -15)
        minbtn.BackgroundColor3 = EterniumUI_Theme.CardHover
        minbtn.BackgroundTransparency = 1
        minbtn.Text = ""
        minbtn.AutoButtonColor = false
        minbtn.Parent = titlebar
        EterniumUI._Internal.EterniumUI_AddRadius(minbtn, 6)
        local minicon = Instance.new("Frame")
        minicon.Name = "EterniumUI_MinimizeGlyph"
        minicon.Size = UDim2.fromOffset(16, 2)
        minicon.AnchorPoint = Vector2.new(0.5, 0.5)
        minicon.Position = UDim2.fromScale(0.5, 0.5)
        minicon.BackgroundColor3 = EterniumUI_Theme.TextDim
        minicon.BorderSizePixel = 0
        minicon.Active = false
        minicon.Parent = minbtn
        EterniumUI._Internal.EterniumUI_AddRadius(minicon, 1)
        local minHovered, minIconTween = false, nil
        EterniumUI._Internal.EterniumUI_Paint(function()
            if minIconTween then pcall(function() minIconTween:Cancel() end); minIconTween = nil end
            minbtn.BackgroundColor3 = EterniumUI_Theme.CardHover
            minicon.BackgroundColor3 = minHovered and EterniumUI_Theme.Text or EterniumUI_Theme.TextDim
        end, minbtn)

        local function EterniumUI_DockMuted()
            return EterniumUI_Theme.TextDim:Lerp(EterniumUI_Theme.Text, math.clamp(0.36 + EterniumUI_GlobalTransparency * 0.28, 0, 1))
        end
        local function EterniumUI_DockActiveColor()
            return EterniumUI_Theme.CardHover:Lerp(EterniumUI_Theme.Accent, 0.12)
        end
        local function EterniumUI_DockActiveTransparency()
            return math.clamp(0.20 + EterniumUI_GlobalTransparency * 0.35, 0, 0.9)
        end
        local sidebar = Instance.new("Frame")
        sidebar.Name = "EterniumUI_Dock"
        sidebar.AnchorPoint = Vector2.new(0.5, 1)
        sidebar.Position = UDim2.fromScale(0.5, 1)
        sidebar.Size = UDim2.fromOffset(560, 76)
        sidebar.BackgroundTransparency = 1
        sidebar.BorderSizePixel = 0
        sidebar.ClipsDescendants = false
        sidebar.ZIndex = 20
        sidebar.Parent = frame

        local glass = Instance.new("Frame")
        glass.Name = "EterniumUI_DockGlass"
        glass.Size = UDim2.fromScale(1, 1)
        glass.BackgroundColor3 = EterniumUI_Theme.Card
        glass.BorderSizePixel = 0
        glass.ZIndex = 20
        glass.Parent = sidebar
        local paintGlass
        do
            EterniumUI._Internal.EterniumUI_AddRadius(glass, 12)
            local glassGradient = Instance.new("UIGradient")
            glassGradient.Name = "EterniumUI_DockGlassGradient"
            glassGradient.Rotation = 90
            glassGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.9, 0.9, 0.9))
            glassGradient.Parent = glass
            local glassStroke = Instance.new("UIStroke")
            glassStroke.Thickness = 1
            glassStroke.Parent = glass
            paintGlass = function()
                glass.BackgroundColor3 = EterniumUI_Theme.Card:Lerp(EterniumUI_Theme.Text, 0.10)
                glass.BackgroundTransparency = math.clamp(0.14 + EterniumUI_GlobalTransparency * 0.36, 0, 0.9)
                glassStroke.Color = EterniumUI_Theme.Text:Lerp(EterniumUI_Theme.Border, 0.55)
                glassStroke.Transparency = math.clamp(0.72 + EterniumUI_GlobalTransparency * 0.1, 0, 1)
            end
        end
        paintGlass()
        EterniumUI._Internal.EterniumUI_Paint(paintGlass, glass)

        local tabsContainer = Instance.new("ScrollingFrame")
        tabsContainer.Name = "EterniumUI_DockTabs"
        tabsContainer.ScrollBarThickness = 0
        tabsContainer.CanvasSize = UDim2.fromOffset(0, 0)
        tabsContainer.AutomaticCanvasSize = Enum.AutomaticSize.None
        tabsContainer.ScrollingDirection = Enum.ScrollingDirection.X
        tabsContainer.BorderSizePixel = 0
        tabsContainer.BackgroundTransparency = 1
        tabsContainer.ClipsDescendants = true
        tabsContainer.Active = true
        tabsContainer.ZIndex = 22
        tabsContainer.Parent = sidebar

        local slay = Instance.new("UIListLayout")
        slay.FillDirection = Enum.FillDirection.Horizontal
        slay.VerticalAlignment = Enum.VerticalAlignment.Center
        slay.HorizontalAlignment = Enum.HorizontalAlignment.Left
        slay.Padding = UDim.new(0, 4)
        slay.SortOrder = Enum.SortOrder.LayoutOrder
        slay.Parent = tabsContainer

        local function dockButton(name, iconName, iconSize)
            local button = Instance.new("TextButton")
            button.Name = name
            button.BackgroundColor3 = EterniumUI_Theme.CardHover
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Text = ""
            button.AutoButtonColor = false
            button.ZIndex = 23
            button.Parent = sidebar
            EterniumUI._Internal.EterniumUI_AddRadius(button, 12)
            EterniumUI._Internal.EterniumUI_CreateButtonIcon(button, iconName, iconSize or 18, EterniumUI_DockMuted())
            return button
        end
        local dockLeft = dockButton("EterniumUI_DockLeft", "chevron-left")
        local dockRight = dockButton("EterniumUI_DockRight", "chevron-right")
        local dockMore = dockButton("EterniumUI_DockMore", "ellipsis")
        EterniumUI._Internal.EterniumUI_Paint(function()
            for _, button in ipairs({ dockLeft, dockRight, dockMore }) do
                button.BackgroundColor3 = EterniumUI_Theme.CardHover
                EterniumUI._Internal.EterniumUI_SetButtonIconColor(button, EterniumUI_DockMuted())
            end
        end, sidebar)
        for _, button in ipairs({ dockLeft, dockRight, dockMore }) do
            button.MouseEnter:Connect(function()
                EterniumUI._Internal.EterniumUI_Animate(button, EterniumUI_Ease.Fast, { BackgroundTransparency = 0.55 }):Play()
                EterniumUI._Internal.EterniumUI_Animate(EterniumUI._Internal.EterniumUI_ButtonIcon(button), EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_Theme.Text }):Play()
            end)
            button.MouseLeave:Connect(function()
                EterniumUI._Internal.EterniumUI_Animate(button, EterniumUI_Ease.Fast, { BackgroundTransparency = 1 }):Play()
                EterniumUI._Internal.EterniumUI_Animate(EterniumUI._Internal.EterniumUI_ButtonIcon(button), EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_DockMuted() }):Play()
            end)
        end

        local userCard = Instance.new("Frame")
        userCard.Name = "EterniumUI_UserCard"
        userCard.AnchorPoint = Vector2.new(0, 1)
        userCard.Position = UDim2.new(0, 8, 1, -8)
        userCard.Size = UDim2.new(1, -16, 0, 52)
        userCard.BackgroundTransparency = 1
        userCard.BorderSizePixel = 0
        userCard.ClipsDescendants = true
        userCard.Parent = sidebar
        userCard.Visible = false
        local userAvatar = Instance.new("Frame")
        userAvatar.Name = "EterniumUI_UserAvatar"
        userAvatar.Size = UDim2.fromOffset(34, 34)
        userAvatar.Position = UDim2.new(0, 9, 0.5, -17)
        userAvatar.BackgroundColor3 = EterniumUI_Theme.CardHover
        userAvatar.BorderSizePixel = 0
        userAvatar.ClipsDescendants = true
        userAvatar.Parent = userCard
        EterniumUI._Internal.EterniumUI_AddRadius(userAvatar, 17)
        EterniumUI._Internal.EterniumUI_RegTrans(userAvatar)

        local userInitial = Instance.new("TextLabel")
        userInitial.Name = "EterniumUI_UserInitial"
        userInitial.Size = UDim2.fromScale(1, 1)
        userInitial.BackgroundTransparency = 1
        userInitial.Text = "?"
        userInitial.Font = EterniumUI_Brand.Font
        userInitial.TextSize = 14
        userInitial.TextColor3 = EterniumUI_Theme.Text
        userInitial.Parent = userAvatar

        local userImage = Instance.new("ImageLabel")
        userImage.Name = "EterniumUI_UserImage"
        userImage.Size = UDim2.fromScale(1, 1)
        userImage.BackgroundTransparency = 1
        userImage.Image = ""
        userImage.ScaleType = Enum.ScaleType.Crop
        userImage.Parent = userAvatar
        EterniumUI._Internal.EterniumUI_AddRadius(userImage, 17)
        local function syncUserImage()
            userInitial.Visible = userImage.Image == "" or not userImage.IsLoaded
        end
        userImage:GetPropertyChangedSignal("IsLoaded"):Connect(syncUserImage)

        local displayName = Instance.new("TextLabel")
        displayName.Name = "EterniumUI_UserDisplayName"
        displayName.Position = UDim2.new(0, 52, 0, 9)
        displayName.Size = UDim2.new(1, -60, 0, 17)
        displayName.BackgroundTransparency = 1
        displayName.Text = "Player"
        displayName.Font = EterniumUI_Brand.FontMedium
        displayName.TextSize = 14
        displayName.TextColor3 = EterniumUI_Theme.Text
        displayName.TextXAlignment = Enum.TextXAlignment.Left
        displayName.TextTruncate = Enum.TextTruncate.AtEnd
        displayName.Parent = userCard

        local userName = Instance.new("TextLabel")
        userName.Name = "EterniumUI_UserName"
        userName.Position = UDim2.new(0, 52, 0, 27)
        userName.Size = UDim2.new(1, -60, 0, 14)
        userName.BackgroundTransparency = 1
        userName.Text = ""
        userName.Font = EterniumUI_Brand.FontBody
        userName.TextSize = 12
        userName.TextColor3 = EterniumUI_Theme.TextDim
        userName.TextXAlignment = Enum.TextXAlignment.Left
        userName.TextTruncate = Enum.TextTruncate.AtEnd
        userName.Parent = userCard

        local playerService
        pcall(function() playerService = game:GetService("Players") end)
        local function updateUser()
            local player
            pcall(function() player = playerService and playerService.LocalPlayer end)
            local name, shown, id = "", "Player", nil
            if player then
                pcall(function() name = tostring(player.Name or "") end)
                pcall(function() shown = tostring(player.DisplayName or player.Name or "Player") end)
                pcall(function() id = tonumber(player.UserId) end)
            end
            if shown == "" then shown = name ~= "" and name or "Player" end
            displayName.Text = shown
            userName.Text = name ~= "" and ("@" .. name) or ""
            userName.Visible = EterniumUI_Window._sidebarOpen == true and name ~= ""
            local ok, initial = pcall(function() return utf8.char(utf8.codepoint(shown, 1)) end)
            userInitial.Text = ok and initial or "?"
            userImage.Image = id and id > 0 and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(math.floor(id)) .. "&w=150&h=150") or ""
            syncUserImage()
        end
        updateUser()
        pcall(function()
            if playerService then EterniumUI._Internal.EterniumUI_Connect(userCard, playerService:GetPropertyChangedSignal("LocalPlayer"), updateUser) end
        end)
        EterniumUI._Internal.EterniumUI_Paint(function()
            userAvatar.BackgroundColor3 = EterniumUI_Theme.CardHover
            userInitial.TextColor3 = EterniumUI_Theme.Text
            displayName.TextColor3 = EterniumUI_Theme.Text
            userName.TextColor3 = EterniumUI_Theme.TextDim
        end, userCard)
        EterniumUI_Window.UserCard = userCard

        local content = Instance.new("Frame")
        content.Name = "EterniumUI_Content"
        content.Position = UDim2.fromOffset(0, EterniumUI_TITLEBAR_HEIGHT)
        content.Size = UDim2.new(1, 0, 1, -(EterniumUI_TITLEBAR_HEIGHT + 80))
        content.BackgroundTransparency = 1
        content.ClipsDescendants = true
        content.Parent = frame

        local sidebarBackdrop = Instance.new("TextButton")
        sidebarBackdrop.Name = "EterniumUI_DockBackdrop"
        sidebarBackdrop.BackgroundColor3 = Color3.new(0, 0, 0)
        sidebarBackdrop.BackgroundTransparency = 0.5
        sidebarBackdrop.BorderSizePixel = 0
        sidebarBackdrop.Text = ""
        sidebarBackdrop.AutoButtonColor = false
        sidebarBackdrop.Active = true
        sidebarBackdrop.ZIndex = 10
        sidebarBackdrop.Visible = false
        sidebarBackdrop.Parent = frame
        sidebarBackdrop.Activated:Connect(function()
            if EterniumUI_Window.SetSidebarCollapsed then EterniumUI_Window:SetSidebarCollapsed(true, true) end
        end)

        local dockPanel = Instance.new("Frame")
        dockPanel.Name = "EterniumUI_DockPanel"
        dockPanel.AnchorPoint = Vector2.new(0.5, 1)
        dockPanel.Position = UDim2.new(0.5, 0, 1, -84)
        dockPanel.Size = UDim2.fromOffset(380, 280)
        dockPanel.BackgroundColor3 = EterniumUI_Theme.Card
        dockPanel.BorderSizePixel = 0
        dockPanel.ClipsDescendants = true
        dockPanel.Visible = false
        dockPanel.ZIndex = 15
        dockPanel.Parent = frame
        EterniumUI._Internal.EterniumUI_AddRadius(dockPanel, 14)
        EterniumUI._Internal.EterniumUI_AddStroke(dockPanel, EterniumUI_Theme.Border)
        EterniumUI._Internal.EterniumUI_RegTrans(dockPanel, 0.35)

        local dockPanelTitle = Instance.new("TextLabel")
        dockPanelTitle.Name = "EterniumUI_DockPanelTitle"
        dockPanelTitle.Position = UDim2.fromOffset(16, 8)
        dockPanelTitle.Size = UDim2.new(1, -64, 0, 32)
        dockPanelTitle.BackgroundTransparency = 1
        dockPanelTitle.Text = EterniumUI_Locale.AllTabs
        dockPanelTitle.Font = EterniumUI_Brand.FontMedium
        dockPanelTitle.TextSize = 14
        dockPanelTitle.TextXAlignment = Enum.TextXAlignment.Left
        dockPanelTitle.TextColor3 = EterniumUI_Theme.Text
        dockPanelTitle.ZIndex = 16
        dockPanelTitle.Parent = dockPanel

        local dockClose = Instance.new("TextButton")
        dockClose.Name = "EterniumUI_DockClose"
        dockClose.AnchorPoint = Vector2.new(1, 0)
        dockClose.Position = UDim2.new(1, -5, 0, 2)
        dockClose.Size = UDim2.fromOffset(40, 40)
        dockClose.BackgroundTransparency = 1
        dockClose.Text = ""
        dockClose.AutoButtonColor = false
        dockClose.ZIndex = 16
        dockClose.Parent = dockPanel
        EterniumUI._Internal.EterniumUI_CreateButtonIcon(dockClose, "x", 18, EterniumUI_Theme.TextDim)
        dockClose.Activated:Connect(function()
            if EterniumUI_Window.SetSidebarCollapsed then EterniumUI_Window:SetSidebarCollapsed(true, true) end
        end)

        local dockSearchSurface = Instance.new("Frame")
        dockSearchSurface.Name = "EterniumUI_DockSearchSurface"
        dockSearchSurface.Position = UDim2.fromOffset(12, 44)
        dockSearchSurface.Size = UDim2.new(1, -24, 0, 36)
        dockSearchSurface.BackgroundColor3 = EterniumUI_Theme.CardHover
        dockSearchSurface.BorderSizePixel = 0
        dockSearchSurface.ZIndex = 16
        dockSearchSurface.Parent = dockPanel
        EterniumUI._Internal.EterniumUI_AddRadius(dockSearchSurface, 8)
        EterniumUI._Internal.EterniumUI_RegTrans(dockSearchSurface, 0.3)
        local dockSearch = Instance.new("TextBox")
        dockSearch.Name = "EterniumUI_DockSearch"
        dockSearch.Position = UDim2.fromOffset(12, 0)
        dockSearch.Size = UDim2.new(1, -24, 1, 0)
        dockSearch.BackgroundTransparency = 1
        dockSearch.Text = ""
        dockSearch.PlaceholderText = EterniumUI_Locale.SearchTabs
        dockSearch.ClearTextOnFocus = false
        dockSearch.Font = EterniumUI_Brand.FontBody
        dockSearch.TextSize = 13
        dockSearch.TextXAlignment = Enum.TextXAlignment.Left
        dockSearch.TextColor3 = EterniumUI_Theme.Text
        dockSearch.PlaceholderColor3 = EterniumUI_Theme.TextDim
        dockSearch.ZIndex = 17
        dockSearch.Parent = dockSearchSurface

        dockSearchSurface.Visible = searchEnabled
        local dockListTop = searchEnabled and 86 or 48
        local dockList = Instance.new("ScrollingFrame")
        dockList.Name = "EterniumUI_DockList"
        dockList.Position = UDim2.fromOffset(8, dockListTop)
        dockList.Size = UDim2.new(1, -16, 1, -(dockListTop + 8))
        dockList.BackgroundTransparency = 1
        dockList.BorderSizePixel = 0
        dockList.ScrollBarThickness = 3
        dockList.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover
        dockList.CanvasSize = UDim2.fromOffset(0, 0)
        dockList.AutomaticCanvasSize = Enum.AutomaticSize.None
        dockList.ScrollingDirection = Enum.ScrollingDirection.Y
        dockList.ClipsDescendants = true
        dockList.Visible = false
        dockList.ZIndex = 16
        dockList.Parent = dockPanel
        local dockListLayout = Instance.new("UIListLayout")
        dockListLayout.SortOrder = Enum.SortOrder.LayoutOrder
        dockListLayout.Padding = UDim.new(0, 2)
        dockListLayout.Parent = dockList
        local dockListPadding = Instance.new("UIPadding")
        dockListPadding.PaddingTop = UDim.new(0, 2)
        dockListPadding.PaddingBottom = UDim.new(0, 2)
        dockListPadding.PaddingLeft = UDim.new(0, 2)
        dockListPadding.PaddingRight = UDim.new(0, 5)
        dockListPadding.Parent = dockList
        canvasManager:Register(dockList, dockListLayout, dockListPadding)

        local dockEmpty = Instance.new("TextLabel")
        dockEmpty.Name = "EterniumUI_DockEmpty"
        dockEmpty.Position = UDim2.fromOffset(12, dockListTop)
        dockEmpty.Size = UDim2.new(1, -24, 1, -(dockListTop + 8))
        dockEmpty.BackgroundTransparency = 1
        dockEmpty.Text = EterniumUI_Locale.NoTabs
        dockEmpty.Font = EterniumUI_Brand.FontBody
        dockEmpty.TextSize = 13
        dockEmpty.TextColor3 = EterniumUI_Theme.TextDim
        dockEmpty.TextWrapped = true
        dockEmpty.Visible = false
        dockEmpty.ZIndex = 17
        dockEmpty.Parent = dockPanel
        EterniumUI._Internal.EterniumUI_Paint(function()
            dockPanel.BackgroundColor3 = EterniumUI_Theme.Card
            dockPanelTitle.TextColor3 = EterniumUI_Theme.Text
            EterniumUI._Internal.EterniumUI_SetButtonIconColor(dockClose, EterniumUI_Theme.TextDim)
            dockSearchSurface.BackgroundColor3 = EterniumUI_Theme.CardHover
            dockSearch.TextColor3 = EterniumUI_Theme.Text
            dockSearch.PlaceholderColor3 = EterniumUI_Theme.TextDim
            dockList.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover
            dockEmpty.TextColor3 = EterniumUI_Theme.TextDim
        end, dockPanel)

        local function EterniumUI_ContentSidebarWidth() return 0 end

        local registry = {}
        local activeData = nil
        local function cancelDockAnimations(data)
            if not data or not data.DockTweens then return end
            for _, tween in pairs(data.DockTweens) do pcall(function() tween:Cancel() end) end
            table.clear(data.DockTweens)
        end
        local function animateDock(data, key, target, info, properties)
            data.DockTweens = data.DockTweens or {}
            local previous = data.DockTweens[key]
            if previous then pcall(function() previous:Cancel() end) end
            local tween = EterniumUI._Internal.EterniumUI_Animate(target, info, properties)
            data.DockTweens[key] = tween
            tween.Completed:Connect(function()
                if data.DockTweens and data.DockTweens[key] == tween then data.DockTweens[key] = nil end
            end)
            tween:Play()
        end
        local function updateDockListFilter()
            local query = EterniumUI._Internal.EterniumUI_SearchText(dockSearch.Text):gsub("^%s+", ""):gsub("%s+$", "")
            local count = 0
            for _, data in ipairs(registry) do
                local matches = query == "" or (data.DockSearchText or ""):find(query, 1, true) ~= nil
                if data.PanelButton and data.PanelButton.Parent then
                    if data.PanelButton.Visible ~= matches then data.PanelButton.Visible = matches end
                    if matches then count = count + 1 end
                end
            end
            dockEmpty.Visible = EterniumUI_Window._sidebarOpen == true and count == 0
        end
        dockSearch:GetPropertyChangedSignal("Text"):Connect(function()
            dockList.CanvasPosition = Vector2.new(0, 0)
            updateDockListFilter()
        end)
        EterniumUI._Internal.EterniumUI_BindLocaleRefresh(dockPanel, function()
            dockPanelTitle.Text = EterniumUI_Locale.AllTabs
            dockSearch.PlaceholderText = EterniumUI_Locale.SearchTabs
            dockEmpty.Text = EterniumUI_Locale.NoTabs
            updateDockListFilter()
        end)
        local function registerResponsive(data, update)
            table.insert(EterniumUI_Window._responsiveItems, update)
            table.insert(data.ResponsiveItems, update)
        end
        function EterniumUI_Window:_refreshTabTransparency()
            paintWindowGlass()
            paintGlass()
            for _, button in ipairs({ dockLeft, dockRight, dockMore }) do
                EterniumUI._Internal.EterniumUI_SetButtonIconColor(button, EterniumUI_DockMuted())
            end
            for _, data in ipairs(registry) do
                cancelDockAnimations(data)
                if data.Button.Parent then
                    data.Button.BackgroundColor3 = data.Active and EterniumUI_DockActiveColor() or EterniumUI_Theme.CardHover
                    data.Button.BackgroundTransparency = data.Active and EterniumUI_DockActiveTransparency() or 1
                    data.Label.TextColor3 = data.Active and EterniumUI_Theme.Text or EterniumUI_DockMuted()
                    data.IconInitial.TextColor3 = data.Active and EterniumUI_Theme.Accent or EterniumUI_DockMuted()
                    if data.Icon and data.Icon.Parent then data.Icon.ImageColor3 = data.Active and EterniumUI_Theme.Accent or EterniumUI_DockMuted() end
                end
                if data.PanelButton and data.PanelButton.Parent then
                    data.PanelButton.BackgroundTransparency = data.Active and EterniumUI_DockActiveTransparency() or 1
                    data.PanelButton.TextColor3 = data.Active and EterniumUI_Theme.Text or EterniumUI_DockMuted()
                end
            end
        end
        local searchHeight = 0
        local searchBox, searchEmpty, searchScopeButton, globalResults, pageHeading, compactSearchToggle
        local updateSearchLayout, updateSearchControls, selectTab
        local mobileSearchHeader, compactSearchOpen = false, false
        local searchValue = ""
        local searchGlobal = searchEnabled and (options.SearchScope == "global" or options.SearchScope == "all") or false
        local searchScrollPositions = {}
        local globalGroupPool, globalResultPool = {}, {}
        local refreshQueued, updatingSearchBox = false, false

        local function syncSectionVisibility(data)
            for _, group in ipairs(data.SearchSections) do
                local slot = group.header.Parent
                if slot and slot.Name == "EterniumUI_SectionBlock" and slot.Visible ~= group.header.Visible then
                    slot.Visible = group.header.Visible
                end
            end
            for _, group in ipairs(data.SectionRows) do
                local anyVisible = false
                for _, slot in ipairs(group.slots) do
                    if slot.Parent and slot.Visible then anyVisible = true; break end
                end
                if group.container.Parent and group.container.Visible ~= anyVisible then group.container.Visible = anyVisible end
            end
            for _, update in ipairs(data.ResponsiveItems) do update(EterniumUI_Window._compact, EterniumUI_Window._twoColumns) end
        end

        local function restoreSearch(data)
            if not data or not data.Searching then return end
            for _, item in ipairs(data.SearchItems) do
                if item.row.Parent and item.row.Visible ~= item.originalVisible then item.row.Visible = item.originalVisible end
                item.originalVisible = nil
            end
            for _, group in ipairs(data.SearchSections) do
                if group.header.Parent and group.header.Visible ~= group.originalHeader then group.header.Visible = group.originalHeader end
                if group.body and group.body.Parent and group.body.Visible ~= group.originalBody then group.body.Visible = group.originalBody end
                local rotation = group.originalBody and 0 or -90
                if group.chevron and group.chevron.Parent and group.chevron.Rotation ~= rotation then group.chevron.Rotation = rotation end
                group.originalHeader, group.originalBody, group.searchOverride = nil, nil, nil
            end
            data.Searching = false
            syncSectionVisibility(data)
        end

        local function filterSearch(data, query)
            if not data then return 0 end
            if query == "" then restoreSearch(data); return 0 end
            if not data.Searching then
                data.Searching = true
                for _, item in ipairs(data.SearchItems) do item.originalVisible = item.row.Visible end
                for _, group in ipairs(data.SearchSections) do
                    group.originalHeader = group.header.Visible
                    group.originalBody = group.body and group.body.Visible or false
                    group.searchOverride = nil
                end
            end
            for _, group in ipairs(data.SearchSections) do
                group.match = (group.header:GetAttribute("EterniumUI_SearchFolded") or ""):find(query, 1, true) ~= nil
                group.matches = 0
            end
            local count = 0
            for _, item in ipairs(data.SearchItems) do
                local row, group = item.row, item.section
                local inSection = not group or group.originalHeader
                local match = row.Parent and item.originalVisible and inSection and not row:GetAttribute("EterniumUI_SearchSkip") and
                    ((group and group.match) or (row:GetAttribute("EterniumUI_SearchFolded") or ""):find(query, 1, true) ~= nil)
                local visible = match and true or false
                if row.Visible ~= visible then row.Visible = visible end
                if match then
                    count = count + 1
                    if group then group.matches = group.matches + 1 end
                end
            end
            for _, group in ipairs(data.SearchSections) do
                local visible = group.originalHeader and (group.match or group.matches > 0)
                local headerVisible = visible and true or false
                if group.header.Visible ~= headerVisible then group.header.Visible = headerVisible end
                local bodyVisible = visible and (group.searchOverride == nil or group.searchOverride)
                local showBody = bodyVisible and true or false
                if group.body and group.body.Parent and group.body.Visible ~= showBody then group.body.Visible = showBody end
                local rotation = bodyVisible and 0 or -90
                if group.chevron and group.chevron.Parent and group.chevron.Rotation ~= rotation then group.chevron.Rotation = rotation end
                if visible and group.match and group.matches == 0 then count = count + 1 end
            end
            syncSectionVisibility(data)
            return count
        end

        local function hideUnusedGlobalResults(usedGroups, usedResults)
            for i = usedGroups + 1, #globalGroupPool do
                if globalGroupPool[i].Visible then globalGroupPool[i].Visible = false end
            end
            for i = usedResults + 1, #globalResultPool do
                local entry = globalResultPool[i]
                if entry.button.Visible then entry.button.Visible = false end
                entry.data, entry.row, entry.section = nil, nil, nil
            end
        end
        local function clearGlobalResults()
            hideUnusedGlobalResults(0, 0)
        end

        local function updateScopeText()
            local oldScope = searchScopeButton and searchScopeButton.Text
            local oldHint = searchBox and searchBox.PlaceholderText
            if searchScopeButton then
                searchScopeButton.Text = searchGlobal and EterniumUI_Locale.SearchScopeAll or EterniumUI_Locale.SearchScopeTab
                searchScopeButton.TextColor3 = searchGlobal and EterniumUI_Theme.Accent or EterniumUI_Theme.TextDim
            end
            if searchBox then searchBox.PlaceholderText = searchGlobal and EterniumUI_Locale.SearchAll or EterniumUI_Locale.SearchTab end
            if updateSearchLayout and searchBox and searchBox.Parent and
               (oldScope ~= searchScopeButton.Text or oldHint ~= searchBox.PlaceholderText) then
                updateSearchLayout(EterniumUI_Window._compact)
            end
        end

        local function renderGlobalResults(query)
            if not globalResults then return 0 end
            local total, order, groupCount = 0, 0, 0
            local function resultTitle(row)
                local title = row:GetAttribute("EterniumUI_SearchTitle") or ""
                if title:match("%S") then return title end
                local description = row:GetAttribute("EterniumUI_SearchDescription") or ""
                local summary = description:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
                return summary
            end
            local function addGroup(title)
                order = order + 1
                groupCount = groupCount + 1
                local label = globalGroupPool[groupCount]
                if not label then
                    label = Instance.new("TextLabel")
                    label.Name = "EterniumUI_GlobalGroup"
                    label:SetAttribute("EterniumUI_GlobalEntry", true)
                    label.Size = UDim2.new(1, 0, 0, 29)
                    label.BackgroundTransparency = 1
                    label.Font = EterniumUI_Brand.FontMedium
                    label.TextSize = 12
                    label.TextXAlignment = Enum.TextXAlignment.Left
                    label.TextTruncate = Enum.TextTruncate.AtEnd
                    label.Parent = globalResults
                    globalGroupPool[groupCount] = label
                end
                if label.LayoutOrder ~= order then label.LayoutOrder = order end
                if label.Text ~= title then label.Text = title end
                if label.TextColor3 ~= EterniumUI_Theme.TextDim then label.TextColor3 = EterniumUI_Theme.TextDim end
                if not label.Visible then label.Visible = true end
            end
            local function addResult(data, row, section)
                local title = resultTitle(row)
                if title == "" then return end
                total = total + 1
                order = order + 1
                local entry = globalResultPool[total]
                if not entry then
                    local button = Instance.new("TextButton")
                    button.Name = "EterniumUI_GlobalResult"
                    button:SetAttribute("EterniumUI_GlobalEntry", true)
                    button.BorderSizePixel = 0
                    button.Font = EterniumUI_Brand.FontBody
                    button.TextSize = EterniumUI_Visual.ControlText
                    button.TextXAlignment = Enum.TextXAlignment.Left
                    button.TextTruncate = Enum.TextTruncate.AtEnd
                    button.AutoButtonColor = false
                    button.Parent = globalResults
                    EterniumUI._Internal.EterniumUI_AddRadius(button, 6)
                    local pad = Instance.new("UIPadding")
                    pad.PaddingLeft = UDim.new(0, 10)
                    pad.PaddingRight = UDim.new(0, 10)
                    pad.Parent = button
                    entry = { button = button }
                    globalResultPool[total] = entry
                    button.MouseEnter:Connect(function() button.BackgroundTransparency = 0.5 end)
                    button.MouseLeave:Connect(function() button.BackgroundTransparency = 1 end)
                    button.Activated:Connect(function()
                        local target, targetRow, targetSection = entry.data, entry.row, entry.section
                        if EterniumUI_Destroyed or not target or not targetRow or not target.Page.Parent or not targetRow.Parent then return end
                        searchValue = ""
                        if mobileSearchHeader and compactSearchOpen then
                            compactSearchOpen = false
                            if searchBox and UserInputService:GetFocusedTextBox() == searchBox then searchBox:ReleaseFocus() end
                        end
                        if searchBox then searchBox.Text = "" end
                        if mobileSearchHeader and updateSearchLayout then updateSearchLayout(EterniumUI_Window._compact) end
                        if updateSearchControls then updateSearchControls() end
                        if selectTab then selectTab(target) end
                        if targetSection and targetSection.setCollapsed then targetSection.setCollapsed(false) end
                        task.delay(0.05, function()
                            if EterniumUI_Destroyed or activeData ~= target or searchValue ~= "" or not targetRow.Parent or not target.Page.Parent then return end
                            local scale = EterniumUI_Canvas.FrameVisualScale(frame)
                            local delta = (targetRow.AbsolutePosition.Y - target.Page.AbsolutePosition.Y) / scale
                            local maxY = math.max(0, target.Page.CanvasSize.Y.Offset - target.Page.AbsoluteSize.Y / scale)
                            local currentY = target.Page.CanvasPosition and target.Page.CanvasPosition.Y or 0
                            canvasManager:Forget(target.Page)
                            target.Page.CanvasPosition = Vector2.new(0, math.clamp(currentY + delta - EterniumUI_HeaderGap, 0, maxY))
                        end)
                    end)
                end
                entry.data, entry.row, entry.section = data, row, section
                local button = entry.button
                if button.LayoutOrder ~= order then button.LayoutOrder = order end
                local size, height = button.Size, UserInputService.TouchEnabled and 44 or 36
                if size.X.Scale ~= 1 or size.X.Offset ~= 0 or size.Y.Scale ~= 0 or size.Y.Offset ~= height then
                    button.Size = UDim2.new(1, 0, 0, height)
                end
                if button.BackgroundColor3 ~= EterniumUI_Theme.CardHover then button.BackgroundColor3 = EterniumUI_Theme.CardHover end
                if button.BackgroundTransparency ~= 1 then button.BackgroundTransparency = 1 end
                if button.TextColor3 ~= EterniumUI_Theme.Text then button.TextColor3 = EterniumUI_Theme.Text end
                if button.Text ~= title then button.Text = title end
                if not button.Visible then button.Visible = true end
            end
            for _, data in ipairs(registry) do
                local found = {}
                local sectionsWithItems, sectionMatches = {}, {}
                for _, item in ipairs(data.SearchItems) do
                    local row, section = item.row, item.section
                    local sectionVisible = not section or (section.header and section.header.Parent and section.header.Visible)
                    if row.Parent and row.Visible and sectionVisible and not row:GetAttribute("EterniumUI_SearchSkip") then
                        local sectionMatch = false
                        if section then
                            sectionMatch = sectionMatches[section]
                            if sectionMatch == nil then
                                sectionMatch = (section.header:GetAttribute("EterniumUI_SearchFolded") or ""):find(query, 1, true) ~= nil
                                sectionMatches[section] = sectionMatch
                            end
                        end
                        if (sectionMatch or (row:GetAttribute("EterniumUI_SearchFolded") or ""):find(query, 1, true) ~= nil) and resultTitle(row) ~= "" then
                            found[#found + 1] = row
                            found[#found + 1] = section or false
                            if section then sectionsWithItems[section] = true end
                        end
                    end
                end
                for _, section in ipairs(data.SearchSections) do
                    local header = section.header
                    if header and header.Parent and header.Visible and not sectionsWithItems[section] and
                       (header:GetAttribute("EterniumUI_SearchFolded") or ""):find(query, 1, true) then
                        found[#found + 1] = header
                        found[#found + 1] = section
                    end
                end
                if #found > 0 then
                    addGroup(data.Title)
                    for i = 1, #found, 2 do addResult(data, found[i], found[i + 1] or nil) end
                end
            end
            hideUnusedGlobalResults(groupCount, total)
            return total
        end

        local function applySearch(resetScroll)
            if EterniumUI_Destroyed or not frame.Parent then return end
            if resetScroll then table.clear(searchScrollPositions) end
            local query = EterniumUI._Internal.EterniumUI_SearchText(searchValue):gsub("^%s+", ""):gsub("%s+$", "")
            local useGlobal = searchGlobal and query ~= "" and globalResults ~= nil
            local count
            if useGlobal then
                restoreSearch(activeData)
                count = renderGlobalResults(query)
                if activeData and activeData.Page and activeData.Page.Visible then activeData.Page.Visible = false end
                local showResults = count > 0
                if globalResults.Visible ~= showResults then globalResults.Visible = showResults end
                if resetScroll then
                    canvasManager:Forget(globalResults)
                    globalResults.CanvasPosition = Vector2.new(0, 0)
                end
            else
                if globalResults then
                    if globalResults.Visible then globalResults.Visible = false end
                    clearGlobalResults()
                end
                if activeData and activeData.Page and not activeData.Page.Visible then activeData.Page.Visible = true end
                count = filterSearch(activeData, query)
                if resetScroll and activeData and activeData.Page then
                    canvasManager:Forget(activeData.Page)
                    activeData.Page.CanvasPosition = Vector2.new(0, 0)
                end
            end
            if searchEmpty then
                local showEmpty = activeData ~= nil and query ~= "" and count == 0
                if searchEmpty.Visible ~= showEmpty then searchEmpty.Visible = showEmpty end
            end
        end

        local function queueSearch()
            if refreshQueued or not activeData or searchValue == "" then return end
            refreshQueued = true
            task.defer(function()
                refreshQueued = false
                if not EterniumUI_Destroyed then applySearch(false) end
            end)
        end

        do
            pageHeading = Instance.new("TextLabel")
            pageHeading.Name = "EterniumUI_ActiveTabTitle"
            pageHeading.Position = UDim2.fromOffset(EterniumUI_PagePadding, 20)
            pageHeading.Size = UDim2.new(0.58, -(EterniumUI_PagePadding * 1.5 + 8), 0, 24)
            pageHeading.BackgroundTransparency = 1
            pageHeading.Text = ""
            pageHeading.Font = EterniumUI_Brand.Font
            pageHeading.TextSize = 18
            pageHeading.TextColor3 = EterniumUI_Theme.Text
            pageHeading.TextXAlignment = Enum.TextXAlignment.Left
            pageHeading.TextTruncate = Enum.TextTruncate.AtEnd
            pageHeading.Parent = content
            EterniumUI._Internal.EterniumUI_Paint(function() pageHeading.TextColor3 = EterniumUI_Theme.Text end, content)

            local compactSearchIcon, compactCloseIcon
            if searchEnabled then
                compactSearchToggle = Instance.new("TextButton")
                compactSearchToggle.Name = "EterniumUI_CompactSearchToggle"
                compactSearchToggle.AnchorPoint = Vector2.new(1, 0.5)
                compactSearchToggle.Position = UDim2.new(1, -104, 0.5, 0)
                compactSearchToggle.Size = UDim2.fromOffset(44, 44)
                compactSearchToggle.BackgroundColor3 = EterniumUI_Theme.CardHover
                compactSearchToggle.BackgroundTransparency = 1
                compactSearchToggle.Text = ""
                compactSearchToggle.Font = EterniumUI_Brand.FontBody
                compactSearchToggle.TextSize = 22
                compactSearchToggle.TextColor3 = EterniumUI_Theme.TextDim
                compactSearchToggle.AutoButtonColor = false
                compactSearchToggle.Active = true
                compactSearchToggle.Visible = false
                compactSearchToggle.Parent = titlebar
                EterniumUI._Internal.EterniumUI_AddRadius(compactSearchToggle, "Theme")

                compactSearchIcon = EterniumUI._Internal.EterniumUI_CreateButtonIcon(compactSearchToggle, "search", 18, EterniumUI_Theme.TextDim)
                compactCloseIcon = EterniumUI._Internal.EterniumUI_CreateButtonIcon(compactSearchToggle, "x", 18, EterniumUI_Theme.TextDim)
                compactCloseIcon.Visible = false
                EterniumUI._Internal.EterniumUI_Paint(function()
                    compactSearchToggle.BackgroundColor3 = EterniumUI_Theme.CardHover
                    compactSearchIcon.ImageColor3 = EterniumUI_Theme.TextDim
                    compactCloseIcon.ImageColor3 = EterniumUI_Theme.TextDim
                end, compactSearchToggle)
            end

            local searchBar
            local searchBarWidth, scopeButtonWidth = 0, 42
            local stackedSearchControls, showSearchIcon = false, true
            local appliedSearchControls
            local cachedHint, cachedHintFont, cachedHintSize, cachedHintWidth
            local cachedScope, cachedScopeFont, cachedScopeSize, cachedScopeWidth
            local function measureSearchText(text, size, font)
                text = tostring(text or "")
                local ok, bounds = pcall(function()
                    return TextService:GetTextSize(text, size, font, Vector2.new(100000, 1000))
                end)
                if ok and bounds and type(bounds.X) == "number" and (bounds.X > 0 or text == "") then return math.ceil(bounds.X) end
                return math.ceil(#text * size * 0.6)
            end
            if searchEnabled then
                searchBar = Instance.new("Frame")
                searchBar.Name = "EterniumUI_SearchBar"
                searchBar.Position = UDim2.fromOffset(EterniumUI_PagePadding, 34)
                searchBar.Size = UDim2.new(1, -2 * EterniumUI_PagePadding, 0, 34)
                searchBar.BackgroundColor3 = EterniumUI_Theme.Card
                searchBar.BorderSizePixel = 0
                searchBar.Parent = content
                EterniumUI._Internal.EterniumUI_AddRadius(searchBar, "Theme")
                local searchFocused, searchStroke = false, nil
                EterniumUI._Internal.EterniumUI_Paint(function()
                    if searchStroke then searchStroke.Color = searchFocused and EterniumUI_Theme.Accent or EterniumUI_Theme.Border end
                end, searchBar)
                searchStroke = EterniumUI._Internal.EterniumUI_AddStroke(searchBar, EterniumUI_Theme.Border)
                EterniumUI._Internal.EterniumUI_RegTrans(searchBar)
                local searchIcon = EterniumUI._Internal.EterniumUI_CreateIcon(searchBar, "search", 14)
                searchIcon.Name = "EterniumUI_SearchIcon"
                searchIcon.Position = UDim2.fromOffset(10, 10)
                searchIcon.ImageColor3 = EterniumUI_Theme.TextDim
                searchBox = Instance.new("TextBox")
                searchBox.Name = "EterniumUI_SearchInput"
                searchBox.Position = UDim2.fromOffset(30, 0)
                searchBox.Size = UDim2.new(1, -76, 1, 0)
                searchBox.BackgroundTransparency = 1
                searchBox.ClipsDescendants = true
                searchBox.Text = ""
                searchBox.PlaceholderText = EterniumUI_Locale.SearchTab
                searchBox.ClearTextOnFocus = false
                searchBox.Font = EterniumUI_Brand.FontBody
                searchBox.TextSize = 12
                searchBox.TextColor3 = EterniumUI_Theme.Text
                searchBox.PlaceholderColor3 = EterniumUI_Theme.TextDim
                searchBox.TextXAlignment = Enum.TextXAlignment.Left
                searchBox.Parent = searchBar
                searchBox.Focused:Connect(function()
                    searchFocused = true
                    EterniumUI._Internal.EterniumUI_Animate(searchStroke, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.Accent }):Play()
                    EterniumUI._Internal.EterniumUI_Animate(searchIcon, EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_Theme.Accent }):Play()
                end)
                searchBox.FocusLost:Connect(function()
                    searchFocused = false
                    EterniumUI._Internal.EterniumUI_Animate(searchStroke, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.Border }):Play()
                    EterniumUI._Internal.EterniumUI_Animate(searchIcon, EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_Theme.TextDim }):Play()
                end)
                local clear = Instance.new("TextButton")
                clear.Name = "EterniumUI_SearchClear"
                clear.AnchorPoint = Vector2.new(1, 0)
                clear.Position = UDim2.new(1, 0, 0, 0)
                clear.Size = UDim2.fromOffset(34, 34)
                clear.BackgroundTransparency = 1
                clear.Text = ""
                clear.AutoButtonColor = false
                clear.Visible = false
                clear.Parent = searchBar
                EterniumUI._Internal.EterniumUI_CreateButtonIcon(clear, "x", 16, EterniumUI_Theme.TextDim)
                searchScopeButton = Instance.new("TextButton")
                searchScopeButton.Name = "EterniumUI_SearchScope"
                searchScopeButton.AnchorPoint = Vector2.new(1, 0.5)
                searchScopeButton.Position = UDim2.new(1, 0, 0.5, 0)
                searchScopeButton.Size = UDim2.fromOffset(42, 28)
                searchScopeButton.BackgroundTransparency = 1
                searchScopeButton.Text = ""
                searchScopeButton.Font = EterniumUI_Brand.FontMedium
                searchScopeButton.TextSize = 11
                searchScopeButton.TextColor3 = EterniumUI_Theme.TextDim
                searchScopeButton.TextTruncate = Enum.TextTruncate.AtEnd
                searchScopeButton.AutoButtonColor = false
                searchScopeButton.Parent = searchBar
                updateSearchControls = function()
                    local hasText = searchValue ~= ""
                    local mobile = EterniumUI_Window._mobile == true
                    local rowWidth = stackedSearchControls and searchBarWidth or nil
                    if appliedSearchControls and appliedSearchControls.hasText == hasText and appliedSearchControls.mobile == mobile and
                       appliedSearchControls.stacked == stackedSearchControls and appliedSearchControls.showIcon == showSearchIcon and
                       appliedSearchControls.scopeWidth == scopeButtonWidth and appliedSearchControls.rowWidth == rowWidth then return end
                    appliedSearchControls = { hasText = hasText, mobile = mobile, stacked = stackedSearchControls, showIcon = showSearchIcon,
                        scopeWidth = scopeButtonWidth, rowWidth = rowWidth }
                    clear.Visible = hasText
                    if stackedSearchControls then
                        local inputLeft = showSearchIcon and 30 or 6
                        local inputHeight = mobile and 36 or 30
                        local buttonTop = mobile and 36 or 32
                        local buttonHeight = mobile and 36 or 28
                        searchIcon.Visible = showSearchIcon
                        searchIcon.Position = UDim2.fromOffset(10, math.floor((inputHeight - 14) / 2))
                        searchBox.Position = UDim2.fromOffset(inputLeft, 0)
                        searchBox.Size = UDim2.new(1, -(inputLeft + 6), 0, inputHeight)
                        local buttonLimit = math.max(1, (searchBarWidth - 12) / (hasText and 2 or 1))
                        searchScopeButton.AnchorPoint = Vector2.new(0, 0)
                        searchScopeButton.Position = UDim2.fromOffset(4, buttonTop)
                        searchScopeButton.Size = UDim2.fromOffset(math.min(scopeButtonWidth, buttonLimit), buttonHeight)
                        clear.AnchorPoint = Vector2.new(1, 0)
                        clear.Position = UDim2.new(1, -4, 0, buttonTop)
                        clear.Size = UDim2.fromOffset(math.min(mobile and 40 or 34, buttonLimit), buttonHeight)
                    else
                        local barHeight = mobile and 40 or 34
                        searchIcon.Visible = true
                        searchIcon.Position = UDim2.fromOffset(10, math.floor((barHeight - 14) / 2))
                        searchBox.Position = UDim2.fromOffset(30, 0)
                        local clearWidth = hasText and (mobile and 40 or 34) or 0
                        searchBox.Size = UDim2.new(1, -(30 + scopeButtonWidth + 4 + clearWidth), 1, 0)
                        searchScopeButton.AnchorPoint = Vector2.new(1, 0.5)
                        searchScopeButton.Position = UDim2.new(1, -clearWidth, 0.5, 0)
                        searchScopeButton.Size = UDim2.fromOffset(scopeButtonWidth, mobile and 40 or 28)
                        clear.AnchorPoint = Vector2.new(1, 0)
                        clear.Position = UDim2.new(1, 0, 0, 0)
                        clear.Size = UDim2.fromOffset(mobile and 40 or 34, barHeight)
                    end
                end
                updateScopeText()
                searchEmpty = Instance.new("TextLabel")
                searchEmpty.Name = "EterniumUI_SearchEmpty"
                searchEmpty.Position = UDim2.fromOffset(12, searchHeight)
                searchEmpty.Size = UDim2.new(1, -24, 1, -searchHeight)
                searchEmpty.BackgroundTransparency = 1
                searchEmpty.Text = EterniumUI_Locale.SearchEmpty
                searchEmpty.Font = EterniumUI_Brand.FontBody
                searchEmpty.TextSize = 13
                searchEmpty.TextColor3 = EterniumUI_Theme.TextDim
                searchEmpty.TextWrapped = true
                searchEmpty.Visible = false
                searchEmpty.Parent = content
                globalResults = Instance.new("ScrollingFrame")
                globalResults.Name = "EterniumUI_GlobalSearchResults"
                globalResults.Position = UDim2.fromOffset(0, searchHeight)
                globalResults.Size = UDim2.new(1, 0, 1, -searchHeight)
                globalResults.BackgroundTransparency = 1
                globalResults.BorderSizePixel = 0
                globalResults.ScrollBarThickness = 3
                globalResults.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover
                globalResults.AutomaticCanvasSize = Enum.AutomaticSize.None
                globalResults.CanvasSize = UDim2.fromOffset(0, 0)
                globalResults.ScrollingDirection = Enum.ScrollingDirection.Y
                globalResults.Visible = false
                globalResults.Parent = content
                local resultsLayout = Instance.new("UIListLayout")
                resultsLayout.SortOrder = Enum.SortOrder.LayoutOrder
                resultsLayout.Padding = UDim.new(0, 2)
                resultsLayout.Parent = globalResults
                local resultsPadding = Instance.new("UIPadding")
                resultsPadding.PaddingTop = UDim.new(0, EterniumUI_HeaderGap)
                resultsPadding.PaddingBottom = UDim.new(0, 16)
                resultsPadding.PaddingLeft = UDim.new(0, EterniumUI_PagePadding)
                resultsPadding.PaddingRight = UDim.new(0, EterniumUI_PagePadding)
                resultsPadding.Parent = globalResults
                canvasManager:Register(globalResults, resultsLayout, resultsPadding)
                EterniumUI._Internal.EterniumUI_Paint(function()
                    globalResults.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover
                    for _, child in ipairs(globalResults:GetChildren()) do
                        if child:GetAttribute("EterniumUI_GlobalEntry") then
                            if child:IsA("TextButton") then
                                child.BackgroundColor3 = EterniumUI_Theme.CardHover
                                child.TextColor3 = EterniumUI_Theme.Text
                            elseif child:IsA("TextLabel") then
                                child.TextColor3 = EterniumUI_Theme.TextDim
                            end
                        end
                    end
                end, globalResults)
                EterniumUI._Internal.EterniumUI_Paint(function()
                    searchBar.BackgroundColor3 = EterniumUI_Theme.Card
                    searchIcon.ImageColor3 = searchFocused and EterniumUI_Theme.Accent or EterniumUI_Theme.TextDim
                    searchBox.TextColor3 = EterniumUI_Theme.Text
                    searchBox.PlaceholderColor3 = EterniumUI_Theme.TextDim
                    EterniumUI._Internal.EterniumUI_SetButtonIconColor(clear, EterniumUI_Theme.TextDim)
                    updateScopeText()
                    searchEmpty.TextColor3 = EterniumUI_Theme.TextDim
                end, searchBar)
                EterniumUI._Internal.EterniumUI_OnLocaleChange(function()
                    if searchBox.Parent then updateScopeText() end
                    if searchEmpty.Parent then searchEmpty.Text = EterniumUI_Locale.SearchEmpty end
                    queueSearch()
                end)
                searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    if updatingSearchBox then return end
                    searchValue = searchBox.Text
                    if mobileSearchHeader and searchValue ~= "" and not compactSearchOpen then
                        compactSearchOpen = true
                        if updateSearchLayout then updateSearchLayout(EterniumUI_Window._compact) end
                    end
                    updateSearchControls()
                    EterniumUI._Internal.EterniumUI_CloseDropdown()
                    applySearch(true)
                end)
                clear.Activated:Connect(function() searchBox.Text = "" end)
                searchScopeButton.Activated:Connect(function()
                    EterniumUI_Window:SetSearchScope(searchGlobal and "tab" or "global")
                end)
                EterniumUI_Window.SearchBox = searchBox
                EterniumUI_Window.SearchScopeButton = searchScopeButton
                EterniumUI_Window.GlobalSearchResults = globalResults
            end
            updateSearchLayout = function(compact)
                local sidebarWidth = EterniumUI_ContentSidebarWidth()
                local contentWidth = math.max(0, frame.Size.X.Offset - sidebarWidth)
                local availableWidth = math.max(0, contentWidth - EterniumUI_PagePadding * 2)
                mobileSearchHeader = true
                pageHeading.Visible = activeData ~= nil
                if mobileSearchHeader and searchValue ~= "" then compactSearchOpen = true end
                local stacked = (compact and (EterniumUI_Window._layoutAutoScale or 1) >= 1) or contentWidth < EterniumUI_PagePadding * 2 + EterniumUI_MinColumnWidth * 1.5
                local hintWidth, neededSearchWidth = 0, 0
                if searchBar then
                    local hint, hintFont, hintSize = searchBox.PlaceholderText, searchBox.Font, searchBox.TextSize
                    if hint ~= cachedHint or hintFont ~= cachedHintFont or hintSize ~= cachedHintSize then
                        cachedHint, cachedHintFont, cachedHintSize = hint, hintFont, hintSize
                        cachedHintWidth = measureSearchText(hint, hintSize, hintFont)
                    end
                    local scope, scopeFont, scopeSize = searchScopeButton.Text, searchScopeButton.Font, searchScopeButton.TextSize
                    if scope ~= cachedScope or scopeFont ~= cachedScopeFont or scopeSize ~= cachedScopeSize then
                        cachedScope, cachedScopeFont, cachedScopeSize = scope, scopeFont, scopeSize
                        cachedScopeWidth = measureSearchText(scope, scopeSize, scopeFont)
                    end
                    hintWidth = cachedHintWidth or 0
                    scopeButtonWidth = math.clamp((cachedScopeWidth or 0) + 14, 42, 84)
                    neededSearchWidth = 30 + hintWidth + 8 + scopeButtonWidth
                    if availableWidth < neededSearchWidth + 120 + 8 then stacked = true end
                end
                if compactSearchToggle then
                    compactSearchToggle.Visible = mobileSearchHeader and not (EterniumUI_Window.Minimized and EterniumUI_Window.MinimizeMode == "shrink")
                    compactSearchIcon.Visible = not compactSearchOpen
                    compactCloseIcon.Visible = compactSearchOpen
                end
                if mobileSearchHeader then
                    stacked = true
                    pageHeading.Position = UDim2.fromOffset(EterniumUI_PagePadding, 8)
                    pageHeading.Size = UDim2.new(1, -(2 * EterniumUI_PagePadding), 0, 24)
                    pageHeading.TextSize = compact and 16 or 17
                else
                    pageHeading.Position = UDim2.fromOffset(EterniumUI_PagePadding, stacked and 6 or (searchEnabled and 21 or 16))
                    pageHeading.TextSize = stacked and 16 or 18
                end
                if searchBar then
                    searchBar.Visible = not mobileSearchHeader or compactSearchOpen
                    searchBar.AnchorPoint = stacked and Vector2.new(0, 0) or Vector2.new(1, 0)
                    searchBar.Position = stacked and UDim2.fromOffset(EterniumUI_PagePadding, mobileSearchHeader and 38 or 34) or UDim2.new(1, -EterniumUI_PagePadding, 0, 18)
                    local widthOffset
                    if stacked then
                        searchBarWidth = availableWidth
                        if not mobileSearchHeader then pageHeading.Size = UDim2.new(1, -2 * EterniumUI_PagePadding, 0, 24) end
                    else
                        local preferred = contentWidth * 0.48 - EterniumUI_PagePadding / 2
                        searchBarWidth = math.min(math.max(preferred, neededSearchWidth), availableWidth - 128)
                        widthOffset = searchBarWidth - contentWidth * 0.48
                        pageHeading.Size = UDim2.new(0.52, -(2 * EterniumUI_PagePadding + 8 + widthOffset), 0, 24)
                    end
                    stackedSearchControls = searchBarWidth < math.max(145, neededSearchWidth)
                    showSearchIcon = searchBarWidth >= 100 and (not stackedSearchControls or hintWidth <= searchBarWidth - 36)
                    local barHeight = stackedSearchControls and (EterniumUI_Window._mobile and 72 or 62) or (EterniumUI_Window._mobile and 40 or 34)
                    searchBar.Size = stacked and UDim2.new(1, -2 * EterniumUI_PagePadding, 0, barHeight) or UDim2.new(0.48, widthOffset, 0, barHeight)
                    updateSearchControls()
                elseif not mobileSearchHeader then
                    pageHeading.Size = UDim2.new(1, -2 * EterniumUI_PagePadding, 0, 24)
                end
                local bottom = pageHeading.Position.Y.Offset + pageHeading.Size.Y.Offset
                if searchBar and searchBar.Visible then bottom = math.max(bottom, searchBar.Position.Y.Offset + searchBar.Size.Y.Offset) end
                local nextHeight = bottom > 0 and bottom + EterniumUI_HeaderGap or 0
                if searchHeight ~= nextHeight then
                    searchHeight = nextHeight
                    if searchEmpty then
                        searchEmpty.Position = UDim2.fromOffset(12, searchHeight)
                        searchEmpty.Size = UDim2.new(1, -24, 1, -searchHeight)
                    end
                    if globalResults then
                        globalResults.Position = UDim2.fromOffset(0, searchHeight)
                        globalResults.Size = UDim2.new(1, 0, 1, -searchHeight)
                    end
                    for _, data in ipairs(registry) do
                        if data.Page and data.Page.Parent then
                            if data.PageTween then pcall(function() data.PageTween:Cancel() end); data.PageTween = nil end
                            data.Page.Position = UDim2.fromOffset(0, searchHeight)
                            data.Page.Size = UDim2.new(1, 0, 1, -searchHeight)
                        end
                    end
                end
            end
            if compactSearchToggle then
                compactSearchToggle.Activated:Connect(function()
                    if not mobileSearchHeader then return end
                    if EterniumUI_Window._sidebarOpen and EterniumUI_Window.SetSidebarCollapsed then EterniumUI_Window:SetSidebarCollapsed(true, true) end
                    compactSearchOpen = not compactSearchOpen
                    if not compactSearchOpen then
                        if UserInputService:GetFocusedTextBox() == searchBox then searchBox:ReleaseFocus() end
                        if searchValue ~= "" then EterniumUI_Window:SetSearch("") end
                    end
                    updateSearchLayout(EterniumUI_Window._compact)
                    if compactSearchOpen and searchBox and searchBox.Parent then searchBox:CaptureFocus() end
                end)
            end
            updateSearchLayout(EterniumUI_Window._compact)
        end
        local function updatePageHeading(data)
            if not pageHeading or not data then return end
            pageHeading.Text = data.Title
            pageHeading.Visible = true
            mobileTabTitle.Text = data.Title
        end
        function EterniumUI_Window:SetSearch(value)
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            searchValue = tostring(value or "")
            if searchBox then
                local wasUpdating = updatingSearchBox
                updatingSearchBox = true
                searchBox.Text = searchValue
                updatingSearchBox = wasUpdating
                searchValue = searchBox.Text
            end
            if mobileSearchHeader and searchValue ~= "" and not compactSearchOpen then
                compactSearchOpen = true
                if updateSearchLayout then updateSearchLayout(self._compact) end
            end
            if updateSearchControls then updateSearchControls() end
            EterniumUI._Internal.EterniumUI_CloseDropdown()
            applySearch(true)
        end
        function EterniumUI_Window:GetSearch() return searchValue end
        function EterniumUI_Window:SetSearchScope(scope, silent)
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            if scope == "all" then scope = "global" end
            if scope ~= "tab" and scope ~= "global" then return false, "Expected tab or global" end
            if scope == "global" and not searchEnabled then return false, "Search UI is disabled" end
            if searchGlobal == (scope == "global") then return true end
            local filtered = searchValue:match("%S") ~= nil
            local page = activeData and activeData.Page
            local source = filtered and (searchGlobal and globalResults or page)
            local position = source and canvasManager:GetPosition(source)
            if source then
                if position then searchScrollPositions[source] = position end
                canvasManager:Forget(source)
            end
            restoreSearch(activeData)
            searchGlobal = scope == "global"
            updateScopeText()
            applySearch(false)
            local target = filtered and (searchGlobal and globalResults or page)
            local targetPosition = target and (searchScrollPositions[target] or position)
            if target and target ~= source and targetPosition then canvasManager:RestorePosition(target, targetPosition) end
            if not silent and self.AutoSave and self._ScheduleSave then self:_ScheduleSave(self.CurrentConfig) end
            return true
        end
        function EterniumUI_Window:GetSearchScope() return searchGlobal and "global" or "tab" end
        EterniumUI_Window._sidebarOpen = false
        local dockViewWidth, dockContentWidth = 1, 0
        local dockHeight = 76
        local ensureQueued, ensureTarget, ensureVersion = false, nil, 0
        local dockSettleDelay, dockMaxAttempts = 0.05, 12
        local dockLastMovement = -math.huge
        local updateDockLayout, queueDockLayout

        local function dockScrollBound()
            local maximum = math.max(0, dockContentWidth - dockViewWidth)
            local visualScale = tabsContainer.AbsoluteWindowSize.X / math.max(1, dockViewWidth)
            local frameScale = tonumber(frame:GetAttribute("EterniumUI_Scale")) or 1
            return maximum * math.max(1, visualScale, frameScale)
        end
        local function updateDockArrows()
            local position = tabsContainer.CanvasPosition.X
            local canLeft = position > 0.5
            local canRight = position < dockScrollBound() - 0.5
            local first, last = registry[1], registry[#registry]
            local view = tabsContainer.AbsoluteWindowSize.X
            if first and last and view > 0 and first.Button.AbsoluteSize.X > 0 and last.Button.AbsoluteSize.X > 0 then
                local origin = tabsContainer.AbsolutePosition.X
                local firstLeft = first.Button.AbsolutePosition.X - origin
                local lastRight = last.Button.AbsolutePosition.X - origin + last.Button.AbsoluteSize.X
                local expectedSpan = dockContentWidth * view / math.max(1, dockViewWidth)
                if math.abs((lastRight - firstLeft) - expectedSpan) <= math.max(2, expectedSpan * 0.02) then
                    canLeft = firstLeft < -0.5
                    canRight = lastRight > view + 0.5
                end
            end
            if dockLeft.Active ~= canLeft then dockLeft.Active = canLeft end
            if dockRight.Active ~= canRight then dockRight.Active = canRight end
            local leftTransparency, rightTransparency = canLeft and 0 or 0.6, canRight and 0 or 0.6
            local dockLeftIcon = EterniumUI._Internal.EterniumUI_ButtonIcon(dockLeft)
            local dockRightIcon = EterniumUI._Internal.EterniumUI_ButtonIcon(dockRight)
            if dockLeftIcon.ImageTransparency ~= leftTransparency then dockLeftIcon.ImageTransparency = leftTransparency end
            if dockRightIcon.ImageTransparency ~= rightTransparency then dockRightIcon.ImageTransparency = rightTransparency end
        end
        local arrowsQueued = false
        local function queueDockArrows()
            if arrowsQueued then return end
            arrowsQueued = true
            task.delay(0.05, function()
                arrowsQueued = false
                if frame.Parent and not EterniumUI_Destroyed then updateDockArrows() end
            end)
        end
        local function scrollDockTo(position)
            local nextPosition = math.clamp(position, 0, dockScrollBound())
            if math.abs(tabsContainer.CanvasPosition.X - nextPosition) > 0.0001 or tabsContainer.CanvasPosition.Y ~= 0 then
                dockLastMovement = tick()
                tabsContainer.CanvasPosition = Vector2.new(nextPosition, 0)
            end
            queueDockArrows()
        end
        local function dockSnapshot(data)
            if not data or not data.DockX or not data.DockWidth or not data.Button.Parent then return nil end
            local view, width = tabsContainer.AbsoluteWindowSize.X, data.Button.AbsoluteSize.X
            if view <= 0 or width <= 0 then return nil end
            local scale = view / math.max(1, dockViewWidth)
            if math.abs(width - data.DockWidth * scale) > math.max(2, width * 0.03) then return nil end
            local first, last = registry[1], registry[#registry]
            if not first or not last or first.Button.AbsoluteSize.X <= 0 or last.Button.AbsoluteSize.X <= 0 then return nil end
            local firstLeft = first.Button.AbsolutePosition.X - tabsContainer.AbsolutePosition.X
            local span = last.Button.AbsolutePosition.X + last.Button.AbsoluteSize.X - first.Button.AbsolutePosition.X
            local expectedSpan = dockContentWidth * scale
            if math.abs(span - expectedSpan) > math.max(2, expectedSpan * 0.02) then return nil end
            local position = tabsContainer.CanvasPosition.X
            if dockContentWidth > dockViewWidth then
                local visualOffset = -firstLeft
                local mismatch = math.min(math.abs(visualOffset - position), math.abs(visualOffset - position * scale))
                if mismatch > 2 then return nil end
            end
            return {
                left = data.Button.AbsolutePosition.X - tabsContainer.AbsolutePosition.X,
                width = width, view = view, scale = scale, position = position,
                dockX = data.DockX, dockWidth = data.DockWidth, dockView = dockViewWidth,
            }
        end
        local function dockCorrection(snapshot)
            if snapshot.width > snapshot.view + 0.5 then return snapshot.left end
            if snapshot.left < -0.25 then return snapshot.left end
            local right = snapshot.left + snapshot.width
            if right > snapshot.view + 0.25 then return right - snapshot.view end
            return 0
        end
        local function cancelEnsureDock()
            ensureVersion = ensureVersion + 1
            ensureTarget = nil
        end
        local function ensureDockVisible(data, version)
            if not data or not data.DockX or not data.DockWidth then return end
            local previous = dockSnapshot(data)
            if not previous or dockCorrection(previous) ~= 0 then
                local position = tabsContainer.CanvasPosition.X
                if data.DockX < position then
                    position = data.DockX
                elseif data.DockX + data.DockWidth > position + dockViewWidth then
                    position = data.DockX + data.DockWidth - dockViewWidth
                end
                scrollDockTo(position)
            end
            local function verify(attempt, before, visibleOnce)
                if version ~= ensureVersion or EterniumUI_Destroyed or not frame.Parent or EterniumUI_Window.Minimized
                    or not frame.Visible or not sidebar.Visible or activeData ~= data then return end
                local current = dockSnapshot(data)
                if not current then
                    if attempt < dockMaxAttempts then task.delay(dockSettleDelay, function() verify(attempt + 1, before, false) end) end
                    return
                end
                local difference = dockCorrection(current)
                if difference == 0 then
                    updateDockArrows()
                    if attempt < dockMaxAttempts and (not visibleOnce or tick() - dockLastMovement < dockSettleDelay * 4) then
                        task.delay(dockSettleDelay, function() verify(attempt + 1, current, true) end)
                    end
                    return
                end
                local rate = current.scale
                if before and before.dockX == current.dockX and before.dockWidth == current.dockWidth
                    and before.dockView == current.dockView and math.abs(before.view - current.view) < 1 then
                    local movedCanvas = current.position - before.position
                    local movedPixels = before.left - current.left
                    if math.abs(movedCanvas) > 0.25 then
                        if math.abs(movedPixels) < 0.1 then
                            if attempt < dockMaxAttempts then task.delay(dockSettleDelay, function() verify(attempt + 1, before, false) end) end
                            return
                        end
                        local measured = movedPixels / movedCanvas
                        if measured > math.min(1, current.scale) * 0.5 and measured < math.max(1, current.scale) * 2 then
                            rate = measured
                        end
                    end
                end
                if rate <= 0 then return end
                scrollDockTo(current.position + difference / rate)
                if attempt < dockMaxAttempts then task.delay(dockSettleDelay, function() verify(attempt + 1, current, false) end) end
            end
            task.delay(dockSettleDelay, function() verify(1, previous, false) end)
        end
        local function queueEnsureDock(data)
            ensureVersion = ensureVersion + 1
            ensureTarget = data
            if ensureQueued then return end
            ensureQueued = true
            task.defer(function()
                ensureQueued = false
                local target, version = ensureTarget, ensureVersion
                ensureTarget = nil
                if frame.Parent and not EterniumUI_Destroyed and not EterniumUI_Window.Minimized then ensureDockVisible(target, version) end
            end)
        end
        tabsContainer:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            dockLastMovement = tick()
            queueDockArrows()
        end)
        tabsContainer.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.MouseButton2 then cancelEnsureDock() end
        end)
        tabsContainer.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseWheel then cancelEnsureDock() end
        end)
        dockLeft.Activated:Connect(function()
            cancelEnsureDock()
            scrollDockTo(tabsContainer.CanvasPosition.X - math.max(80, dockViewWidth * 0.8))
        end)
        dockRight.Activated:Connect(function()
            cancelEnsureDock()
            scrollDockTo(tabsContainer.CanvasPosition.X + math.max(80, dockViewWidth * 0.8))
        end)

        local function updateSidebarTab(data)
            local hasIcon = EterniumUI._Internal.EterniumUI_HasIcon(data.Icon)
            local buttonWidth = data.DockWidth or data.Button.Size.X.Offset
            if data.DockIconOnly then
                data.Label.Visible = false
                if data.Icon then
                    data.Icon.Visible = hasIcon
                    data.Icon.AnchorPoint = Vector2.new(0.5, 0.5)
                    data.Icon.Position = UDim2.fromScale(0.5, 0.5)
                    data.Icon.Size = UDim2.fromOffset(18, 18)
                end
                data.IconInitial.Visible = not hasIcon
                data.IconInitial.Position = UDim2.fromScale(0.5, 0.5)
                data.IconInitial.AnchorPoint = Vector2.new(0.5, 0.5)
                local ok, initial = pcall(function() return utf8.char(utf8.codepoint(data.Title, 1)) end)
                data.IconInitial.Text = ok and initial or "?"
                return
            end
            local showIcon = hasIcon and buttonWidth >= 40 + sidebarTextSize
            data.IconInitial.Visible = false
            if data.Icon then
                data.Icon.Visible = showIcon
                data.Icon.AnchorPoint = Vector2.new(0, 0.5)
                data.Icon.Position = UDim2.new(0, 10, 0.5, 0)
                data.Icon.Size = UDim2.fromOffset(16, 16)
            end
            local textLeft = showIcon and 31 or math.min(7, math.floor(buttonWidth / 4))
            local textRight = showIcon and 9 or textLeft
            data.Label.Visible = true
            data.Label.Text = data.Title
            data.Label.Position = UDim2.fromOffset(textLeft, 0)
            data.Label.Size = UDim2.new(1, -(textLeft + textRight), 1, 0)
            data.Label.TextXAlignment = Enum.TextXAlignment.Center
        end
        local function measureDockTab(data, touchTarget)
            local hasIcon = EterniumUI._Internal.EterniumUI_HasIcon(data.Icon)
            local mobile = EterniumUI_Window._mobile == true
            local minimum = mobile and touchTarget or 78
            local padding = mobile and (hasIcon and 40 or 16) or (hasIcon and 44 or 28)
            local cache = data.DockMeasure
            if cache and cache.title == data.Title and cache.icon == hasIcon and cache.minimum == minimum and cache.padding == padding then return cache.width end
            local ok, bounds = pcall(function()
                return TextService:GetTextSize(data.Title, sidebarTextSize, sidebarFont, Vector2.new(10000, 1000))
            end)
            local textWidth = ok and bounds and tonumber(bounds.X) or nil
            if not textWidth or textWidth ~= textWidth or textWidth < 0 then textWidth = #data.Title * sidebarTextSize * 0.6 end
            local width = math.clamp(math.ceil(textWidth) + padding, minimum, 190)
            data.DockMeasure = { title = data.Title, icon = hasIcon, minimum = minimum, padding = padding, width = width }
            return width
        end
        local lastResponsiveCompact, lastResponsiveMobile, lastResponsiveScale, lastTwoColumns
        local function EterniumUI_CanUseTwoColumns(sidebarWidth)
            if not EterniumUI_AllowTwoColumns then return false end
            local width = frame.Size.X.Offset - sidebarWidth
            if (EterniumUI_Window._layoutAutoScale or 1) < 1 then
                local minimum = EterniumUI_PagePadding * 2 + EterniumUI_ColumnGap + math.max(EterniumUI_MinColumnWidth, 300) * 2
                return width >= minimum
            end
            if EterniumUI_Window._compact then return false end
            return width >= EterniumUI_ColumnThreshold
        end
        updateDockLayout = function()
            local width = math.max(1, frame.Size.X.Offset)
            local height = math.max(1, frame.Size.Y.Offset)
            local margin = (EterniumUI_Window._compact or EterniumUI_Window._mobile) and 8 or 12
            local bottomInset = (EterniumUI_Window._compact or EterniumUI_Window._mobile) and 8 or 10
            local actualWidth = math.max(1, width - margin * 2)
            local visualScale = math.max(0.1, tonumber(frame:GetAttribute("EterniumUI_Scale")) or 1)
            local touchTarget = math.clamp(math.ceil(44 / visualScale), 44, 70)
            local tabHeight = EterniumUI_Window._mobile and touchTarget or 40
            dockHeight = tabHeight + 12
            sidebar.Size = UDim2.fromOffset(actualWidth, dockHeight)
            sidebar.Position = UDim2.new(0.5, 0, 1, -bottomInset)
            local top = math.floor((dockHeight - tabHeight) / 2)
            local padding = EterniumUI_Window._mobile and 8 or 7
            padding = math.min(padding, math.floor(actualWidth / 8))
            local moreGap, gap = 8, EterniumUI_Window._mobile and 2 or 4
            local moreWidth = math.min(EterniumUI_Window._mobile and touchTarget or 40, math.max(1, actualWidth - padding * 2 - moreGap - 1))
            slay.Padding = UDim.new(0, gap)
            local baseView = math.max(1, actualWidth - padding * 2 - moreWidth - moreGap)
            local widths = {}
            local fittedIntrinsic = math.max(0, #registry - 1) * gap
            for index, data in ipairs(registry) do
                local tabWidth = measureDockTab(data, touchTarget)
                widths[index] = tabWidth
                fittedIntrinsic = fittedIntrinsic + math.min(tabWidth, baseView)
            end
            local overflow = fittedIntrinsic > baseView
            local iconWidth = EterniumUI_Window._mobile and touchTarget or 42
            local compactWidth = #registry * iconWidth + math.max(0, #registry - 1) * gap
            local iconOnly = overflow and #registry > 0 and compactWidth <= baseView
            if iconOnly then
                overflow = false
                for index = 1, #registry do widths[index] = iconWidth end
                fittedIntrinsic = compactWidth
            end
            local arrowWidth = overflow and (EterniumUI_Window._mobile and touchTarget or 30) or 0
            local minimumView = EterniumUI_Window._mobile and touchTarget or 64
            local showArrows = overflow and baseView - arrowWidth * 2 >= minimumView
            if not showArrows then arrowWidth = 0 end
            dockViewWidth = math.max(1, baseView - arrowWidth * 2)
            local extra = not overflow and not iconOnly and #registry > 0 and math.floor(math.max(0, dockViewWidth - fittedIntrinsic) / #registry) or 0
            dockContentWidth = math.max(0, #registry - 1) * gap
            for index, data in ipairs(registry) do
                local buttonWidth = math.min(190, dockViewWidth, widths[index] + extra)
                data.DockWidth = buttonWidth
                data.DockIconOnly = iconOnly
                local buttonSize = UDim2.fromOffset(buttonWidth, tabHeight)
                if data.Button.Size ~= buttonSize then data.Button.Size = buttonSize end
                if data.PanelButton then
                    local itemSize = UDim2.new(1, 0, 0, EterniumUI_Window._mobile and touchTarget or 42)
                    if data.PanelButton.Size ~= itemSize then data.PanelButton.Size = itemSize end
                end
                updateSidebarTab(data)
                dockContentWidth = dockContentWidth + buttonWidth
            end
            local canvasWidth = math.max(dockViewWidth, dockContentWidth)
            local start = not overflow and math.max(0, (dockViewWidth - dockContentWidth) / 2) or 0
            local x = start
            for _, data in ipairs(registry) do
                data.DockX = x
                x = x + data.DockWidth + gap
            end
            slay.HorizontalAlignment = overflow and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center
            tabsContainer.Position = UDim2.fromOffset(padding + arrowWidth, top)
            tabsContainer.Size = UDim2.fromOffset(dockViewWidth, tabHeight)
            tabsContainer.CanvasSize = UDim2.fromOffset(canvasWidth, tabHeight)
            dockLeft.Visible, dockRight.Visible = showArrows, showArrows
            dockLeft.Position = UDim2.fromOffset(padding, top)
            dockLeft.Size = UDim2.fromOffset(arrowWidth, tabHeight)
            dockRight.Position = UDim2.fromOffset(padding + arrowWidth + dockViewWidth, top)
            dockRight.Size = UDim2.fromOffset(arrowWidth, tabHeight)
            dockMore.Position = UDim2.fromOffset(actualWidth - padding - moreWidth, top)
            dockMore.Size = UDim2.fromOffset(moreWidth, tabHeight)
            scrollDockTo(tabsContainer.CanvasPosition.X)
            if activeData then queueEnsureDock(activeData) end

            content.Position = UDim2.fromOffset(0, EterniumUI_TITLEBAR_HEIGHT)
            content.Size = UDim2.new(1, 0, 1, -(EterniumUI_TITLEBAR_HEIGHT + dockHeight + bottomInset + 8))
            sidebarBackdrop.Position = content.Position
            sidebarBackdrop.Size = content.Size
            sidebarBackdrop.Visible = EterniumUI_Window._sidebarOpen == true
            dockPanel.Visible = EterniumUI_Window._sidebarOpen == true
            local panelWidth = math.max(1, math.min(420, width - 24))
            local panelHeight = math.max(96, math.min(300, height - EterniumUI_TITLEBAR_HEIGHT - dockHeight - bottomInset - 16))
            dockPanel.Size = UDim2.fromOffset(panelWidth, panelHeight)
            dockPanel.Position = UDim2.new(0.5, 0, 1, -(dockHeight + bottomInset + 8))
            local panelHeader = EterniumUI_Window._mobile and touchTarget or 40
            local searchBoxHeight = EterniumUI_Window._mobile and touchTarget or 36
            local searchTop = panelHeader + 4
            local listTop = searchEnabled and (searchTop + searchBoxHeight + 6) or searchTop
            dockPanelTitle.Position = UDim2.fromOffset(16, 0)
            dockPanelTitle.Size = UDim2.new(1, -(panelHeader + 28), 0, panelHeader)
            dockClose.Position = UDim2.new(1, -4, 0, 0)
            dockClose.Size = UDim2.fromOffset(panelHeader, panelHeader)
            dockSearchSurface.Position = UDim2.fromOffset(12, searchTop)
            dockSearchSurface.Size = UDim2.new(1, -24, 0, searchBoxHeight)
            dockList.Position = UDim2.fromOffset(8, listTop)
            dockList.Size = UDim2.new(1, -16, 1, -(listTop + 8))
            dockEmpty.Position = UDim2.fromOffset(12, listTop)
            dockEmpty.Size = UDim2.new(1, -24, 1, -(listTop + 8))
            updateDockArrows()
        end
        local dockLayoutQueued = false
        queueDockLayout = function()
            if dockLayoutQueued then return end
            dockLayoutQueued = true
            task.defer(function()
                dockLayoutQueued = false
                if frame.Parent and not EterniumUI_Destroyed then updateDockLayout() end
            end)
        end
        updateResponsiveLayout = function()
            updateTitleVersion()
            local controlSize = EterniumUI_Window._mobile and 40 or 30
            local controlOffsetY = -controlSize / 2
            local controlSizeUDim = UDim2.fromOffset(controlSize, controlSize)
            exitbtn.Size = controlSizeUDim
            minbtn.Size = controlSizeUDim
            exitbtn.Position = EterniumUI_Window._mobile and UDim2.new(1, -48, 0.5, controlOffsetY) or UDim2.new(1, -40, 0.5, controlOffsetY)
            minbtn.Position = EterniumUI_Window._mobile and UDim2.new(1, -96, 0.5, controlOffsetY) or UDim2.new(1, -76, 0.5, controlOffsetY)
            if compactSearchToggle then
                compactSearchToggle.Position = UDim2.new(1, -(EterniumUI_Window._mobile and 104 or 84), 0.5, 0)
                compactSearchToggle.Size = UDim2.fromOffset(EterniumUI_Window._mobile and 44 or 38, EterniumUI_Window._mobile and 44 or 38)
            end
            updateDockLayout()
            if updateSearchLayout then updateSearchLayout(EterniumUI_Window._compact) end
            local twoColumns = EterniumUI_CanUseTwoColumns(0)
            EterniumUI_Window._twoColumns = twoColumns
            local autoScale = EterniumUI_Window._layoutAutoScale or 1
            if lastResponsiveCompact ~= EterniumUI_Window._compact or lastResponsiveMobile ~= EterniumUI_Window._mobile or lastResponsiveScale ~= autoScale or lastTwoColumns ~= twoColumns then
                lastResponsiveCompact, lastResponsiveMobile, lastResponsiveScale, lastTwoColumns = EterniumUI_Window._compact, EterniumUI_Window._mobile, autoScale, twoColumns
                for _, update in ipairs(EterniumUI_Window._responsiveItems) do update(EterniumUI_Window._compact, twoColumns) end
            end
        end
        function EterniumUI_Window:SetSidebarCollapsed(collapsed, silent)
            if EterniumUI_Destroyed or not frame.Parent then return false, "Window was destroyed" end
            local open = not (collapsed == true)
            if open and self.Minimized then return false, "Window is minimized" end
            if self._sidebarOpen == open then return true end
            self._sidebarOpen = open
            EterniumUI._Internal.EterniumUI_CloseDropdown()
            if not open and UserInputService:GetFocusedTextBox() == dockSearch then dockSearch:ReleaseFocus() end
            if not open and dockSearch.Text ~= "" then dockSearch.Text = "" end
            dockPanel.Visible = open
            dockList.Visible = open
            sidebarBackdrop.Visible = open
            updateDockListFilter()
            return true
        end
        dockMore.Activated:Connect(function() EterniumUI_Window:SetSidebarCollapsed(EterniumUI_Window._sidebarOpen, true) end)
        EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputBegan, function(input)
            if input.KeyCode == Enum.KeyCode.Escape and EterniumUI_Window._sidebarOpen then EterniumUI_Window:SetSidebarCollapsed(true, true) end
        end)
        updateResponsiveLayout()
        if options.SidebarCollapsed == false then EterniumUI_Window:SetSidebarCollapsed(false, true) end
        local lastFrameSize = frame.Size
        frame:GetPropertyChangedSignal("Size"):Connect(function()
            if not frame.Parent then return end
            if EterniumUI_DropdownCurrent and EterniumUI_DropdownCurrent.windowFrame == frame then EterniumUI._Internal.EterniumUI_CloseDropdown() end
            local current = frame.Size
            if current == lastFrameSize then return end
            lastFrameSize = current
            if frame:GetAttribute("EterniumUI_ShrinkBusy") then return end
            local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
            local mobile = EterniumUI._Internal.EterniumUI_MobileViewport(usable)
            local scale = tonumber(frame:GetAttribute("EterniumUI_Scale")) or EterniumUI_Window.UIScale
            local compact = usable.X / scale < 700 or frame.Size.X.Offset < 560
            if compact and not EterniumUI_Window._compact and EterniumUI_Window._sidebarOpen then EterniumUI_Window:SetSidebarCollapsed(true, true) end
            EterniumUI_Window._compact, EterniumUI_Window._mobile = compact, mobile
            updateResponsiveLayout()
        end)

        local function animateSelection(data, active)
            if not data then return end
            data.Active = active
            animateDock(data, "button", data.Button, EterniumUI_Ease.Med, {
                BackgroundColor3 = active and EterniumUI_DockActiveColor() or EterniumUI_Theme.CardHover,
                BackgroundTransparency = active and EterniumUI_DockActiveTransparency() or 1,
            })
            animateDock(data, "label", data.Label, EterniumUI_Ease.Fast, {
                TextColor3 = active and EterniumUI_Theme.Text or EterniumUI_DockMuted(),
            })
            data.IconInitial.TextColor3 = active and EterniumUI_Theme.Accent or EterniumUI_DockMuted()
            if data.Icon then
                animateDock(data, "icon", data.Icon, EterniumUI_Ease.Fast, {
                    ImageColor3 = active and EterniumUI_Theme.Accent or EterniumUI_DockMuted(),
                })
            end
            if data.PanelButton then
                data.PanelButton.BackgroundColor3 = active and EterniumUI_DockActiveColor() or EterniumUI_Theme.CardHover
                data.PanelButton.BackgroundTransparency = active and EterniumUI_DockActiveTransparency() or 1
                data.PanelButton.TextColor3 = active and EterniumUI_Theme.Text or EterniumUI_DockMuted()
            end
        end
        selectTab = function(target)
            if not target then return end
            EterniumUI._Internal.EterniumUI_CloseDropdown()
            local previous = activeData
            if previous ~= target then restoreSearch(previous) end
            activeData = target
            updatePageHeading(target)
            if EterniumUI_Window._sidebarOpen then EterniumUI_Window:SetSidebarCollapsed(true, true) end
            queueEnsureDock(target)
            if previous ~= target then
                if previous then
                    if previous.PageTween then pcall(function() previous.PageTween:Cancel() end); previous.PageTween = nil end
                    previous.Page.Visible = false
                    animateSelection(previous, false)
                end
                target.Page.Visible = true
                if target.PageTween then pcall(function() target.PageTween:Cancel() end) end
                local offset = EterniumUI_ReducedMotion and 0 or 6
                target.Page.Position = UDim2.fromOffset(0, searchHeight + offset)
                local tween = EterniumUI._Internal.EterniumUI_Animate(target.Page, EterniumUI_Ease.Med, {
                    Position = UDim2.fromOffset(0, searchHeight),
                })
                target.PageTween = tween
                tween.Completed:Connect(function()
                    if target.PageTween == tween then target.PageTween = nil end
                end)
                tween:Play()
                animateSelection(target, true)
            end
            applySearch(searchValue:match("%S") ~= nil)
        end

        local isMobile = UserInputService.TouchEnabled
        local setMinimized
        if isMobile then
            fab = Instance.new("Frame")
            fab.Name = "EterniumUI_MobileFab"
            fab.Size = UDim2.fromOffset(60, 60)
            local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
            local columns = math.max(1, math.floor(math.max(1, usable.X - 20) / 70))
            local index = EterniumUI_PreviousCount
            fab.Position = UDim2.new(0, 20 + (index % columns) * 70, 0.5, -30 + math.floor(index / columns) * 70)
            fab.BackgroundColor3 = EterniumUI_Theme.Accent
            fab.BorderSizePixel = 0
            fab.Active = true
            fab.Visible = false
            fab.ZIndex = 200
            fab.Parent = EterniumUI_Gui
            if EterniumUI_PreviousCount > 0 then task.defer(function() if fab.Parent then EterniumUI._Internal.EterniumUI_ClampToViewport(fab) end end) end
            EterniumUI._Internal.EterniumUI_AddStroke(fab, EterniumUI_Theme.Border)
            EterniumUI._Internal.EterniumUI_AddRadius(fab, 30)
            EterniumUI._Internal.EterniumUI_Paint(function() fab.BackgroundColor3 = EterniumUI_Theme.Accent end)

            local fabBtn = Instance.new("TextButton")
            fabBtn.Size = UDim2.new(1, 0, 1, 0)
            fabBtn.BackgroundTransparency = 1
            fabBtn.Text = ""
            fabBtn.Font = EterniumUI_Brand.Font
            fabBtn.TextSize = 28
            fabBtn.TextColor3 = EterniumUI_Theme.Background
            fabBtn.AutoButtonColor = false
            fabBtn.Active = true
            fabBtn.Parent = fab
            EterniumUI._Internal.EterniumUI_Paint(function() fabBtn.TextColor3 = EterniumUI_Theme.Background end)
            local fabLogo = EterniumUI._Internal.EterniumUI_CreateLogo(fabBtn, 36, function() return EterniumUI_Theme.Background end)
            fabLogo.AnchorPoint = Vector2.new(0.5, 0.5)
            fabLogo.Position = UDim2.fromScale(0.5, 0.5)

            local fabDidDrag = false
            fabBtn.Activated:Connect(function()
                if EterniumUI_Window.Minimized and not fabDidDrag then setMinimized(false) end
            end)

            local fabDragging = false
            local fabStartPos = nil
            local fabStartInput = nil
            local fabPointer = nil

            fabBtn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    fabDidDrag = false
                    fabDragging = true
                    fabPointer = input
                    fabStartInput = input.Position
                    fabStartPos = fab.Position
                end
            end)

            EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputChanged, function(input)
                if fabDragging and fabStartInput and fabPointer and ((fabPointer.UserInputType == Enum.UserInputType.Touch and input == fabPointer) or (fabPointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
                    local delta = input.Position - fabStartInput
                    if math.abs(delta.X) + math.abs(delta.Y) > 6 then fabDidDrag = true end
                    fab.Position = UDim2.new(fabStartPos.X.Scale, fabStartPos.X.Offset + delta.X, fabStartPos.Y.Scale, fabStartPos.Y.Offset + delta.Y)
                end
            end)

            local function stopFabDrag(input)
                if fabDragging and (input == fabPointer or (fabPointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
                    fabDragging, fabStartInput, fabPointer = false, nil, nil
                    if fab.Parent then EterniumUI._Internal.EterniumUI_ClampToViewport(fab) end
                end
            end
            fabBtn.InputEnded:Connect(stopFabDrag)
            EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputEnded, stopFabDrag)
        end

        local minimizeVersion = 0
        local function recoverCanvases(version)
            canvasManager:Resume(function()
                return version == minimizeVersion and frame.Parent and not EterniumUI_Window.Minimized
            end)
            if activeData then queueEnsureDock(activeData) end
        end
        local fadeTween, fadeScaleTween, shrinkTween
        local expandedSize, savedVisibility, originalAnchor, shrinkPhase
        local windowScale = frame:FindFirstChild("EterniumUI_WindowScale")

        local function cancelTween(tween)
            if tween then pcall(function() tween:Cancel() end) end
        end

        EterniumUI_Window._cancelScaleTween = function()
            cancelTween(fadeScaleTween)
            fadeScaleTween = nil
            frame:SetAttribute("EterniumUI_ScaleTweening", false)
        end

        local function cancelFade()
            cancelTween(fadeTween)
            EterniumUI_Window._cancelScaleTween()
            fadeTween = nil
        end

        local function setAnchorPreservingTop(anchor)
            local oldAnchor, size, position = frame.AnchorPoint, frame.Size, frame.Position
            local dx, dy = anchor.X - oldAnchor.X, anchor.Y - oldAnchor.Y
            local scale = frame:GetAttribute("EterniumUI_Scale") or 1
            frame.Position = UDim2.new(
                position.X.Scale + size.X.Scale * dx * scale, position.X.Offset + size.X.Offset * dx * scale,
                position.Y.Scale + size.Y.Scale * dy * scale, position.Y.Offset + size.Y.Offset * dy * scale
            )
            frame.AnchorPoint = anchor
        end

        local function restoreShrinkContents()
            if not savedVisibility then return end
            for child, visible in pairs(savedVisibility) do
                if child == frame then
                    frame.BackgroundTransparency = visible
                elseif child == tline and child.Parent == titlebar then
                    child.Visible = visible
                elseif child.Parent == frame then
                    if child:IsA("UIStroke") then child.Enabled = visible else child.Visible = visible end
                end
            end
        end

        local function hideShrinkChild(child)
            if not savedVisibility or child == titlebar then return end
            if child:IsA("UIStroke") then
                if savedVisibility[child] == nil then savedVisibility[child] = child.Enabled end
                child.Enabled = false
            elseif child:IsA("GuiObject") then
                if savedVisibility[child] == nil then savedVisibility[child] = child.Visible end
                child.Visible = false
            end
        end
        local function hideShrinkContents()
            if savedVisibility[frame] == nil then savedVisibility[frame] = frame.BackgroundTransparency end
            frame.BackgroundTransparency = contentSurface.BackgroundTransparency
            for _, child in ipairs(frame:GetChildren()) do hideShrinkChild(child) end
            if savedVisibility[tline] == nil then savedVisibility[tline] = tline.Visible end
            tline.Visible = false
        end
        frame.ChildAdded:Connect(function(child)
            if shrinkPhase then hideShrinkChild(child) end
        end)

        EterniumUI_Window._finishShrink = function()
            if not shrinkPhase then return end
            if windowInteraction.cancel then windowInteraction.cancel() end
            minimizeVersion = minimizeVersion + 1
            cancelTween(shrinkTween)
            shrinkTween = nil
            frame.Size = expandedSize or UDim2.fromOffset(EterniumUI_BaseSize.X, EterniumUI_BaseSize.Y)
            restoreShrinkContents()
            if originalAnchor then setAnchorPreservingTop(originalAnchor) end
            frame:SetAttribute("EterniumUI_ShrinkBusy", false)
            shrinkPhase, savedVisibility, originalAnchor = nil, nil, nil
            updateResponsiveLayout()
            if not EterniumUI_Window.Minimized then recoverCanvases(minimizeVersion) end
        end

        EterniumUI_Window._applyWindowSize = function(width, height)
            if windowInteraction.cancel then windowInteraction.cancel() end
            local target = UDim2.fromOffset(width, height)
            if not shrinkPhase then
                frame.Size = target
                return
            end
            expandedSize = target
            if EterniumUI_Window.Minimized and EterniumUI_Window.MinimizeMode == "shrink" then
                cancelTween(shrinkTween)
                shrinkTween = nil
                local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
                local scale = frame:GetAttribute("EterniumUI_Scale") or 1
                frame.Size = UDim2.fromOffset(width, math.min(EterniumUI_TITLEBAR_HEIGHT, math.max(1, (usable.Y - EterniumUI._Internal.EterniumUI_ViewportMargin(usable, frame)) / scale)))
                hideShrinkContents()
                shrinkPhase = "collapsed"
            else
                EterniumUI_Window._finishShrink()
            end
        end

        EterniumUI_Window._resizeShrinkForViewport = function()
            if not shrinkPhase then return end
            cancelTween(shrinkTween)
            shrinkTween = nil
            local usable = EterniumUI._Internal.EterniumUI_ViewportUsable()
            local scale = frame:GetAttribute("EterniumUI_Scale") or 1
            local margin = EterniumUI._Internal.EterniumUI_ViewportMargin(usable, frame)
            local maxW, maxH = math.max(1, (usable.X - margin) / scale), math.max(1, (usable.Y - margin) / scale)
            local previous = expandedSize or frame.Size
            local autoScale = EterniumUI._Internal.EterniumUI_AutoViewportScale(usable)
            EterniumUI._Internal.EterniumUI_RebaseDesiredSize(frame, autoScale, previous)
            local base = EterniumUI._Internal.EterniumUI_BaseLogicalSize(EterniumUI_BaseSize, autoScale)
            local wantedW = frame:GetAttribute("EterniumUI_UserResized") and (frame:GetAttribute("EterniumUI_DesiredWidth") or previous.X.Offset) or base.X
            local wantedH = frame:GetAttribute("EterniumUI_UserResized") and (frame:GetAttribute("EterniumUI_DesiredHeight") or previous.Y.Offset) or base.Y
            expandedSize = UDim2.fromOffset(math.min(math.max(1, wantedW), maxW), math.min(math.max(1, wantedH), maxH))
            local current, position, anchor = frame.Size, frame.Position, frame.AnchorPoint
            local target = UDim2.fromOffset(expandedSize.X.Offset, math.min(EterniumUI_TITLEBAR_HEIGHT, maxH))
            frame.Position = UDim2.new(
                position.X.Scale + (target.X.Scale - current.X.Scale) * anchor.X * scale,
                position.X.Offset + (target.X.Offset - current.X.Offset) * anchor.X * scale,
                position.Y.Scale + (target.Y.Scale - current.Y.Scale) * anchor.Y * scale,
                position.Y.Offset + (target.Y.Offset - current.Y.Offset) * anchor.Y * scale
            )
            frame.Size = target
            hideShrinkContents()
            shrinkPhase = "collapsed"
        end

        local function applyMinimizeFade(state, version)
            cancelFade()
            local fadeDuration = EterniumUI_ReducedMotion and 0.05 or 0.3
            local fadeInfo = TweenInfo.new(fadeDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
            local function fullScale() return tonumber(frame:GetAttribute("EterniumUI_Scale")) or EterniumUI_Window.UIScale end

            local function finishFade(exiting)
                task.delay(fadeDuration + 0.02, function()
                    if version ~= minimizeVersion or not frame.Parent then return end
                    fadeTween, fadeScaleTween = nil, nil
                    frame:SetAttribute("EterniumUI_ScaleTweening", false)
                    if EterniumUI_Window.MinimizeMode ~= "fade" then return end
                    if exiting and EterniumUI_Window.Minimized then
                        frame.Visible = false
                    elseif not exiting and not EterniumUI_Window.Minimized and frame:GetAttribute("EterniumUI_Moved") then
                        EterniumUI._Internal.EterniumUI_ClampToViewport(frame)
                    end
                end)
            end

            if state then

                frame.Visible = true
                frame:SetAttribute("EterniumUI_FadeFactor", 0.92)
                frame:SetAttribute("EterniumUI_ScaleTweening", true)
                fadeTween = EterniumUI._Internal.EterniumUI_Animate(frame, fadeInfo, { GroupTransparency = 1 })
                fadeScaleTween = EterniumUI._Internal.EterniumUI_Animate(windowScale, fadeInfo, { Scale = fullScale() * 0.92 })
                fadeTween:Play()
                fadeScaleTween:Play()
                finishFade(true)
                return
            end

            local function restoreAtFullScale(normalize)
                if version ~= minimizeVersion or not frame.Parent or EterniumUI_Window.Minimized then return end
                if normalize then

                    frame.Visible = false
                    frame.GroupTransparency = 1
                    windowScale.Scale = fullScale()
                end
                frame:SetAttribute("EterniumUI_FadeFactor", 1)
                frame:SetAttribute("EterniumUI_ScaleTweening", false)
                frame.Visible = true
                recoverCanvases(version)
                fadeTween = EterniumUI._Internal.EterniumUI_Animate(frame, fadeInfo, { GroupTransparency = 0 })
                fadeTween:Play()
                finishFade(false)
            end

            local scaleDiff = math.abs(windowScale.Scale - fullScale())
            if frame.Visible and frame.GroupTransparency < 0.9999 and scaleDiff > 0.000001 then

                local prepareDuration = EterniumUI_ReducedMotion and 0.02 or 0.06
                frame:SetAttribute("EterniumUI_FadeFactor", windowScale.Scale / fullScale())
                frame:SetAttribute("EterniumUI_ScaleTweening", true)
                fadeTween = EterniumUI._Internal.EterniumUI_Animate(frame, TweenInfo.new(prepareDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), { GroupTransparency = 1 })
                fadeTween:Play()
                task.delay(prepareDuration, function() restoreAtFullScale(true) end)
            elseif frame.Visible and scaleDiff <= 0.000001 then

                restoreAtFullScale(false)
            else
                restoreAtFullScale(true)
            end
        end

        local function applyMinimizeShrink(state, version)
            cancelTween(shrinkTween)
            shrinkTween = nil
            if state then
                if not shrinkPhase then
                    expandedSize = frame.Size
                    originalAnchor = frame.AnchorPoint
                    savedVisibility = {}
                    frame:SetAttribute("EterniumUI_ShrinkBusy", true)
                    setAnchorPreservingTop(Vector2.new(originalAnchor.X, 0))
                end
                shrinkPhase = "shrinking"
                hideShrinkContents()
                local current = frame.Size
                local target = UDim2.new(current.X.Scale, current.X.Offset, 0, EterniumUI_TITLEBAR_HEIGHT)
                shrinkTween = EterniumUI._Internal.EterniumUI_Animate(frame, EterniumUI_Ease.Slow, { Size = target })
                shrinkTween:Play()
                task.delay(EterniumUI_ReducedMotion and 0.07 or 0.34, function()
                    if version == minimizeVersion and frame.Parent and EterniumUI_Window.Minimized and EterniumUI_Window.MinimizeMode == "shrink" then
                        shrinkTween = nil
                        shrinkPhase = "collapsed"
                    end
                end)
            else
                hideShrinkContents()
                shrinkPhase = "restoring"
                shrinkTween = EterniumUI._Internal.EterniumUI_Animate(frame, EterniumUI_Ease.Slow, { Size = expandedSize or UDim2.fromOffset(EterniumUI_BaseSize.X, EterniumUI_BaseSize.Y) })
                shrinkTween:Play()
                task.delay(EterniumUI_ReducedMotion and 0.07 or 0.34, function()
                    if version ~= minimizeVersion or not frame.Parent or EterniumUI_Window.Minimized or EterniumUI_Window.MinimizeMode ~= "shrink" then return end
                    shrinkTween = nil
                    restoreShrinkContents()
                    if windowInteraction.cancel then windowInteraction.cancel() end
                    if originalAnchor then setAnchorPreservingTop(originalAnchor) end
                    frame:SetAttribute("EterniumUI_ShrinkBusy", false)
                    shrinkPhase, savedVisibility, originalAnchor = nil, nil, nil
                    updateResponsiveLayout()
                    recoverCanvases(version)
                    if frame:GetAttribute("EterniumUI_Moved") then
                        task.defer(function() if frame.Parent and not EterniumUI_Window.Minimized then EterniumUI._Internal.EterniumUI_ClampToViewport(frame) end end)
                    end
                end)
            end
        end

        setMinimized = function(state)
            if not frame.Parent or EterniumUI_Window.Minimized == state then return end
            if state and type(EterniumUI_Window._SaveWindowPosition) == "function" then
                pcall(EterniumUI_Window._SaveWindowPosition, EterniumUI_Window)
            end
            if windowInteraction.cancel then windowInteraction.cancel() end
            minimizeVersion = minimizeVersion + 1
            local version = minimizeVersion
            EterniumUI._Internal.EterniumUI_CloseDropdown(true)
            if state and EterniumUI_Window._sidebarOpen then EterniumUI_Window:SetSidebarCollapsed(true, true) end
            if state then
                cancelEnsureDock()
                canvasManager:Suspend()
                local focused = UserInputService:GetFocusedTextBox()
                if focused then focused:ReleaseFocus() end
            end
            EterniumUI_Window.Minimized = state
            if not state then canvasManager:WatchRestoration() end
            if isMobile and fab then fab.Visible = state end
            if EterniumUI_Window.MinimizeMode == "shrink" then
                updateTitleVersion()
                if updateSearchLayout then updateSearchLayout(EterniumUI_Window._compact) end
                cancelFade()
                frame.Visible = true
                frame.GroupTransparency = 0
                frame:SetAttribute("EterniumUI_FadeFactor", 1)
                windowScale.Scale = tonumber(frame:GetAttribute("EterniumUI_Scale")) or EterniumUI_Window.UIScale
                applyMinimizeShrink(state, version)
            else
                applyMinimizeFade(state, version)
            end
        end

        local function setMinHovered(hovered)
            minHovered = hovered
            EterniumUI._Internal.EterniumUI_Animate(minbtn, EterniumUI_Ease.Fast, { BackgroundTransparency = hovered and 0 or 1 }):Play()
            cancelTween(minIconTween)
            minIconTween = EterniumUI._Internal.EterniumUI_Animate(minicon, EterniumUI_Ease.Fast, { BackgroundColor3 = hovered and EterniumUI_Theme.Text or EterniumUI_Theme.TextDim })
            minIconTween:Play()
        end
        exitbtn.MouseEnter:Connect(function()
            exitHovered = true
            EterniumUI._Internal.EterniumUI_Animate(exitbtn, EterniumUI_Ease.Fast, { BackgroundTransparency = 0 }):Play()
            EterniumUI._Internal.EterniumUI_Animate(EterniumUI._Internal.EterniumUI_ButtonIcon(exitbtn), EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_Theme.Error }):Play()
        end)
        exitbtn.MouseLeave:Connect(function()
            exitHovered = false
            EterniumUI._Internal.EterniumUI_Animate(exitbtn, EterniumUI_Ease.Fast, { BackgroundTransparency = 1 }):Play()
            EterniumUI._Internal.EterniumUI_Animate(EterniumUI._Internal.EterniumUI_ButtonIcon(exitbtn), EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_Theme.TextDim }):Play()
        end)
        local exitConfirmationOpen = false
        exitbtn.Activated:Connect(function()
            if exitConfirmationOpen or EterniumUI_Destroyed then return end
            exitConfirmationOpen = true
            EterniumUI:Notify({
                _TitleKey = "ExitTitle",
                _ContentKey = "ExitMessage",
                Style = "Warning",
                Duration = 0,
                Buttons = {
                    {
                        Title = EterniumUI_Locale.Confirm,
                        _TitleKey = "Confirm",
                        Callback = function()
                            if EterniumUI_Window._SaveWindowPosition then
                                pcall(EterniumUI_Window._SaveWindowPosition, EterniumUI_Window)
                            end
                            if type(EterniumUI._EterniumShutdown) == "function" then
                                pcall(EterniumUI._EterniumShutdown)
                            end
                            EterniumUI:Destroy()
                        end,
                    },
                    { Title = EterniumUI_Locale.Cancel, _TitleKey = "Cancel", Callback = function() end },
                },
                OnClose = function()
                    exitConfirmationOpen = false
                end,
            })
        end)

        minbtn.MouseEnter:Connect(function() setMinHovered(true) end)
        minbtn.MouseLeave:Connect(function() setMinHovered(false) end)
        minbtn.Activated:Connect(function() setMinimized(not EterniumUI_Window.Minimized) end)

        EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.InputBegan, function(input, processed)
            if processed or EterniumUI_CapturingKeybind or EterniumUI_LastCaptureInput == input or UserInputService:GetFocusedTextBox() then return end
            if input.KeyCode == EterniumUI_MinKey and EterniumUI._Internal.EterniumUI_CurrentModifiers(input.KeyCode) == EterniumUI_MinMods then setMinimized(not EterniumUI_Window.Minimized) end
        end)

        local titleControls = { exitbtn, minbtn }
        if compactSearchToggle then table.insert(titleControls, compactSearchToggle) end
        EterniumUI._Internal.EterniumUI_MakeDraggable(frame, titlebar, windowInteraction, titleControls)
        EterniumUI._Internal.EterniumUI_MakeResizable(frame, titlebar, windowInteraction, titleControls, EterniumUI_BaseSize)
        pcall(function()
            EterniumUI._Internal.EterniumUI_ConnectGlobal(UserInputService.WindowFocusReleased, function()
                if windowInteraction.cancel then windowInteraction.cancel() end
                if EterniumUI_CapturingKeybind and EterniumUI_CapturingKeybind._cancelCapture then EterniumUI_CapturingKeybind._cancelCapture() end
            end)
        end)

        local EterniumUI_InlineTextWidths = setmetatable({}, { __mode = "k" })
        local function EterniumUI_MeasureInlineText(text, size, font)
            text = tostring(text or "")
            local ok, bounds = pcall(function()
                return TextService:GetTextSize(text, size, font, Vector2.new(100000, 1000))
            end)
            local measured = ok and bounds and tonumber(bounds.X)
            return measured and (measured > 0 or text == "") and measured or #text * size * 0.6
        end
        local function EterniumUI_InlineLabelWidth(label)
            if not label then return 0 end
            local text = tostring(label.Text or "")
            local cached = EterniumUI_InlineTextWidths[label]
            if not cached or cached.text ~= text or cached.size ~= label.TextSize or cached.font ~= label.Font then
                cached = { text = text, size = label.TextSize, font = label.Font,
                    width = EterniumUI_MeasureInlineText(text, label.TextSize, label.Font) }
                EterniumUI_InlineTextWidths[label] = cached
            end
            return cached.width
        end
        local function EterniumUI_InlineRowFits(row, title, description, titleShare)
            local width = row.AbsoluteSize.X / EterniumUI_Canvas.FrameVisualScale(frame)
            if width < 400 then return false end
            local available = width * (titleShare or 0.6) - 22
            return EterniumUI_InlineLabelWidth(title) <= available and EterniumUI_InlineLabelWidth(description) <= available
        end

        local function EterniumUI_ResponsiveSlider(data, row, title, value, track, cap, editButton, samples, getEditor)
            local reservedValueWidth = 0
            for _, text in ipairs(samples) do
                reservedValueWidth = math.max(reservedValueWidth, EterniumUI_MeasureInlineText(text, value.TextSize, value.Font))
            end
            local updating = false
            local lastWidth, lastMobile, lastValueWidth, lastTitleWidth
            local function update()
                if updating or canvasManager.suspended or not row.Parent then return end
                updating = true
                local width = row.AbsoluteSize.X / EterniumUI_Canvas.FrameVisualScale(frame)
                local mobile = EterniumUI_Window._mobile == true
                local valueWidth = math.max(44, math.ceil(math.max(reservedValueWidth, EterniumUI_InlineLabelWidth(value))) + 2)
                local measuredTitle = EterniumUI_InlineLabelWidth(title)
                if width == lastWidth and mobile == lastMobile and valueWidth == lastValueWidth and measuredTitle == lastTitleWidth then
                    updating = false
                    return
                end
                lastWidth, lastMobile, lastValueWidth, lastTitleWidth = width, mobile, valueWidth, measuredTitle
                local trackWidth = math.min(180, math.max(mobile and 112 or 96, math.floor(math.max(0, width - 28) * 0.34)))
                local trackX = width - EterniumUI_Visual.RowInset - valueWidth - 12 - trackWidth
                local titleWidth = trackX - EterniumUI_Visual.RowInset - 12
                local inline = width >= 320 and titleWidth >= math.max(64, measuredTitle)
                local height = inline and (mobile and 52 or EterniumUI_Visual.RowHeight) or (mobile and 72 or 64)
                if row.Size.Y.Offset ~= height then row.Size = UDim2.new(1, 0, 0, height) end
                if inline then
                    title.Position = UDim2.fromOffset(EterniumUI_Visual.RowInset, 0)
                    title.Size = UDim2.new(0, titleWidth, 1, 0)
                    value.AnchorPoint = Vector2.new(1, 0.5)
                    value.Position = UDim2.new(1, -EterniumUI_Visual.RowInset, 0.5, 0)
                    value.Size = UDim2.fromOffset(valueWidth, 20)
                    track.Position = UDim2.new(0, trackX, 0.5, -3)
                    track.Size = UDim2.fromOffset(trackWidth, 6)
                    cap.AnchorPoint = Vector2.new(0, 0.5)
                    cap.Position = UDim2.new(0, trackX, 0.5, 0)
                    cap.Size = UDim2.fromOffset(trackWidth, mobile and 44 or 34)
                    if editButton then
                        editButton.AnchorPoint = Vector2.new(1, 0.5)
                        editButton.Position = UDim2.new(1, -EterniumUI_Visual.RowInset, 0.5, 0)
                        editButton.Size = UDim2.fromOffset(valueWidth, mobile and 44 or 36)
                    end
                else
                    local titleShare = editButton and 0.6 or 0.55
                    title.Position = UDim2.fromOffset(EterniumUI_Visual.RowInset, 11)
                    title.Size = UDim2.new(titleShare, -22, 0, 16)
                    value.AnchorPoint = Vector2.new(1, 0)
                    value.Position = UDim2.new(1, -EterniumUI_Visual.RowInset, 0, 9)
                    value.Size = UDim2.new(1 - titleShare, -14, 0, 20)
                    track.Position = UDim2.fromOffset(EterniumUI_Visual.RowInset, mobile and 43 or 41)
                    track.Size = UDim2.new(1, -2 * EterniumUI_Visual.RowInset, 0, 6)
                    cap.AnchorPoint = Vector2.new(0, 0)
                    cap.Position = UDim2.fromOffset(EterniumUI_Visual.RowInset, mobile and 24 or 27)
                    cap.Size = UDim2.new(1, -2 * EterniumUI_Visual.RowInset, 0, mobile and 44 or 34)
                    if editButton then
                        editButton.AnchorPoint = Vector2.new(1, 0)
                        editButton.Position = UDim2.new(1, -EterniumUI_Visual.RowInset, 0, 0)
                        editButton.Size = UDim2.new(1 - titleShare, -14, 0, 36)
                    end
                end
                local editor = getEditor and getEditor()
                if editor and editor.Parent then
                    editor.AnchorPoint, editor.Position, editor.Size = value.AnchorPoint, value.Position, value.Size
                end
                updating = false
            end
            registerResponsive(data, update)
            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
            title:GetPropertyChangedSignal("Text"):Connect(update)
            value:GetPropertyChangedSignal("Text"):Connect(update)
            update()
        end

        local function EterniumUI_ResponsiveRow(data, row, title, description, control)
            local lastMode, lastMobile
            local function update(compact)
                if canvasManager.suspended or not row.Parent then return end
                local hasDescription = description ~= nil
                local mobile = EterniumUI_Window._mobile
                local width = row.AbsoluteSize.X / EterniumUI_Canvas.FrameVisualScale(frame)
                local narrow = width > 0 and width < 320
                local inline = (compact or mobile) and (EterniumUI_Window._layoutAutoScale or 1) < 1 and EterniumUI_InlineRowFits(row, title, description)
                local mode = inline and 1 or ((compact or mobile or narrow) and 2 or 3)
                if mode == lastMode and mobile == lastMobile then return end
                lastMode, lastMobile = mode, mobile
                if inline then
                    row.Size = UDim2.new(1, 0, 0, mobile and 52 or EterniumUI_Visual.RowHeight)
                    title.Position = UDim2.fromOffset(14, hasDescription and 9 or 0)
                    title.Size = UDim2.new(0.6, -22, hasDescription and 0 or 1, hasDescription and 16 or 0)
                    if description then description.Size = UDim2.new(0.6, -22, 0, 14) end
                    control.AnchorPoint = Vector2.new(1, 0.5)
                    control.Position = UDim2.new(1, -14, 0.5, 0)
                    control.Size = UDim2.new(0.4, -14, 0, mobile and 44 or 28)
                elseif compact or mobile or narrow then
                    row.Size = UDim2.new(1, 0, 0, (hasDescription and 92 or 76) + (mobile and 8 or 0))
                    title.Position = UDim2.fromOffset(14, hasDescription and 9 or 5)
                    title.Size = UDim2.new(1, -28, 0, hasDescription and 16 or 22)
                    if description then description.Size = UDim2.new(1, -28, 0, 14) end
                    control.AnchorPoint = Vector2.new(0, 0)
                    control.Position = UDim2.fromOffset(14, hasDescription and 50 or 34)
                    control.Size = UDim2.new(1, -28, 0, mobile and 44 or 36)
                else
                    row.Size = UDim2.new(1, 0, 0, mobile and 52 or EterniumUI_Visual.RowHeight)
                    title.Position = UDim2.fromOffset(14, hasDescription and 9 or 0)
                    title.Size = UDim2.new(0.6, -22, hasDescription and 0 or 1, hasDescription and 16 or 0)
                    if description then description.Size = UDim2.new(0.6, -22, 0, 14) end
                    control.AnchorPoint = Vector2.new(1, 0.5)
                    control.Position = UDim2.new(1, -14, 0.5, 0)
                    control.Size = UDim2.new(0.4, -14, 0, 28)
                end
            end
            registerResponsive(data, update)
            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                update(EterniumUI_Window._compact)
            end)
            title:GetPropertyChangedSignal("Text"):Connect(function()
                if EterniumUI_Window._mobile or EterniumUI_Window._compact then update(EterniumUI_Window._compact) end
            end)
            if description then description:GetPropertyChangedSignal("Text"):Connect(function()
                if EterniumUI_Window._mobile or EterniumUI_Window._compact then update(EterniumUI_Window._compact) end
            end) end
            update(EterniumUI_Window._compact)
        end

        local function EterniumUI_ValidateFlag(flag)
            if flag == nil or flag == false then return end
            if type(flag) ~= "string" or flag == "" then error("[Eternium UI] Flag must be a non-empty string", 3) end
            if flag == "_meta" then error("[Eternium UI] Flag _meta is reserved for configuration metadata", 3) end
            if EterniumUI_Window._elementFlags[flag] then error("[Eternium UI] Duplicate Flag: " .. flag, 3) end
        end

        function EterniumUI_Window:AddTab(opt)
            opt = opt or {}
            local tabTitle = opt.Title or "Tab"
            local tabIcon = opt.Icon
            local data = { SearchItems = {}, SearchSections = {}, SectionRows = {}, ResponsiveItems = {} }
            local tab = {}

            local btn = Instance.new("TextButton")
            btn.Name = "EterniumUI_DockTab"
            btn.Size = UDim2.fromOffset(78, 40)
            btn.ZIndex = 23
            btn.BackgroundColor3 = EterniumUI_Theme.CardHover
            btn.BackgroundTransparency = 1
            btn.ClipsDescendants = true
            btn.Text = ""
            btn.AutoButtonColor = false
            btn.Parent = tabsContainer
            EterniumUI._Internal.EterniumUI_AddRadius(btn, 8)

            local iconInitial = Instance.new("TextLabel")
            iconInitial.Name = "EterniumUI_TabIconInitial"
            iconInitial.ZIndex = 24
            iconInitial.Size = UDim2.fromOffset(28, 28)
            iconInitial.BackgroundTransparency = 1
            iconInitial.Font = sidebarFont
            iconInitial.TextSize = math.max(12, sidebarTextSize - 1)
            iconInitial.TextXAlignment = Enum.TextXAlignment.Center
            iconInitial.TextYAlignment = Enum.TextYAlignment.Center
            iconInitial.TextColor3 = EterniumUI_DockMuted()
            iconInitial.Text = ""
            iconInitial.Visible = false
            iconInitial.Parent = btn

            local iconLbl = nil
            local iconOffset = 18
            if tabIcon then
                iconLbl = EterniumUI._Internal.EterniumUI_CreateIcon(btn, tabIcon, 18)
                if iconLbl then
                    iconLbl.Position = UDim2.new(0, 20, 0.5, -9)
                    iconLbl.ZIndex = 24
                    iconLbl.ImageColor3 = EterniumUI_DockMuted()
                    iconOffset = 44
                end
            end

            local lbl = Instance.new("TextLabel")
            lbl.ZIndex = 24
            lbl.Position = UDim2.fromOffset(iconOffset, 0)
            lbl.Size = UDim2.new(1, -(iconOffset + 6), 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = EterniumUI._Internal.EterniumUI_NormalizeText(tabTitle)
            lbl.Font = sidebarFont
            lbl.TextSize = sidebarTextSize
            lbl.TextColor3 = EterniumUI_DockMuted()
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextTruncate = Enum.TextTruncate.AtEnd
            lbl.Parent = btn

            data.Button = btn; data.Label = lbl; data.Page = nil; data.Icon = iconLbl
            data.IconInitial = iconInitial; data.Active = false; data.Title = EterniumUI._Internal.EterniumUI_NormalizeText(tabTitle)
            data.DockSearchText = EterniumUI._Internal.EterniumUI_SearchText(data.Title .. " " .. EterniumUI._Internal.EterniumUI_SearchOriginal(tabTitle))
            local panelButton = Instance.new("TextButton")
            panelButton.Name = "EterniumUI_DockItem"
            panelButton.Size = UDim2.new(1, 0, 0, 42)
            panelButton.BackgroundColor3 = EterniumUI_Theme.CardHover
            panelButton.BackgroundTransparency = 1
            panelButton.BorderSizePixel = 0
            panelButton.Text = data.Title
            panelButton.Font = sidebarFont
            panelButton.TextSize = sidebarTextSize
            panelButton.TextColor3 = EterniumUI_DockMuted()
            panelButton.TextXAlignment = Enum.TextXAlignment.Left
            panelButton.TextTruncate = Enum.TextTruncate.AtEnd
            panelButton.AutoButtonColor = false
            panelButton.ZIndex = 17
            panelButton.Parent = dockList
            local panelButtonPadding = Instance.new("UIPadding")
            panelButtonPadding.PaddingLeft = UDim.new(0, 12)
            panelButtonPadding.PaddingRight = UDim.new(0, 12)
            panelButtonPadding.Parent = panelButton
            EterniumUI._Internal.EterniumUI_AddRadius(panelButton, 8)
            data.PanelButton = panelButton
            panelButton.Activated:Connect(function() selectTab(data) end)
            panelButton.MouseEnter:Connect(function()
                if not data.Active then
                    EterniumUI._Internal.EterniumUI_Animate(panelButton, EterniumUI_Ease.Fast, { BackgroundTransparency = 0.45, TextColor3 = EterniumUI_Theme.Text }):Play()
                end
            end)
            panelButton.MouseLeave:Connect(function()
                if not data.Active then
                    EterniumUI._Internal.EterniumUI_Animate(panelButton, EterniumUI_Ease.Fast, { BackgroundTransparency = 1, TextColor3 = EterniumUI_DockMuted() }):Play()
                end
            end)

            EterniumUI._Internal.EterniumUI_Paint(function()
                cancelDockAnimations(data)
                btn.BackgroundColor3 = data.Active and EterniumUI_DockActiveColor() or EterniumUI_Theme.CardHover
                btn.BackgroundTransparency = data.Active and EterniumUI_DockActiveTransparency() or 1
                iconInitial.TextColor3 = data.Active and EterniumUI_Theme.Accent or EterniumUI_DockMuted()
                lbl.TextColor3 = data.Active and EterniumUI_Theme.Text or EterniumUI_DockMuted()
                if iconLbl and iconLbl:IsA("ImageLabel") then
                    iconLbl.ImageColor3 = data.Active and EterniumUI_Theme.Accent or EterniumUI_DockMuted()
                end
                panelButton.BackgroundColor3 = data.Active and EterniumUI_DockActiveColor() or EterniumUI_Theme.CardHover
                panelButton.BackgroundTransparency = data.Active and EterniumUI_DockActiveTransparency() or 1
                panelButton.TextColor3 = data.Active and EterniumUI_Theme.Text or EterniumUI_DockMuted()
            end, btn)

            local page = Instance.new("ScrollingFrame")
            page.Position = UDim2.fromOffset(0, searchHeight)
            page.Size = UDim2.new(1, 0, 1, -searchHeight)
            page.BackgroundTransparency = 1
            page.BorderSizePixel = 0
            page.ScrollBarThickness = 3
            page.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover
            EterniumUI._Internal.EterniumUI_Paint(function() page.ScrollBarImageColor3 = EterniumUI_Theme.BorderHover end)
            page.CanvasSize = UDim2.new(0, 0, 0, 0)
            page.AutomaticCanvasSize = Enum.AutomaticSize.None
            page.ScrollingDirection = Enum.ScrollingDirection.Y
            page.Visible = false
            page.Parent = content
            data.Page = page
            local elementParent = page
            local play = Instance.new("UIListLayout")
            play.Padding = UDim.new(0, 8); play.SortOrder = Enum.SortOrder.LayoutOrder; play.Parent = page
            local ppad = Instance.new("UIPadding")
            ppad.PaddingTop = UDim.new(0, EterniumUI_HeaderGap); ppad.PaddingBottom = UDim.new(0, 16)
            ppad.PaddingLeft = UDim.new(0, EterniumUI_PagePadding); ppad.PaddingRight = UDim.new(0, EterniumUI_PagePadding); ppad.Parent = page
            canvasManager:Register(page, play, ppad)
            page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                if EterniumUI_DropdownCurrent and EterniumUI_DropdownCurrent.trigger and EterniumUI_DropdownCurrent.trigger:IsDescendantOf(page) then EterniumUI._Internal.EterniumUI_CloseDropdown() end
            end)
            local function addSearchItem(row, section)
                local item = { row = row, section = section }
                if data.Searching then item.originalVisible = row.Visible end
                table.insert(data.SearchItems, item)
                EterniumUI_SearchRefresh[row] = queueSearch
                queueSearch()
                return item
            end
            EterniumUI_SearchParents[page] = function(child)
                if child:GetAttribute("EterniumUI_Section") then
                    local group = { header = child }
                    if data.Searching then group.originalHeader = child.Visible end
                    data._lastSearchSection = group
                    table.insert(data.SearchSections, group)
                    EterniumUI_SearchRefresh[child] = queueSearch
                    queueSearch()
                elseif child.Name == "EterniumUI_SectionBody" and data._lastSearchSection then
                    local group = data._lastSearchSection
                    group.body = child
                    if data.Searching then group.originalBody = child.Visible end
                    EterniumUI_SearchParents[child] = function(row) addSearchItem(row, group) end
                    queueSearch()
                else
                    addSearchItem(child, nil)
                end
            end

            table.insert(registry, data)
            btn.LayoutOrder = #registry
            panelButton.LayoutOrder = #registry
            updateSidebarTab(data)
            queueDockLayout()
            updateDockListFilter()
            if iconLbl then
                iconLbl:GetPropertyChangedSignal("Image"):Connect(function()
                    if not EterniumUI_Destroyed and iconLbl.Parent then updateSidebarTab(data); queueDockLayout() end
                end)
            end
            EterniumUI._Internal.EterniumUI_BindLocaleRefresh(btn, function()
                data.Title = EterniumUI._Internal.EterniumUI_NormalizeText(tabTitle)
                data.DockSearchText = EterniumUI._Internal.EterniumUI_SearchText(data.Title .. " " .. EterniumUI._Internal.EterniumUI_SearchOriginal(tabTitle))
                panelButton.Text = data.Title
                updateSidebarTab(data)
                queueDockLayout()
                updateDockListFilter()
                if data.Active then updatePageHeading(data) end
                queueSearch()
            end)

            btn.MouseEnter:Connect(function()
                if not data.Active then
                    animateDock(data, "button", btn, EterniumUI_Ease.Fast, { BackgroundColor3 = EterniumUI_Theme.CardHover, BackgroundTransparency = 0.7 + EterniumUI_GlobalTransparency * 0.15 })
                    animateDock(data, "label", lbl, EterniumUI_Ease.Fast, { TextColor3 = EterniumUI_Theme.Text })
                    iconInitial.TextColor3 = EterniumUI_Theme.Text
                    if iconLbl and iconLbl:IsA("ImageLabel") then
                        animateDock(data, "icon", iconLbl, EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_Theme.Text })
                    end
                end
            end)
            btn.MouseLeave:Connect(function()
                if not data.Active then
                    animateDock(data, "button", btn, EterniumUI_Ease.Fast, { BackgroundTransparency = 1 })
                    animateDock(data, "label", lbl, EterniumUI_Ease.Fast, { TextColor3 = EterniumUI_DockMuted() })
                    iconInitial.TextColor3 = EterniumUI_DockMuted()
                    if iconLbl and iconLbl:IsA("ImageLabel") then
                        animateDock(data, "icon", iconLbl, EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_DockMuted() })
                    end
                end
            end)
            btn.Activated:Connect(function() selectTab(data) end)
            if #registry == 1 then selectTab(data) end

            local sectionRow
            local function addSectionBlock()
                if not sectionRow then
                    local container = Instance.new("Frame")
                    container.Name = "EterniumUI_SectionGrid"
                    container.Size = UDim2.new(1, 0, 0, 0)
                    container.AutomaticSize = Enum.AutomaticSize.Y
                    container.BackgroundTransparency = 1
                    EterniumUI._Internal.EterniumUI_LayoutChild(page, container, true)
                    local layout = Instance.new("UIListLayout")
                    layout.FillDirection = Enum.FillDirection.Horizontal
                    layout.Padding = UDim.new(0, EterniumUI_ColumnGap)
                    layout.SortOrder = Enum.SortOrder.LayoutOrder
                    layout.Parent = container
                    local function makeColumn(name, order)
                        local column = Instance.new("Frame")
                        column.Name = name
                        column.LayoutOrder = order
                        column.Size = UDim2.new(1, 0, 0, 0)
                        column.AutomaticSize = Enum.AutomaticSize.Y
                        column.BackgroundTransparency = 1
                        column.Parent = container
                        local stack = Instance.new("UIListLayout")
                        stack.FillDirection = Enum.FillDirection.Vertical
                        stack.Padding = UDim.new(0, EterniumUI_ColumnGap)
                        stack.SortOrder = Enum.SortOrder.LayoutOrder
                        stack.Parent = column
                        return column
                    end
                    local left = makeColumn("EterniumUI_SectionColumnLeft", 1)
                    local right = makeColumn("EterniumUI_SectionColumnRight", 2)
                    right.Visible = false
                    local group = { container = container, layout = layout, left = left, right = right, slots = {}, split = false, visibleCount = 0 }
                    table.insert(data.SectionRows, group)
                    local function updateColumns(compact, twoColumns)
                        local visibleCount = 0
                        for _, slot in ipairs(group.slots) do
                            if slot.Visible then visibleCount = visibleCount + 1 end
                        end
                        local split = twoColumns and visibleCount > 1
                        group.visibleCount = visibleCount
                        group.split = split
                        local leftSize = split and UDim2.new(0.5, -EterniumUI_ColumnGap / 2, 0, 0) or UDim2.new(1, 0, 0, 0)
                        local rightSize = UDim2.new(0.5, -EterniumUI_ColumnGap / 2, 0, 0)
                        if left.Size ~= leftSize then left.Size = leftSize end
                        if right.Size ~= rightSize then right.Size = rightSize end
                        if right.Visible ~= split then right.Visible = split end
                        local visibleIndex = 0
                        for index, slot in ipairs(group.slots) do
                            if slot.Visible then visibleIndex = visibleIndex + 1 end
                            local target = split and slot.Visible and visibleIndex % 2 == 0 and right or left
                            if slot.Parent ~= target then slot.Parent = target end
                            if slot.LayoutOrder ~= index then slot.LayoutOrder = index end
                            local narrow = split and slot.Visible
                            if slot:GetAttribute("EterniumUI_ColumnNarrow") ~= narrow then slot:SetAttribute("EterniumUI_ColumnNarrow", narrow) end
                        end
                    end
                    group.firstResponsive = #data.ResponsiveItems + 1
                    group.update = updateColumns
                    registerResponsive(data, updateColumns)
                    sectionRow = group
                end
                local slot = Instance.new("Frame")
                slot.Name = "EterniumUI_SectionBlock"
                slot.Size = UDim2.new(1, 0, 0, 0)
                slot.AutomaticSize = Enum.AutomaticSize.Y
                slot.BackgroundColor3 = EterniumUI_Theme.Card
                slot.BorderSizePixel = 0
                EterniumUI._Internal.EterniumUI_LayoutChild(sectionRow.left, slot, true)
                EterniumUI._Internal.EterniumUI_AddRadius(slot, "Theme")
                EterniumUI._Internal.EterniumUI_AddStroke(slot, EterniumUI_Theme.Border)
                EterniumUI._Internal.EterniumUI_RegTrans(slot, EterniumUI_TransparencyStrength)
                EterniumUI._Internal.EterniumUI_Paint(function() slot.BackgroundColor3 = EterniumUI_Theme.Card end, slot)
                local layout = Instance.new("UIListLayout")
                layout.Padding = UDim.new(0, 0)
                layout.SortOrder = Enum.SortOrder.LayoutOrder
                layout.Parent = slot
                EterniumUI_SearchParents[slot] = EterniumUI_SearchParents[page]
                table.insert(sectionRow.slots, slot)
                if not data.Searching and #sectionRow.slots > 2 and sectionRow.visibleCount == #sectionRow.slots - 1 then
                    local index = #sectionRow.slots
                    local target = sectionRow.split and index % 2 == 0 and sectionRow.right or sectionRow.left
                    if slot.Parent ~= target then slot.Parent = target end
                    slot.LayoutOrder = index
                    slot:SetAttribute("EterniumUI_ColumnNarrow", sectionRow.split)
                    sectionRow.visibleCount = index
                else
                    local wasSplit = sectionRow.split
                    sectionRow.update(EterniumUI_Window._compact, EterniumUI_Window._twoColumns)
                    if wasSplit ~= sectionRow.split then
                        for i = sectionRow.firstResponsive + 1, #data.ResponsiveItems do
                            data.ResponsiveItems[i](EterniumUI_Window._compact, EterniumUI_Window._twoColumns)
                        end
                    end
                end
                return slot
            end

            function tab:AddSection(o)
                o = o or {}
                local caseStyle = type(o.TextCase) == "string" and o.TextCase:lower() or sectionTextCase
                local caseTransform = (caseStyle == "upper" or caseStyle == "uppercase") and EterniumUI._Internal.EterniumUI_Upper or nil
                local sectionBlock = addSectionBlock()
                local holder = Instance.new("Frame")
                holder:SetAttribute("EterniumUI_Section", true)
                holder.Size = UDim2.new(1, 0, 0, EterniumUI_Visual.SectionHeight)
                holder.BackgroundColor3 = EterniumUI_Theme.CardHover
                holder.BackgroundTransparency = 1
                holder.BorderSizePixel = 0
                EterniumUI._Internal.EterniumUI_AddRadius(holder, "Theme")
                local function updateSectionLayout(compact)
                    local height = compact and (EterniumUI_Window._layoutAutoScale or 1) >= 1 and 48 or EterniumUI_Visual.SectionHeight
                    if holder.Size.Y.Offset ~= height then holder.Size = UDim2.new(1, 0, 0, height) end
                end
                registerResponsive(data, updateSectionLayout)
                updateSectionLayout(EterniumUI_Window._compact)
                EterniumUI._Internal.EterniumUI_LayoutChild(sectionBlock, holder)

                local separator = Instance.new("Frame")
                separator.Name = "EterniumUI_SectionDivider"
                separator.Position = UDim2.new(0, 14, 1, -1)
                separator.Size = UDim2.new(1, -28, 0, 1)
                separator.BackgroundColor3 = EterniumUI_Theme.Border
                separator.BorderSizePixel = 0
                separator.Parent = holder
                EterniumUI._Internal.EterniumUI_RegTrans(separator, 1)

                local t = Instance.new("TextLabel")
                local sectionIcon
                if o.Icon then
                    sectionIcon = EterniumUI._Internal.EterniumUI_CreateIcon(holder, o.Icon, 15)
                    sectionIcon.Position = UDim2.new(0, 14, 0.5, -7)
                    sectionIcon.ImageColor3 = EterniumUI_Theme.TextDim
                    t.Size = UDim2.new(1, -72, 1, 0)
                    t.Position = UDim2.new(0, 38, 0, 0)
                else
                    t.Size = UDim2.new(1, -50, 1, 0)
                    t.Position = UDim2.new(0, 14, 0, 0)
                end
                t.BackgroundTransparency = 1
                t.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.Title)
                t.Font = EterniumUI_Brand.Font
                t.TextSize = 13
                t.TextColor3 = EterniumUI_Theme.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.TextTruncate = Enum.TextTruncate.AtEnd
                t.Parent = holder

                local chev = EterniumUI._Internal.EterniumUI_CreateIcon(holder, "chevron-down", 14)
                if chev then
                    chev.AnchorPoint = Vector2.new(1, 0.5)
                    chev.Position = UDim2.new(1, -14, 0.5, 0)
                    chev.ImageColor3 = EterniumUI_Theme.TextDim
                end
                local headerHovering = false
                EterniumUI._Internal.EterniumUI_Paint(function()
                    holder.BackgroundColor3 = EterniumUI_Theme.CardHover
                    holder.BackgroundTransparency = headerHovering and (0.65 + EterniumUI_GlobalTransparency * 0.2) or 1
                    separator.BackgroundColor3 = EterniumUI_Theme.Border
                    t.TextColor3 = EterniumUI_Theme.Text
                    if chev then chev.ImageColor3 = headerHovering and EterniumUI_Theme.Accent or EterniumUI_Theme.TextDim end
                end, holder)
                local body = Instance.new("Frame")
                body.Name = "EterniumUI_SectionBody"
                body.Size = UDim2.new(1, 0, 0, 0)
                body.AutomaticSize = Enum.AutomaticSize.Y
                body.BackgroundTransparency = 1
                body.BorderSizePixel = 0
                EterniumUI._Internal.EterniumUI_LayoutChild(sectionBlock, body)
                local bodyLayout = Instance.new("UIListLayout")
                bodyLayout.Padding = UDim.new(0, 0)
                bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
                bodyLayout.Parent = body
                local bodyPadding = Instance.new("UIPadding")
                bodyPadding.PaddingTop = UDim.new(0, EterniumUI_Visual.SectionPadding)
                bodyPadding.PaddingBottom = UDim.new(0, EterniumUI_Visual.SectionPadding)
                bodyPadding.Parent = body
                elementParent = body
                local searchSection = data._lastSearchSection
                if searchSection then searchSection.chevron = chev end
                local collapsed = false
                local click = Instance.new("TextButton")
                click.Size = UDim2.new(1, 0, 1, 0)
                click.BackgroundTransparency = 1
                click.Text = ""
                click.AutoButtonColor = false
                click.Parent = holder
                click.MouseEnter:Connect(function()
                    headerHovering = true
                    EterniumUI._Internal.EterniumUI_Animate(holder, EterniumUI_Ease.Fast, { BackgroundTransparency = 0.65 + EterniumUI_GlobalTransparency * 0.2 }):Play()
                    if chev then EterniumUI._Internal.EterniumUI_Animate(chev, EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_Theme.Accent }):Play() end
                end)
                click.MouseLeave:Connect(function()
                    headerHovering = false
                    EterniumUI._Internal.EterniumUI_Animate(holder, EterniumUI_Ease.Fast, { BackgroundTransparency = 1 }):Play()
                    if chev then EterniumUI._Internal.EterniumUI_Animate(chev, EterniumUI_Ease.Fast, { ImageColor3 = EterniumUI_Theme.TextDim }):Play() end
                end)
                local function setCollapsed(value)
                    if EterniumUI_DropdownCurrent and EterniumUI_DropdownCurrent.trigger and EterniumUI_DropdownCurrent.trigger:IsDescendantOf(body) then EterniumUI._Internal.EterniumUI_CloseDropdown() end
                    collapsed = value == true
                    if data.Searching and searchSection then
                        searchSection.searchOverride = not collapsed
                        searchSection.originalBody = not collapsed
                    end
                    if chev then EterniumUI._Internal.EterniumUI_Animate(chev, EterniumUI_Ease.Med, { Rotation = collapsed and -90 or 0 }):Play() end
                    body.Visible = not collapsed
                end
                if searchSection then searchSection.setCollapsed = setCollapsed end
                click.Activated:Connect(function()
                    if data.Searching and searchSection then setCollapsed(body.Visible) else setCollapsed(not collapsed) end
                end)
                local titleSource = o.Title or ""
                local titleBinding = EterniumUI._Internal.EterniumUI_BindText(t, "Text", titleSource, holder, function(translated)
                    EterniumUI._Internal.EterniumUI_SetSearchText(holder, translated, "", titleSource, "")
                end, caseTransform)
                local obj = { _titleLabel = t, _row = holder, _isSection = true }
                function obj:Set(x)
                    titleSource = x or ""
                    EterniumUI._Internal.EterniumUI_SetTextSource(titleBinding, titleSource)
                end
                return obj
            end

            function tab:AddDivider()
                local page = elementParent
                local div = Instance.new("Frame")
                div:SetAttribute("EterniumUI_SearchSkip", true)
                div.Size = UDim2.new(1, 0, 0, 1)
                div.BackgroundColor3 = EterniumUI_Theme.Border
                div.BorderSizePixel = 0
                EterniumUI._Internal.EterniumUI_LayoutChild(page, div)
                EterniumUI._Internal.EterniumUI_RegTrans(div, 1)
                EterniumUI._Internal.EterniumUI_Paint(function() div.BackgroundColor3 = EterniumUI_Theme.Border end)
                local obj = { _row = div }
                function obj:Set(v)
                    if data.Searching then
                        for _, item in ipairs(data.SearchItems) do if item.row == div then item.originalVisible = v and true or false; break end end
                        div.Visible = false
                    else
                        div.Visible = v
                    end
                end
                return obj
            end

            function tab:AddParagraph(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 0)
                row.AutomaticSize = Enum.AutomaticSize.Y
                row.BackgroundTransparency = 1
                row.BorderSizePixel = 0
                EterniumUI._Internal.EterniumUI_LayoutChild(page, row)
                local lay = Instance.new("UIListLayout")
                lay.Padding = UDim.new(0, 4); lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Parent = row
                local pad = Instance.new("UIPadding")
                pad.PaddingLeft = UDim.new(0, 14); pad.PaddingRight = UDim.new(0, 14)
                pad.PaddingTop = UDim.new(0, 12); pad.PaddingBottom = UDim.new(0, 12); pad.Parent = row
                local pt, cl
                if o.Title and o.Title ~= "" then
                    pt = Instance.new("TextLabel")
                    pt.Size = UDim2.new(1, 0, 0, 0); pt.AutomaticSize = Enum.AutomaticSize.Y
                    pt.BackgroundTransparency = 1; pt.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.Title); pt.LayoutOrder = 1
                    pt.Font = EterniumUI_Brand.FontMedium; pt.TextSize = EterniumUI_Visual.ControlText; pt.TextColor3 = EterniumUI_Theme.Text
                    pt.TextXAlignment = Enum.TextXAlignment.Left; pt.TextWrapped = true; pt.Parent = row
                    EterniumUI._Internal.EterniumUI_Paint(function() pt.TextColor3 = EterniumUI_Theme.Text end)
                end
                local titleSource, contentSource = o.Title or "", o.Content or ""
                local contentBinding
                local function updateSearch()
                    EterniumUI._Internal.EterniumUI_SetSearchText(row, pt and pt.Text or "", cl and cl.Text or "", titleSource, contentSource)
                end
                local function createContentLabel()
                    cl = Instance.new("TextLabel")
                    cl.Size = UDim2.new(1, 0, 0, 0); cl.AutomaticSize = Enum.AutomaticSize.Y
                    cl.BackgroundTransparency = 1; cl.Text = EterniumUI._Internal.EterniumUI_NormalizeText(contentSource); cl.LayoutOrder = 2
                    cl.Font = EterniumUI_Brand.FontBody; cl.TextSize = 12; cl.TextColor3 = EterniumUI_Theme.TextDim
                    cl.TextXAlignment = Enum.TextXAlignment.Left; cl.TextWrapped = true; cl.Parent = row
                    EterniumUI._Internal.EterniumUI_Paint(function() cl.TextColor3 = EterniumUI_Theme.TextDim end)
                    contentBinding = EterniumUI._Internal.EterniumUI_BindText(cl, "Text", contentSource, row, updateSearch)
                end
                if pt then EterniumUI._Internal.EterniumUI_BindText(pt, "Text", titleSource, row, updateSearch) end
                if contentSource ~= "" then createContentLabel() elseif not pt then updateSearch() end
                local obj = {}
                function obj:Set(x)
                    if EterniumUI_Destroyed or not row.Parent then return end
                    contentSource = x or ""
                    if contentBinding then
                        EterniumUI._Internal.EterniumUI_SetTextSource(contentBinding, contentSource)
                    elseif contentSource ~= "" then
                        createContentLabel()
                    else
                        updateSearch()
                    end
                end
                obj._row = row
                return obj
            end

            function tab:AddLabel(text)
                local page = elementParent
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 0)
                row.AutomaticSize = Enum.AutomaticSize.Y
                row.BackgroundTransparency = 1
                EterniumUI._Internal.EterniumUI_LayoutChild(page, row)
                local pad = Instance.new("UIPadding")
                pad.PaddingLeft = UDim.new(0, EterniumUI_Visual.RowInset); pad.PaddingRight = UDim.new(0, EterniumUI_Visual.RowInset); pad.Parent = row
                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, 0, 0, 0); t.AutomaticSize = Enum.AutomaticSize.Y
                t.BackgroundTransparency = 1; t.Text = EterniumUI._Internal.EterniumUI_NormalizeText(text or "")
                t.Font = EterniumUI_Brand.FontBody; t.TextSize = 12; t.TextColor3 = EterniumUI_Theme.TextDim
                t.TextXAlignment = Enum.TextXAlignment.Left; t.TextWrapped = true; t.Parent = row
                EterniumUI._Internal.EterniumUI_Paint(function() t.TextColor3 = EterniumUI_Theme.TextDim end)
                local source = text or ""
                local binding = EterniumUI._Internal.EterniumUI_BindText(t, "Text", source, row, function(translated)
                    EterniumUI._Internal.EterniumUI_SetSearchText(row, translated, "", source, "")
                end)
                local obj = {}
                function obj:Set(x)
                    source = x or ""
                    EterniumUI._Internal.EterniumUI_SetTextSource(binding, source)
                end
                obj._row = row
                return obj
            end

            function tab:AddToggle(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                EterniumUI_ValidateFlag(o.Flag)
                local cb = o.Callback or function() end
                local rightCb = o.RightClick or o.RightCallback or function() end
                local middleCb = o.MiddleClick or o.MiddleCallback or function() end
                local id = o.Flag or o.Id or o.Title or "toggle_" .. os.clock()
                local obj = { Value = o.Default and true or false, Id = id, Flag = o.Flag, Type = "toggle", Default = o.Default and true or false }
                local row, hitbox = EterniumUI._Internal.EterniumUI_NewRow(page, EterniumUI_Visual.RowHeight, obj, true)
                EterniumUI._Internal.EterniumUI_RowTitle(row, o.Title or "Toggle", o.Description, 82, obj)
                local function updateToggleLayout(compact)
                    local height = (EterniumUI_Window._mobile or (compact and (EterniumUI_Window._layoutAutoScale or 1) >= 1)) and 52 or EterniumUI_Visual.RowHeight
                    if row.Size.Y.Offset ~= height then row.Size = UDim2.new(1, 0, 0, height) end
                end
                registerResponsive(data, updateToggleLayout)
                updateToggleLayout(EterniumUI_Window._compact)
                local track = Instance.new("Frame")
                track.Size = UDim2.fromOffset(42, 24)
                track.Position = UDim2.new(1, -56, 0.5, -12)
                track.BackgroundColor3 = EterniumUI_Theme.BorderHover
                track.BorderSizePixel = 0
                track.ZIndex = 1
                track.Parent = row
                EterniumUI._Internal.EterniumUI_AddRadius(track, 12)
                local knob = Instance.new("Frame")
                knob.Size = UDim2.fromOffset(18, 18)
                knob.Position = UDim2.fromOffset(3, 3)
                knob.BackgroundColor3 = EterniumUI_Theme.TextDim
                knob.BorderSizePixel = 0
                knob.ZIndex = 1
                knob.Parent = track
                EterniumUI._Internal.EterniumUI_AddRadius(knob, 9)
                local function renderTween()
                    local on = obj.Value
                    EterniumUI._Internal.EterniumUI_Animate(track, TweenInfo.new(0.15), { BackgroundColor3 = on and EterniumUI_Theme.Accent or EterniumUI_Theme.BorderHover }):Play()
                    EterniumUI._Internal.EterniumUI_Animate(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
                        Position = UDim2.fromOffset(on and 21 or 3, 3),
                        BackgroundColor3 = on and EterniumUI_Theme.Background or EterniumUI_Theme.TextDim
                    }):Play()
                end
                EterniumUI._Internal.EterniumUI_Paint(renderTween, obj)
                function obj:Set(state, silent)
                    obj.Value = state and true or false
                    renderTween()
                    if not silent then
                        if not obj.Disabled then EterniumUI._Internal.EterniumUI_SafeUserCall(cb, obj.Value) end
                        if obj.Flag and EterniumUI_Window.AutoSave then
                            EterniumUI_Window.ConfigData[id] = { type = "toggle", value = obj.Value }
                            EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                        end
                    end
                end
                EterniumUI._Internal.EterniumUI_Connect(hitbox, hitbox.Activated, function()
                    if not obj.Disabled then obj:Set(not obj.Value) end
                end)
                EterniumUI._Internal.EterniumUI_Connect(hitbox, hitbox.InputBegan, function(i)
                    if obj.Disabled then return end
                    if i.UserInputType == Enum.UserInputType.MouseButton2 then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(rightCb, obj)
                    elseif i.UserInputType == Enum.UserInputType.MouseButton3 then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(middleCb, obj)
                    end
                end)
                EterniumUI._Internal.EterniumUI_InstallDisabled(obj, row, o, function(disabled)
                    hitbox.Active = not disabled
                    track.BackgroundTransparency = disabled and 0.45 or 0
                    knob.BackgroundTransparency = disabled and 0.45 or 0
                end)
                renderTween()
                EterniumUI_Window:_RegisterElement(obj)
                obj._row = row
                return obj
            end

            function tab:AddButton(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                local cb = o.Callback or function() end
                local rightCb = o.RightClick or o.RightCallback or function() end
                local middleCb = o.MiddleClick or o.MiddleCallback or function() end
                local obj = {}
                local row, hitbox = EterniumUI._Internal.EterniumUI_NewRow(page, EterniumUI_Visual.RowHeight, obj, true)
                local title, description = EterniumUI._Internal.EterniumUI_RowTitle(row, o.Title or "Button", o.Description, nil, obj)
                local act = Instance.new("TextButton")
                act.AnchorPoint = Vector2.new(1, 0.5)
                act.Position = UDim2.new(1, -14, 0.5, 0)
                act.BackgroundColor3 = EterniumUI_Theme.CardHover
                act.BorderSizePixel = 0
                act.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.ButtonText or "Run")
                obj._buttonLabel = act
                act.Font = EterniumUI_Brand.FontMedium
                act.TextSize = 12
                act.TextColor3 = EterniumUI_Theme.Text
                act.TextTruncate = Enum.TextTruncate.AtEnd
                act.AutoButtonColor = false
                act.ZIndex = 3
                act.Parent = row
                local updateButtonLayout
                local buttonBinding = EterniumUI._Internal.EterniumUI_BindText(act, "Text", o.ButtonText or "Run", row, function()
                    if updateButtonLayout then updateButtonLayout(EterniumUI_Window._compact) end
                end)
                local pressScale = Instance.new("UIScale")
                pressScale.Scale = 1
                pressScale.Parent = act
                local pressVersion = 0
                local pressTween
                EterniumUI._Internal.EterniumUI_AddRadius(act, "Theme")
                local buttonStroke
                local buttonHovered = false
                local buttonColorTween, buttonStrokeTween
                local measuredText, measuredWidth
                local lastAvailable, lastDesired, lastStacked, lastMobile
                updateButtonLayout = function(compact)
                    if canvasManager.suspended or not row.Parent then return end
                    local mobile = EterniumUI_Window._mobile
                    local available = row.AbsoluteSize.X / EterniumUI_Canvas.FrameVisualScale(frame)
                    if available > 0 and act.Text ~= measuredText then
                        measuredText = act.Text
                        local ok, bounds = pcall(function()
                            return TextService:GetTextSize(act.Text, act.TextSize, act.Font, Vector2.new(100000, 1000))
                        end)
                        measuredWidth = ok and bounds and tonumber(bounds.X) or (#act.Text * act.TextSize * 0.55)
                    end
                    local desired = math.max(72, math.ceil(measuredWidth or 0) + 24)
                    local adaptive = compact or mobile or (available > 0 and available < 320)
                    local inline = adaptive and (EterniumUI_Window._layoutAutoScale or 1) < 1 and EterniumUI_InlineRowFits(row, title, description, 0.55) and desired <= available * 0.45 - 14
                    local stacked = adaptive and not inline
                    if available == lastAvailable and desired == lastDesired and stacked == lastStacked and mobile == lastMobile then return end
                    lastAvailable, lastDesired, lastStacked, lastMobile = available, desired, stacked, mobile
                    local height = stacked and ((description and 92 or 76) + (mobile and 8 or 0)) or (mobile and 52 or EterniumUI_Visual.RowHeight)
                    if row.Size.Y.Offset ~= height then row.Size = UDim2.new(1, 0, 0, height) end
                    act.AnchorPoint = stacked and Vector2.new(1, 0) or Vector2.new(1, 0.5)
                    act.Position = stacked and UDim2.new(1, -14, 0, description and 50 or 34) or UDim2.new(1, -14, 0.5, 0)
                    title.Position = UDim2.fromOffset(14, stacked and (description and 9 or 5) or (description and 9 or 0))
                    local controlHeight = mobile and 44 or (stacked and 36 or 30)
                    if available > 0 then
                        local limit = stacked and (available - 28) or (available * 0.45 - 14)
                        local width = math.min(desired, math.max(0, limit))
                        act.Size = UDim2.fromOffset(width, controlHeight)
                        title.Size = stacked and UDim2.new(1, -28, 0, description and 16 or 22) or UDim2.new(1, -(width + 36), description and 0 or 1, description and 16 or 0)
                        if description then description.Size = UDim2.new(1, stacked and -28 or -(width + 36), 0, 14) end
                    else
                        act.Size = stacked and UDim2.new(1, -28, 0, controlHeight) or UDim2.new(0.4, -14, 0, controlHeight)
                        title.Size = stacked and UDim2.new(1, -28, 0, description and 16 or 22) or UDim2.new(0.6, -22, description and 0 or 1, description and 16 or 0)
                        if description then description.Size = UDim2.new(stacked and 1 or 0.6, stacked and -28 or -22, 0, 14) end
                    end
                end
                registerResponsive(data, updateButtonLayout)
                row:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() updateButtonLayout(EterniumUI_Window._compact) end)
                act:GetPropertyChangedSignal("Text"):Connect(function() updateButtonLayout(EterniumUI_Window._compact) end)
                title:GetPropertyChangedSignal("Text"):Connect(function()
                    if EterniumUI_Window._mobile or EterniumUI_Window._compact then updateButtonLayout(EterniumUI_Window._compact) end
                end)
                if description then description:GetPropertyChangedSignal("Text"):Connect(function()
                    if EterniumUI_Window._mobile or EterniumUI_Window._compact then updateButtonLayout(EterniumUI_Window._compact) end
                end) end
                updateButtonLayout(EterniumUI_Window._compact)
                EterniumUI._Internal.EterniumUI_Paint(function()
                    if buttonColorTween then pcall(function() buttonColorTween:Cancel() end); buttonColorTween = nil end
                    if buttonStrokeTween then pcall(function() buttonStrokeTween:Cancel() end); buttonStrokeTween = nil end
                    act.BackgroundColor3 = buttonHovered and EterniumUI_Theme.TabActive or EterniumUI_Theme.CardHover
                    act.TextColor3 = EterniumUI_Theme.Text
                    buttonStroke.Color = buttonHovered and EterniumUI_Theme.Accent or EterniumUI_Theme.Border
                end, obj)
                buttonStroke = EterniumUI._Internal.EterniumUI_AddStroke(act, EterniumUI_Theme.Border)
                local function setButtonHover(hovered, immediate)
                    buttonHovered = hovered and not obj.Disabled
                    if buttonColorTween then pcall(function() buttonColorTween:Cancel() end); buttonColorTween = nil end
                    if buttonStrokeTween then pcall(function() buttonStrokeTween:Cancel() end); buttonStrokeTween = nil end
                    local background = buttonHovered and EterniumUI_Theme.TabActive or EterniumUI_Theme.CardHover
                    local border = buttonHovered and EterniumUI_Theme.Accent or EterniumUI_Theme.Border
                    if immediate then
                        act.BackgroundColor3 = background
                        buttonStroke.Color = border
                    else
                        buttonColorTween = EterniumUI._Internal.EterniumUI_Animate(act, EterniumUI_Ease.Fast, { BackgroundColor3 = background })
                        buttonStrokeTween = EterniumUI._Internal.EterniumUI_Animate(buttonStroke, EterniumUI_Ease.Fast, { Color = border })
                        buttonColorTween:Play()
                        buttonStrokeTween:Play()
                    end
                end
                act.MouseEnter:Connect(function() setButtonHover(true) end)
                act.MouseLeave:Connect(function() setButtonHover(false) end)
                function obj:Fire()
                    if obj.Disabled then return false, "Control is disabled" end
                    pressVersion = pressVersion + 1
                    local version = pressVersion
                    if pressTween then pcall(function() pressTween:Cancel() end) end
                    pressTween = EterniumUI._Internal.EterniumUI_Animate(pressScale, EterniumUI_Ease.Fast, { Scale = 0.96 })
                    pressTween:Play()
                    task.delay(0.1, function()
                        if version == pressVersion and act.Parent then
                            if pressTween then pcall(function() pressTween:Cancel() end) end
                            pressTween = EterniumUI._Internal.EterniumUI_Animate(pressScale, EterniumUI_Ease.Med, { Scale = 1 })
                            pressTween:Play()
                        end
                    end)
                    EterniumUI._Internal.EterniumUI_SafeUserCall(cb)
                end
                act.Activated:Connect(function() obj:Fire() end)
                act.MouseButton2Click:Connect(function() if not obj.Disabled then EterniumUI._Internal.EterniumUI_SafeUserCall(rightCb, obj) end end)
                EterniumUI._Internal.EterniumUI_Connect(act, act.InputBegan, function(i)
                    if not obj.Disabled and i.UserInputType == Enum.UserInputType.MouseButton3 then EterniumUI._Internal.EterniumUI_SafeUserCall(middleCb, obj) end
                end)
                EterniumUI._Internal.EterniumUI_Connect(hitbox, hitbox.Activated, function() obj:Fire() end)
                EterniumUI._Internal.EterniumUI_Connect(hitbox, hitbox.InputBegan, function(i)
                    if obj.Disabled then return end
                    if i.UserInputType == Enum.UserInputType.MouseButton2 then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(rightCb, obj)
                    elseif i.UserInputType == Enum.UserInputType.MouseButton3 then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(middleCb, obj)
                    end
                end)
                function obj:SetTitle(t)
                    EterniumUI._Internal.EterniumUI_SetTextSource(buttonBinding, t or "")
                    updateButtonLayout(EterniumUI_Window._compact)
                end
                EterniumUI._Internal.EterniumUI_InstallDisabled(obj, row, o, function(disabled)
                    act.Active = not disabled
                    hitbox.Active = not disabled
                    act.TextTransparency = disabled and 0.5 or 0
                    act.BackgroundTransparency = disabled and 0.5 or 0
                    if disabled then
                        pressVersion = pressVersion + 1
                        if pressTween then pcall(function() pressTween:Cancel() end); pressTween = nil end
                        pressScale.Scale = 1
                    end
                    setButtonHover(false, true)
                end)
                obj._row = row
                return obj
            end

            function tab:AddSlider(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                EterniumUI_ValidateFlag(o.Flag)
                local mn, mx, st = tonumber(o.Min) or 0, tonumber(o.Max) or 100, tonumber(o.Step) or 1
                if mn > mx then mn, mx = mx, mn end
                if st <= 0 then st = 1 end
                local cb = o.Callback or function() end
                local id = o.Flag or o.Id or o.Title or "slider_" .. os.clock()
                local suffix = type(o.Suffix) == "string" and o.Suffix or ""
                local obj = { Value = o.Default or mn, Id = id, Flag = o.Flag, Type = "slider", Default = o.Default or mn }
                local lastCallbackValue = obj.Value
                local row = EterniumUI._Internal.EterniumUI_NewRow(page, 62, obj)
                local tl = Instance.new("TextLabel")
                tl.Position = UDim2.fromOffset(14, 11)
                tl.Size = UDim2.new(0.6, -22, 0, 16)
                tl.BackgroundTransparency = 1
                tl.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.Title or "Slider")
                obj._titleLabel = tl
                tl.Font = EterniumUI_Brand.FontMedium; tl.TextSize = EterniumUI_Visual.ControlText; tl.TextColor3 = EterniumUI_Theme.Text
                tl.TextXAlignment = Enum.TextXAlignment.Left; tl.TextTruncate = Enum.TextTruncate.AtEnd
                tl.Parent = row
                EterniumUI._Internal.EterniumUI_BindText(tl, "Text", o.Title or "Slider", row, function(translated)
                    EterniumUI._Internal.EterniumUI_SetSearchText(row, translated, EterniumUI._Internal.EterniumUI_NormalizeText(o.Description), o.Title or "Slider", o.Description)
                end)
                EterniumUI._Internal.EterniumUI_Paint(function() tl.TextColor3 = EterniumUI_Theme.Text end, obj)
                local vl = Instance.new("TextLabel")
                vl.AnchorPoint = Vector2.new(1, 0)
                vl.Position = UDim2.new(1, -14, 0, 9)
                vl.Size = UDim2.new(0.4, -14, 0, 20)
                vl.BackgroundTransparency = 1
                vl.BorderSizePixel = 0
                vl.Font = EterniumUI_Brand.FontMono; vl.TextSize = 12; vl.TextColor3 = EterniumUI_Theme.TextDim
                vl.TextXAlignment = Enum.TextXAlignment.Right
                vl.TextTruncate = Enum.TextTruncate.AtEnd
                vl.Parent = row
                local valueHovered = false
                EterniumUI._Internal.EterniumUI_Paint(function() vl.TextColor3 = valueHovered and EterniumUI_Theme.Accent or EterniumUI_Theme.TextDim end, obj)
                local track = Instance.new("Frame")
                track.Position = UDim2.fromOffset(14, 39)
                track.Size = UDim2.new(1, -28, 0, 6)
                track.BackgroundColor3 = EterniumUI_Theme.Border
                track.BorderSizePixel = 0
                track.Parent = row
                EterniumUI._Internal.EterniumUI_AddRadius(track, 3)
                local fill = Instance.new("Frame")
                fill.Size = UDim2.new(0, 0, 1, 0)
                fill.BackgroundColor3 = EterniumUI_Theme.Accent
                fill.BorderSizePixel = 0
                fill.Parent = track
                EterniumUI._Internal.EterniumUI_AddRadius(fill, 3)
                local knob = Instance.new("Frame")
                knob.AnchorPoint = Vector2.new(0.5, 0.5)
                knob.Size = UDim2.fromOffset(14, 14)
                knob.Position = UDim2.new(0, 0, 0.5, 0)
                knob.BackgroundColor3 = EterniumUI_Theme.Accent
                knob.BorderSizePixel = 0
                knob.Parent = track
                EterniumUI._Internal.EterniumUI_AddRadius(knob, 7)
                local cap = Instance.new("TextButton")
                cap.Position = UDim2.fromOffset(14, 25)
                cap.Size = UDim2.new(1, -28, 0, 34)
                cap.BackgroundTransparency = 1
                cap.Text = ""
                cap.AutoButtonColor = false
                cap.ZIndex = 2
                cap.Parent = row
                local function fmt(n) return EterniumUI._Internal.EterniumUI_FormatStep(n, st) end
                local function displayFmt(n) return fmt(n) .. suffix end
                local renderedValue
                local function refreshVisual()
                    local r = (mx - mn) == 0 and 0 or (obj.Value - mn) / (mx - mn)
                    fill.Size = UDim2.new(r, 0, 1, 0)
                    knob.Position = UDim2.new(r, 0, 0.5, 0)
                    vl.Text = displayFmt(obj.Value)
                    renderedValue = obj.Value
                end
                EterniumUI._Internal.EterniumUI_Paint(function()
                    track.BackgroundColor3 = EterniumUI_Theme.Border
                    fill.BackgroundColor3 = EterniumUI_Theme.Accent
                    knob.BackgroundColor3 = EterniumUI_Theme.Accent
                    refreshVisual()
                end, obj)
                local function applyVisual(raw)
                    local v = EterniumUI._Internal.EterniumUI_Snap(raw, mn, mx, st)
                    obj.Value = v
                    if renderedValue == v then return end
                    refreshVisual()
                end
                local function applyFinal(silent, forceCallback)
                    if silent then lastCallbackValue = obj.Value; return end
                    if forceCallback or obj.Value ~= lastCallbackValue then
                        lastCallbackValue = obj.Value
                        EterniumUI._Internal.EterniumUI_SafeUserCall(cb, obj.Value)
                        if obj.Flag and EterniumUI_Window.AutoSave then
                            EterniumUI_Window.ConfigData[id] = { type = "slider", value = obj.Value }
                            EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                        end
                    end
                end
                local function fromPtr(x)
                    local w = track.AbsoluteSize.X
                    if w <= 0 then return obj.Value end
                    return mn + EterniumUI._Internal.EterniumUI_Clamp((x - track.AbsolutePosition.X) / w, 0, 1) * (mx - mn)
                end
                cap.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                        applyVisual(fromPtr(i.Position.X))
                        EterniumUI._Internal.EterniumUI_StartPointer(i, function(event) applyVisual(fromPtr(event.Position.X)) end, function() applyFinal(false) end)
                    end
                end)
                EterniumUI._Internal.EterniumUI_EnsureSliderDispatcher()
                local function sliderInc()
                    applyVisual(obj.Value + st)
                    applyFinal(false)
                end
                local function sliderDec()
                    applyVisual(obj.Value - st)
                    applyFinal(false)
                end
                local function sliderVisible()
                    if EterniumUI_Window.Minimized or not EterniumUI_Gui.Enabled then return false end
                    local parent = row
                    while parent and parent ~= frame do
                        if parent:IsA("GuiObject") and not parent.Visible then return false end
                        parent = parent.Parent
                    end
                    return parent == frame and frame.Parent ~= nil and frame.Visible
                end
                local sliderSelection = { inc = sliderInc, dec = sliderDec, isVisible = sliderVisible }
                local function selectSlider()
                    EterniumUI_HoveredSlider = sliderSelection
                end
                local function deselectSlider()
                    if EterniumUI_HoveredSlider == sliderSelection then EterniumUI_HoveredSlider = nil end
                end
                row.MouseEnter:Connect(selectSlider)
                row.MouseLeave:Connect(deselectSlider)
                cap.SelectionGained:Connect(selectSlider)
                cap.SelectionLost:Connect(deselectSlider)
                local editBtn = Instance.new("TextButton")
                editBtn.AnchorPoint = Vector2.new(1, 0)
                editBtn.Position = UDim2.new(1, -14, 0, 0)
                editBtn.Size = UDim2.new(0.4, -14, 0, 36)
                editBtn.BackgroundTransparency = 1
                editBtn.Text = ""
                editBtn.AutoButtonColor = false
                editBtn.ZIndex = 3
                editBtn.Parent = row
                editBtn.MouseEnter:Connect(function()
                    valueHovered = true
                    EterniumUI._Internal.EterniumUI_Animate(vl, EterniumUI_Ease.Fast, { TextColor3 = EterniumUI_Theme.Accent }):Play()
                end)
                editBtn.MouseLeave:Connect(function()
                    valueHovered = false
                    EterniumUI._Internal.EterniumUI_Animate(vl, EterniumUI_Ease.Fast, { TextColor3 = EterniumUI_Theme.TextDim }):Play()
                end)
                local editingBox
                editBtn.Activated:Connect(function()
                    local box = Instance.new("TextBox")
                    editingBox = box
                    box.AnchorPoint = vl.AnchorPoint
                    box.Position = vl.Position
                    box.Size = vl.Size
                    box.BackgroundColor3 = EterniumUI_Theme.Card
                    box.BorderSizePixel = 0
                    box.Text = fmt(obj.Value)
                    box.Font = EterniumUI_Brand.FontMono
                    box.TextSize = EterniumUI_Visual.DetailText
                    box.TextColor3 = EterniumUI_Theme.Accent
                    box.TextXAlignment = Enum.TextXAlignment.Right
                    box.ZIndex = 4
                    box.Parent = row
                    EterniumUI._Internal.EterniumUI_AddRadius(box, 4)
                    vl.Visible = false
                    editBtn.Visible = false
                    box:CaptureFocus()
                    box.FocusLost:Connect(function(enter)
                        if enter then
                            local n = tonumber(box.Text)
                            if n then applyVisual(n); applyFinal(false) end
                        end
                        box:Destroy()
                        if editingBox == box then editingBox = nil end
                        vl.Visible = true
                        editBtn.Visible = true
                    end)
                end)
                function obj:Set(n, silent, forceCallback)
                    applyVisual(tonumber(n) or mn)
                    applyFinal(silent, forceCallback == true)
                end
                applyVisual(obj.Value)
                EterniumUI_ResponsiveSlider(data, row, tl, vl, track, cap, editBtn, { displayFmt(mn), displayFmt(mx) }, function() return editingBox end)
                obj.Default, lastCallbackValue = obj.Value, obj.Value
                EterniumUI_Window:_RegisterElement(obj)
                obj._row = row
                return obj
            end

            function tab:AddRangeSlider(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                EterniumUI_ValidateFlag(o.Flag)
                local mn, mx, st = tonumber(o.Min) or 0, tonumber(o.Max) or 100, tonumber(o.Step) or 1
                if mn > mx then mn, mx = mx, mn end
                if st <= 0 then st = 1 end
                local cb = o.Callback or function() end
                local id = o.Flag or o.Id or o.Title or "range_" .. os.clock()
                local obj = {
                    MinValue = (type(o.Default) == "table" and o.Default[1]) or mn,
                    MaxValue = (type(o.Default) == "table" and o.Default[2]) or mx,
                    Id = id, Flag = o.Flag, Type = "range",
                    Default = { (type(o.Default) == "table" and o.Default[1]) or mn, (type(o.Default) == "table" and o.Default[2]) or mx }
                }
                obj.MinValue = EterniumUI._Internal.EterniumUI_Snap(obj.MinValue, mn, mx, st)
                obj.MaxValue = EterniumUI._Internal.EterniumUI_Snap(obj.MaxValue, mn, mx, st)
                if obj.MinValue > obj.MaxValue then obj.MinValue, obj.MaxValue = obj.MaxValue, obj.MinValue end
                obj.Default = { obj.MinValue, obj.MaxValue }
                local lastCallbackMin = obj.MinValue
                local lastCallbackMax = obj.MaxValue
                local row = EterniumUI._Internal.EterniumUI_NewRow(page, 62, obj)
                local tl = Instance.new("TextLabel")
                tl.Position = UDim2.fromOffset(14, 11)
                tl.Size = UDim2.new(0.55, -22, 0, 16)
                tl.BackgroundTransparency = 1
                tl.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.Title or "Range")
                obj._titleLabel = tl
                tl.Font = EterniumUI_Brand.FontMedium; tl.TextSize = EterniumUI_Visual.ControlText; tl.TextColor3 = EterniumUI_Theme.Text
                tl.TextXAlignment = Enum.TextXAlignment.Left; tl.TextTruncate = Enum.TextTruncate.AtEnd
                tl.Parent = row
                EterniumUI._Internal.EterniumUI_BindText(tl, "Text", o.Title or "Range", row, function(translated)
                    EterniumUI._Internal.EterniumUI_SetSearchText(row, translated, EterniumUI._Internal.EterniumUI_NormalizeText(o.Description), o.Title or "Range", o.Description)
                end)
                EterniumUI._Internal.EterniumUI_Paint(function() tl.TextColor3 = EterniumUI_Theme.Text end, obj)
                local vl = Instance.new("TextLabel")
                vl.AnchorPoint = Vector2.new(1, 0)
                vl.Position = UDim2.new(1, -14, 0, 9)
                vl.Size = UDim2.new(0.45, -14, 0, 20)
                vl.BackgroundTransparency = 1
                vl.BorderSizePixel = 0
                vl.Font = EterniumUI_Brand.FontMono; vl.TextSize = 12; vl.TextColor3 = EterniumUI_Theme.TextDim
                vl.TextXAlignment = Enum.TextXAlignment.Right
                vl.TextTruncate = Enum.TextTruncate.AtEnd
                vl.Parent = row
                EterniumUI._Internal.EterniumUI_Paint(function() vl.TextColor3 = EterniumUI_Theme.TextDim end, obj)
                local track = Instance.new("Frame")
                track.Position = UDim2.fromOffset(14, 39)
                track.Size = UDim2.new(1, -28, 0, 6)
                track.BackgroundColor3 = EterniumUI_Theme.Border
                track.BorderSizePixel = 0
                track.Parent = row
                EterniumUI._Internal.EterniumUI_AddRadius(track, 3)
                local fill = Instance.new("Frame")
                fill.BackgroundColor3 = EterniumUI_Theme.Accent
                fill.BorderSizePixel = 0
                fill.Parent = track
                EterniumUI._Internal.EterniumUI_AddRadius(fill, 3)
                local knobMin = Instance.new("Frame")
                knobMin.AnchorPoint = Vector2.new(0.5, 0.5)
                knobMin.Size = UDim2.fromOffset(14, 14)
                knobMin.BackgroundColor3 = EterniumUI_Theme.Accent
                knobMin.BorderSizePixel = 0
                knobMin.ZIndex = 2
                knobMin.Parent = track
                EterniumUI._Internal.EterniumUI_AddRadius(knobMin, 7)
                local knobMax = Instance.new("Frame")
                knobMax.AnchorPoint = Vector2.new(0.5, 0.5)
                knobMax.Size = UDim2.fromOffset(14, 14)
                knobMax.BackgroundColor3 = EterniumUI_Theme.Accent
                knobMax.BorderSizePixel = 0
                knobMax.ZIndex = 2
                knobMax.Parent = track
                EterniumUI._Internal.EterniumUI_AddRadius(knobMax, 7)
                local cap = Instance.new("TextButton")
                cap.Position = UDim2.fromOffset(14, 25)
                cap.Size = UDim2.new(1, -28, 0, 34)
                cap.BackgroundTransparency = 1
                cap.Text = ""
                cap.AutoButtonColor = false
                cap.ZIndex = 3
                cap.Parent = row
                local function fmt(n) return EterniumUI._Internal.EterniumUI_FormatStep(n, st) end
                local renderedMin, renderedMax
                local function refreshVisual()
                    local rMin = (mx - mn) == 0 and 0 or (obj.MinValue - mn) / (mx - mn)
                    local rMax = (mx - mn) == 0 and 0 or (obj.MaxValue - mn) / (mx - mn)
                    fill.Position = UDim2.new(rMin, 0, 0, 0)
                    fill.Size = UDim2.new(rMax - rMin, 0, 1, 0)
                    knobMin.Position = UDim2.new(rMin, 0, 0.5, 0)
                    knobMax.Position = UDim2.new(rMax, 0, 0.5, 0)
                    vl.Text = fmt(obj.MinValue) .. " - " .. fmt(obj.MaxValue)
                    renderedMin, renderedMax = obj.MinValue, obj.MaxValue
                end
                EterniumUI._Internal.EterniumUI_Paint(function()
                    track.BackgroundColor3 = EterniumUI_Theme.Border
                    fill.BackgroundColor3 = EterniumUI_Theme.Accent
                    knobMin.BackgroundColor3 = EterniumUI_Theme.Accent
                    knobMax.BackgroundColor3 = EterniumUI_Theme.Accent
                    refreshVisual()
                end, obj)
                local function applyVisualMin(raw)
                    local v = math.min(EterniumUI._Internal.EterniumUI_Snap(raw, mn, mx, st), obj.MaxValue)
                    obj.MinValue = v
                    if renderedMin == obj.MinValue and renderedMax == obj.MaxValue then return end
                    refreshVisual()
                end
                local function applyVisualMax(raw)
                    local v = math.max(EterniumUI._Internal.EterniumUI_Snap(raw, mn, mx, st), obj.MinValue)
                    obj.MaxValue = v
                    if renderedMin == obj.MinValue and renderedMax == obj.MaxValue then return end
                    refreshVisual()
                end
                local function applyFinal(silent)
                    if not silent then
                        if obj.MinValue ~= lastCallbackMin or obj.MaxValue ~= lastCallbackMax then
                            lastCallbackMin = obj.MinValue
                            lastCallbackMax = obj.MaxValue
                            EterniumUI._Internal.EterniumUI_SafeUserCall(cb, { obj.MinValue, obj.MaxValue })
                            if obj.Flag and EterniumUI_Window.AutoSave then
                                EterniumUI_Window.ConfigData[id] = { type = "range", value = { obj.MinValue, obj.MaxValue } }
                                EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                            end
                        end
                    end
                end
                local function fromPtr(x)
                    local w = track.AbsoluteSize.X
                    if w <= 0 then return 0 end
                    return mn + EterniumUI._Internal.EterniumUI_Clamp((x - track.AbsolutePosition.X) / w, 0, 1) * (mx - mn)
                end
                cap.InputBegan:Connect(function(i)
                    if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
                    local value = fromPtr(i.Position.X)
                    local useMin = math.abs(value - obj.MinValue) <= math.abs(value - obj.MaxValue)
                    local apply = useMin and applyVisualMin or applyVisualMax
                    apply(value)
                    EterniumUI._Internal.EterniumUI_StartPointer(i, function(event) apply(fromPtr(event.Position.X)) end, function() applyFinal(false) end)
                end)
                function obj:Set(values, silent)
                    if type(values) == "table" then
                        local low = EterniumUI._Internal.EterniumUI_Snap(values[1] or mn, mn, mx, st)
                        local high = EterniumUI._Internal.EterniumUI_Snap(values[2] or mx, mn, mx, st)
                        obj.MinValue, obj.MaxValue = math.min(low, high), math.max(low, high)
                    end
                    lastCallbackMin, lastCallbackMax = obj.MinValue, obj.MaxValue
                    refreshVisual()
                    if not silent then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(cb, { obj.MinValue, obj.MaxValue })
                        if obj.Flag and EterniumUI_Window.AutoSave then
                            EterniumUI_Window.ConfigData[id] = { type = "range", value = { obj.MinValue, obj.MaxValue } }
                            EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                        end
                    end
                end
                refreshVisual()
                EterniumUI_ResponsiveSlider(data, row, tl, vl, track, cap, nil, { fmt(mn) .. " - " .. fmt(mx) })
                EterniumUI_Window:_RegisterElement(obj)
                obj._row = row
                return obj
            end

            function tab:AddBanner(o)
                local page = elementParent
                o = o or {}
                local holder = Instance.new("Frame")
                holder.Size = UDim2.new(1, 0, 0, o.Height or 96)
                holder.BackgroundColor3 = EterniumUI_Theme.Card
                holder.BorderSizePixel = 0
                holder.ClipsDescendants = true
                EterniumUI._Internal.EterniumUI_LayoutChild(page, holder)
                EterniumUI._Internal.EterniumUI_AddRadius(holder, "Theme")
                EterniumUI._Internal.EterniumUI_AddStroke(holder, EterniumUI_Theme.Border)
                EterniumUI._Internal.EterniumUI_RegTrans(holder)
                EterniumUI._Internal.EterniumUI_Paint(function() holder.BackgroundColor3 = EterniumUI_Theme.Card end)
                if o.Image then
                    local img = Instance.new("ImageLabel")
                    img.Size = UDim2.new(1, 0, 1, 0)
                    img.BackgroundTransparency = 1
                    img.Image = o.Image
                    img.ScaleType = Enum.ScaleType.Crop
                    img.Parent = holder
                    EterniumUI._Internal.EterniumUI_AddRadius(img, "Theme")
                end
                local titleLbl, subLbl
                if o.Title then
                    titleLbl = Instance.new("TextLabel")
                    titleLbl.Size = UDim2.new(1, -20, 0, 22)
                    titleLbl.Position = UDim2.new(0, 14, 0, 12)
                    titleLbl.BackgroundTransparency = 1
                    titleLbl.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.Title)
                    titleLbl.Font = EterniumUI_Brand.Font
                    titleLbl.TextSize = 16
                    titleLbl.TextColor3 = o.TextColor or EterniumUI_Theme.Text
                    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
                    titleLbl.Parent = holder
                    EterniumUI._Internal.EterniumUI_Paint(function() titleLbl.TextColor3 = o.TextColor or EterniumUI_Theme.Text end)
                end
                if o.SubTitle then
                    subLbl = Instance.new("TextLabel")
                    subLbl.Size = UDim2.new(1, -20, 0, 16)
                    subLbl.Position = UDim2.new(0, 14, 0, 36)
                    subLbl.BackgroundTransparency = 1
                    subLbl.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.SubTitle)
                    subLbl.Font = EterniumUI_Brand.FontBody
                    subLbl.TextSize = 12
                    subLbl.TextColor3 = o.SubColor or EterniumUI_Theme.TextDim
                    subLbl.TextXAlignment = Enum.TextXAlignment.Left
                    subLbl.Parent = holder
                    EterniumUI._Internal.EterniumUI_Paint(function() subLbl.TextColor3 = o.SubColor or EterniumUI_Theme.TextDim end)
                end
                local titleSource, subSource = o.Title or "", o.SubTitle or ""
                local function updateSearch()
                    EterniumUI._Internal.EterniumUI_SetSearchText(holder, titleLbl and titleLbl.Text or "", subLbl and subLbl.Text or "", titleSource, subSource)
                end
                local titleBinding = titleLbl and EterniumUI._Internal.EterniumUI_BindText(titleLbl, "Text", titleSource, holder, updateSearch)
                local subBinding = subLbl and EterniumUI._Internal.EterniumUI_BindText(subLbl, "Text", subSource, holder, updateSearch)
                if not titleLbl and not subLbl then updateSearch() end
                local obj = {}
                function obj:SetTitle(x)
                    titleSource = x or ""
                    if titleBinding then EterniumUI._Internal.EterniumUI_SetTextSource(titleBinding, titleSource) else updateSearch() end
                end
                function obj:SetSubtitle(x)
                    subSource = x or ""
                    if subBinding then EterniumUI._Internal.EterniumUI_SetTextSource(subBinding, subSource) else updateSearch() end
                end
                obj._holder = holder
                return obj
            end

            function tab:AddDropdown(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                EterniumUI_ValidateFlag(o.Flag)
                local values = o.Values or o.Options or {}
                local cb = o.Callback or function() end
                local multi = o.Multi == true
                local allowNull = o.AllowNull == true
                local disabledValues = type(o.DisabledValues) == "table" and o.DisabledValues or {}
                local function isDisabledValue(value)
                    return disabledValues[value] == true or table.find(disabledValues, value) ~= nil
                end
                local function displayValue(value)
                    return tostring(value)
                end
                local id = o.Flag or o.Id or o.Title or "dropdown_" .. os.clock()
                local defaultVal
                if multi then
                    if type(o.Default) == "table" then
                        defaultVal = EterniumUI._Internal.EterniumUI_Copy(o.Default)
                    elseif o.Default ~= nil then
                        defaultVal = { o.Default }
                    else
                        defaultVal = {}
                    end
                else
                    defaultVal = o.Default
                end
                local obj = {
                    Value = multi and EterniumUI._Internal.EterniumUI_Copy(defaultVal) or defaultVal,
                    Id = id, Flag = o.Flag,
                    Type = multi and "multi" or "dropdown",
                    Default = multi and EterniumUI._Internal.EterniumUI_Copy(defaultVal) or defaultVal
                }
                local row = EterniumUI._Internal.EterniumUI_NewRow(page, EterniumUI_Visual.RowHeight, obj)
                local titleLabel, descriptionLabel = EterniumUI._Internal.EterniumUI_RowTitle(row, o.Title or "Dropdown", o.Description, 200, obj)
                local trigger = Instance.new("TextButton")
                trigger.Size = UDim2.fromOffset(170, 28)
                trigger.Position = UDim2.new(1, -184, 0.5, -14)
                trigger.BackgroundColor3 = EterniumUI_Theme.Background
                trigger.BorderSizePixel = 0
                trigger.Text = ""
                trigger.AutoButtonColor = false
                trigger.Parent = row
                EterniumUI_ResponsiveRow(data, row, titleLabel, descriptionLabel, trigger)
                local tst = EterniumUI._Internal.EterniumUI_AddStroke(trigger, EterniumUI_Theme.Border)
                EterniumUI._Internal.EterniumUI_AddRadius(trigger, "Theme")
                EterniumUI._Internal.EterniumUI_RegTrans(trigger)
                local trigText = Instance.new("TextLabel")
                trigText.Size = UDim2.new(1, -34, 1, 0)
                trigText.Position = UDim2.fromOffset(12, 0)
                trigText.BackgroundTransparency = 1
                trigText.Font = EterniumUI_Brand.FontBody
                trigText.TextSize = 12
                trigText.TextColor3 = EterniumUI_Theme.Text
                trigText.TextXAlignment = Enum.TextXAlignment.Left
                trigText.TextTruncate = Enum.TextTruncate.AtEnd
                trigText.Parent = trigger
                local function updateTrigger()
                    if multi then
                        local labels = {}
                        for _, value in ipairs(obj.Value) do table.insert(labels, displayValue(value)) end
                        trigText.Text = #labels > 0 and table.concat(labels, ", ") or EterniumUI_Locale.None
                    else
                        trigText.Text = obj.Value == nil and EterniumUI_Locale.None or displayValue(obj.Value)
                    end
                end
                EterniumUI._Internal.EterniumUI_BindLocaleRefresh(row, updateTrigger)
                local sign = EterniumUI._Internal.EterniumUI_CreateIcon(trigger, "chevron-down", 14)
                if sign then
                    sign.AnchorPoint = Vector2.new(1, 0.5)
                    sign.Position = UDim2.new(1, -8, 0.5, 0)
                    sign.ImageColor3 = EterniumUI_Theme.TextDim
                end
                EterniumUI._Internal.EterniumUI_Paint(function()
                    trigger.BackgroundColor3 = EterniumUI_Theme.Background
                    trigText.TextColor3 = EterniumUI_Theme.Text
                    if (multi and #obj.Value == 0) or (not multi and obj.Value == nil) then trigText.Text = EterniumUI_Locale.None end
                    if sign and sign:IsA("ImageLabel") then sign.ImageColor3 = EterniumUI_Theme.TextDim end
                end, obj)
                trigger.MouseEnter:Connect(function() EterniumUI._Internal.EterniumUI_Animate(tst, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.BorderHover }):Play() end)
                trigger.MouseLeave:Connect(function() EterniumUI._Internal.EterniumUI_Animate(tst, EterniumUI_Ease.Fast, { Color = EterniumUI_Theme.Border }):Play() end)
                local entry = {
                    trigger = trigger,
                    sign = sign,
                    windowFrame = frame,
                    width = 184,
                    searchable = o.Searchable and true or false,
                    virtualized = o.Virtualized == true,
                    multi = multi,
                    allowNull = allowNull,
                    isDisabled = isDisabledValue,
                    optionHeight = tonumber(o.OptionHeight),
                    optionImageSize = tonumber(o.OptionImageSize),
                    getImage = type(o.OptionImage) == "function" and o.OptionImage or nil,
                    loadImage = type(o.LoadOptionImage) == "function" and o.LoadOptionImage or nil,
                    getValues = function() return values end,
                    getValue = function() return obj.Value end,
                    getDisplay = type(o.DisplayValue) == "function" and o.DisplayValue or displayValue,
                    pick = function(v)
                        if isDisabledValue(v) then return end
                        if multi then
                            local found = false
                            for i, item in ipairs(obj.Value) do
                                if item == v then table.remove(obj.Value, i); found = true; break end
                            end
                            if not found then table.insert(obj.Value, v) end
                            updateTrigger()
                            EterniumUI._Internal.EterniumUI_SafeUserCall(cb, EterniumUI._Internal.EterniumUI_Copy(obj.Value))
                            if obj.Flag and EterniumUI_Window.AutoSave then
                                EterniumUI_Window.ConfigData[id] = { type = "multi", value = EterniumUI._Internal.EterniumUI_Copy(obj.Value) }
                                EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                            end
                        else
                            if allowNull and obj.Value == v then
                                obj:Set(nil, false)
                            else
                                obj:Set(v, false)
                            end
                        end
                    end,
                }
                function obj:SetDisabledValues(newValues)
                    disabledValues = type(newValues) == "table" and newValues or {}
                    if EterniumUI_DropdownCurrent == entry and entry.refreshOptions then entry.refreshOptions() end
                    return true
                end
                function obj:Set(v, silent)
                    if multi then
                        obj.Value = type(v) == "table" and EterniumUI._Internal.EterniumUI_Copy(v) or {}
                    else
                        obj.Value = v
                    end
                    updateTrigger()
                    if EterniumUI_DropdownCurrent == entry and entry.refreshTheme then entry.refreshTheme() end
                    if not silent then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(cb, multi and EterniumUI._Internal.EterniumUI_Copy(obj.Value) or obj.Value)
                        if obj.Flag and EterniumUI_Window.AutoSave then
                            EterniumUI_Window.ConfigData[id] = { type = multi and "multi" or "dropdown", value = multi and EterniumUI._Internal.EterniumUI_Copy(obj.Value) or obj.Value }
                            EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                        end
                    end
                end
                function obj:SetValues(newValues)
                    values = type(newValues) == "table" and newValues or {}
                    if EterniumUI_DropdownCurrent == entry then EterniumUI._Internal.EterniumUI_CloseDropdown() end
                    return true
                end
                obj.getValues = function() return values end
                trigger.Activated:Connect(function() EterniumUI._Internal.EterniumUI_OpenDropdown(entry) end)
                EterniumUI_Window:_RegisterElement(obj)
                obj._row = row
                return obj
            end

            function tab:AddInput(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                EterniumUI_ValidateFlag(o.Flag)
                local cb = o.Callback or function() end
                local id = o.Flag or o.Id or o.Title or "input_" .. os.clock()
                local obj = { Value = o.Default or "", Id = id, Flag = o.Flag, Type = "input", Default = o.Default or "" }
                local allowEmpty = o.AllowEmpty ~= false
                local emptyReset = tostring(o.EmptyReset ~= nil and o.EmptyReset or obj.Default or "")
                local row = EterniumUI._Internal.EterniumUI_NewRow(page, EterniumUI_Visual.RowHeight, obj)
                local titleLabel, descriptionLabel = EterniumUI._Internal.EterniumUI_RowTitle(row, o.Title or "Input", o.Description, 200, obj)
                local box = Instance.new("TextBox")
                box.Size = UDim2.fromOffset(170, 28)
                box.Position = UDim2.new(1, -184, 0.5, -14)
                box.BackgroundColor3 = EterniumUI_Theme.Background
                box.BorderSizePixel = 0
                box.Text = obj.Value
                box.Font = EterniumUI_Brand.FontMono
                box.TextSize = 12
                box.TextColor3 = EterniumUI_Theme.Text
                box.PlaceholderText = EterniumUI._Internal.EterniumUI_NormalizeText(o.Placeholder or "...")
                box.PlaceholderColor3 = EterniumUI_Theme.TextDim
                box.TextXAlignment = Enum.TextXAlignment.Left
                box.ClearTextOnFocus = o.ClearTextOnFocus == true
                box.Parent = row
                EterniumUI._Internal.EterniumUI_BindText(box, "PlaceholderText", o.Placeholder or "...", row)
                EterniumUI_ResponsiveRow(data, row, titleLabel, descriptionLabel, box)
                local bst = EterniumUI._Internal.EterniumUI_AddStroke(box, EterniumUI_Theme.Border)
                EterniumUI._Internal.EterniumUI_AddRadius(box, "Theme")
                EterniumUI._Internal.EterniumUI_RegTrans(box)
                EterniumUI._Internal.EterniumUI_Paint(function()
                    box.BackgroundColor3 = EterniumUI_Theme.Background
                    box.TextColor3 = EterniumUI_Theme.Text
                    box.PlaceholderColor3 = EterniumUI_Theme.TextDim
                    if UserInputService:GetFocusedTextBox() == box then bst.Color = EterniumUI_Theme.Accent end
                end, obj)
                local bpad = Instance.new("UIPadding")
                bpad.PaddingLeft = UDim.new(0, 10); bpad.PaddingRight = UDim.new(0, 10); bpad.Parent = box
                EterniumUI._Internal.EterniumUI_Connect(box, box.Focused, function() bst.Color = EterniumUI_Theme.Accent end)
                EterniumUI._Internal.EterniumUI_Connect(box, box.FocusLost, function()
                    bst.Color = EterniumUI_Theme.Border
                    obj:Set(box.Text, false)
                end)
                function obj:Set(t, silent)
                    local value = tostring(t or "")
                    if not allowEmpty and value:match("^%s*$") then value = emptyReset end
                    obj.Value = value
                    box.Text = obj.Value
                    if not silent then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(cb, obj.Value)
                        if obj.Flag and EterniumUI_Window.AutoSave then
                            EterniumUI_Window.ConfigData[id] = { type = "input", value = t }
                            EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                        end
                    end
                end
                obj._box = box
                EterniumUI_Window:_RegisterElement(obj)
                obj._row = row
                return obj
            end

            function tab:AddTextArea(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                EterniumUI_ValidateFlag(o.Flag)
                local cb = o.Callback or function() end
                local id = o.Flag or o.Id or o.Title or "textarea_" .. os.clock()
                local obj = { Value = o.Default or "", Id = id, Flag = o.Flag, Type = "textarea", Default = o.Default or "" }
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 116)
                row.BackgroundTransparency = 1
                row.BorderSizePixel = 0
                EterniumUI._Internal.EterniumUI_LayoutChild(page, row)
                local tl = Instance.new("TextLabel")
                tl.Position = UDim2.fromOffset(14, 11)
                tl.Size = UDim2.new(1, -24, 0, 16)
                tl.BackgroundTransparency = 1
                tl.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.Title or "Text Area")
                obj._titleLabel = tl
                tl.Font = EterniumUI_Brand.FontMedium; tl.TextSize = EterniumUI_Visual.ControlText; tl.TextColor3 = EterniumUI_Theme.Text
                tl.TextXAlignment = Enum.TextXAlignment.Left
                tl.Parent = row
                EterniumUI._Internal.EterniumUI_BindText(tl, "Text", o.Title or "Text Area", row, function(translated)
                    EterniumUI._Internal.EterniumUI_SetSearchText(row, translated, EterniumUI._Internal.EterniumUI_NormalizeText(o.Description), o.Title or "Text Area", o.Description)
                end)
                EterniumUI._Internal.EterniumUI_Paint(function() tl.TextColor3 = EterniumUI_Theme.Text end, obj)
                local box = Instance.new("TextBox")
                box.Size = UDim2.new(1, -28, 0, 76)
                box.Position = UDim2.fromOffset(14, 34)
                box.BackgroundColor3 = EterniumUI_Theme.Background
                box.BorderSizePixel = 0
                box.Text = obj.Value
                box.Font = EterniumUI_Brand.FontMono; box.TextSize = 12; box.TextColor3 = EterniumUI_Theme.Text
                box.PlaceholderText = EterniumUI._Internal.EterniumUI_NormalizeText(o.Placeholder or "...")
                box.PlaceholderColor3 = EterniumUI_Theme.TextDim
                box.TextXAlignment = Enum.TextXAlignment.Left
                box.TextYAlignment = Enum.TextYAlignment.Top
                box.TextWrapped = true
                box.ClearTextOnFocus = false
                box.MultiLine = true
                box.Parent = row
                EterniumUI._Internal.EterniumUI_BindText(box, "PlaceholderText", o.Placeholder or "...", row)
                local bst = EterniumUI._Internal.EterniumUI_AddStroke(box, EterniumUI_Theme.Border)
                EterniumUI._Internal.EterniumUI_AddRadius(box, "Theme")
                EterniumUI._Internal.EterniumUI_RegTrans(box)
                EterniumUI._Internal.EterniumUI_Paint(function()
                    box.BackgroundColor3 = EterniumUI_Theme.Background
                    box.TextColor3 = EterniumUI_Theme.Text
                    box.PlaceholderColor3 = EterniumUI_Theme.TextDim
                    if UserInputService:GetFocusedTextBox() == box then bst.Color = EterniumUI_Theme.Accent end
                end, obj)
                local bpad = Instance.new("UIPadding")
                bpad.PaddingLeft = UDim.new(0, 10); bpad.PaddingRight = UDim.new(0, 10)
                bpad.PaddingTop = UDim.new(0, 8); bpad.PaddingBottom = UDim.new(0, 8); bpad.Parent = box
                EterniumUI._Internal.EterniumUI_Connect(box, box.Focused, function() bst.Color = EterniumUI_Theme.Accent end)
                EterniumUI._Internal.EterniumUI_Connect(box, box.FocusLost, function()
                    bst.Color = EterniumUI_Theme.Border
                    obj:Set(box.Text, false)
                end)
                function obj:Set(t, silent)
                    obj.Value = t or ""
                    box.Text = obj.Value
                    if not silent then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(cb, obj.Value)
                        if obj.Flag and EterniumUI_Window.AutoSave then
                            EterniumUI_Window.ConfigData[id] = { type = "textarea", value = t }
                            EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                        end
                    end
                end
                obj._box = box
                EterniumUI_Window:_RegisterElement(obj)
                obj._row = row
                return obj
            end

            function tab:AddProgressBar(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                local obj = { Value = o.Default or 0 }
                local row = EterniumUI._Internal.EterniumUI_NewRow(page, 50, obj)
                local tl = Instance.new("TextLabel")
                tl.Position = UDim2.fromOffset(14, 11)
                tl.Size = UDim2.new(0.7, -22, 0, 16)
                tl.BackgroundTransparency = 1
                tl.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.Title or "Progress")
                obj._titleLabel = tl
                tl.Font = EterniumUI_Brand.FontMedium; tl.TextSize = EterniumUI_Visual.ControlText; tl.TextColor3 = EterniumUI_Theme.Text
                tl.TextXAlignment = Enum.TextXAlignment.Left
                tl.TextTruncate = Enum.TextTruncate.AtEnd
                tl.Parent = row
                EterniumUI._Internal.EterniumUI_BindText(tl, "Text", o.Title or "Progress", row, function(translated)
                    EterniumUI._Internal.EterniumUI_SetSearchText(row, translated, EterniumUI._Internal.EterniumUI_NormalizeText(o.Description), o.Title or "Progress", o.Description)
                end)
                EterniumUI._Internal.EterniumUI_Paint(function() tl.TextColor3 = EterniumUI_Theme.Text end, obj)
                local vl = Instance.new("TextLabel")
                vl.AnchorPoint = Vector2.new(1, 0)
                vl.Position = UDim2.new(1, -14, 0, 11)
                vl.Size = UDim2.new(0.3, -14, 0, 16)
                vl.BackgroundTransparency = 1
                vl.Font = EterniumUI_Brand.FontMono; vl.TextSize = 12; vl.TextColor3 = EterniumUI_Theme.Accent
                vl.TextXAlignment = Enum.TextXAlignment.Right
                vl.TextTruncate = Enum.TextTruncate.AtEnd
                vl.Text = tostring(obj.Value) .. "%"
                vl.Parent = row
                EterniumUI._Internal.EterniumUI_Paint(function() vl.TextColor3 = EterniumUI_Theme.Accent end, obj)
                local track = Instance.new("Frame")
                track.Position = UDim2.fromOffset(14, 34)
                track.Size = UDim2.new(1, -28, 0, 4)
                track.BackgroundColor3 = EterniumUI_Theme.Border
                track.BorderSizePixel = 0
                track.Parent = row
                EterniumUI._Internal.EterniumUI_AddRadius(track, 2)
                local fill = Instance.new("Frame")
                fill.Size = UDim2.new(obj.Value / 100, 0, 1, 0)
                fill.BackgroundColor3 = EterniumUI_Theme.Accent
                fill.BorderSizePixel = 0
                fill.Parent = track
                EterniumUI._Internal.EterniumUI_AddRadius(fill, 2)
                EterniumUI._Internal.EterniumUI_Paint(function()
                    track.BackgroundColor3 = EterniumUI_Theme.Border
                    fill.BackgroundColor3 = EterniumUI_Theme.Accent
                end, obj)
                function obj:Set(val)
                    obj.Value = EterniumUI._Internal.EterniumUI_Clamp(val, 0, 100)
                    EterniumUI._Internal.EterniumUI_Animate(fill, TweenInfo.new(0.2, Enum.EasingStyle.Quint), { Size = UDim2.new(obj.Value / 100, 0, 1, 0) }):Play()
                    vl.Text = tostring(obj.Value) .. "%"
                end
                obj._row = row
                return obj
            end

            function tab:AddColorPicker(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                EterniumUI_ValidateFlag(o.Flag)
                local cb = o.Callback or function() end
                local id = o.Flag or o.Id or o.Title or "color_" .. os.clock()
                local def = o.Default or Color3.fromRGB(255, 255, 255)
                local obj = { Value = def, Id = id, Flag = o.Flag, Type = "color", Default = def }

                local h, s, v = def:ToHSV()

                local ROW_H = EterniumUI_Visual.RowHeight
                local BODY_H = 184

                local row = EterniumUI._Internal.EterniumUI_NewRow(page, ROW_H, obj)

                local header = Instance.new("TextButton")
                header.Text = ""
                header.AutoButtonColor = false
                header.Name = "Header"
                header.Size = UDim2.new(1, 0, 0, ROW_H)
                header.Position = UDim2.fromOffset(0, 0)
                header.BackgroundTransparency = 1
                header.Parent = row

                local lbl = Instance.new("TextLabel")
                lbl.Position = UDim2.fromOffset(14, 0)
                lbl.Size = UDim2.new(1, -80, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = EterniumUI._Internal.EterniumUI_NormalizeText(o.Title or "Color")
                obj._titleLabel = lbl
                lbl.Font = EterniumUI_Brand.FontMedium
                lbl.TextSize = EterniumUI_Visual.ControlText
                lbl.TextColor3 = EterniumUI_Theme.Text
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = header
                EterniumUI._Internal.EterniumUI_BindText(lbl, "Text", o.Title or "Color", row, function(translated)
                    EterniumUI._Internal.EterniumUI_SetSearchText(row, translated, EterniumUI._Internal.EterniumUI_NormalizeText(o.Description), o.Title or "Color", o.Description)
                end)
                EterniumUI._Internal.EterniumUI_Paint(function() lbl.TextColor3 = EterniumUI_Theme.Text end, obj)

                local swatch = Instance.new("Frame")
                swatch.AnchorPoint = Vector2.new(1, 0.5)
                swatch.Size = UDim2.fromOffset(28, 28)
                swatch.Position = UDim2.new(1, -52, 0.5, 0)
                swatch.BackgroundColor3 = def
                swatch.BorderSizePixel = 0
                swatch.Parent = header
                EterniumUI._Internal.EterniumUI_AddStroke(swatch, EterniumUI_Theme.Border)
                EterniumUI._Internal.EterniumUI_AddRadius(swatch, "Theme")

                local chev = EterniumUI._Internal.EterniumUI_CreateIcon(header, "chevron-down", 14)
                if chev then
                    chev.AnchorPoint = Vector2.new(1, 0.5)
                    chev.Position = UDim2.new(1, -14, 0.5, 0)
                    chev.ImageColor3 = EterniumUI_Theme.TextDim
                end
                EterniumUI._Internal.EterniumUI_Paint(function()
                    if chev and chev:IsA("ImageLabel") then chev.ImageColor3 = EterniumUI_Theme.TextDim end
                end, obj)

                local panel = Instance.new("Frame")
                panel.Position = UDim2.fromOffset(1, ROW_H)
                panel.Size = UDim2.new(1, -2, 0, 0)
                panel.BackgroundColor3 = EterniumUI_Theme.Background
                panel.BorderSizePixel = 0
                panel.ClipsDescendants = true
                panel.Parent = row
                EterniumUI._Internal.EterniumUI_RegTrans(panel)
                EterniumUI._Internal.EterniumUI_Paint(function() panel.BackgroundColor3 = EterniumUI_Theme.Background end, obj)

                local canvasBg = Instance.new("Frame")
                canvasBg.Position = UDim2.fromOffset(12, 12)
                canvasBg.Size = UDim2.new(1, -60, 0, 120)
                canvasBg.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                canvasBg.BorderSizePixel = 0
                canvasBg.Parent = panel
                EterniumUI._Internal.EterniumUI_AddRadius(canvasBg, 6)
                EterniumUI._Internal.EterniumUI_AddStroke(canvasBg, EterniumUI_Theme.Border, 1)
                EterniumUI._Internal.EterniumUI_Paint(function()
                    canvasBg.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                end, obj)

                local whiteGrad = Instance.new("Frame")
                whiteGrad.Size = UDim2.new(1, 0, 1, 0)
                whiteGrad.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                whiteGrad.BorderSizePixel = 0
                whiteGrad.Parent = canvasBg
                EterniumUI._Internal.EterniumUI_AddRadius(whiteGrad, 6)
                local wg = Instance.new("UIGradient")
                wg.Color = ColorSequence.new(Color3.new(1, 1, 1))
                wg.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                })
                wg.Parent = whiteGrad

                local blackGrad = Instance.new("Frame")
                blackGrad.Size = UDim2.new(1, 0, 1, 0)
                blackGrad.BackgroundColor3 = Color3.new(0, 0, 0)
                blackGrad.BorderSizePixel = 0
                blackGrad.Parent = canvasBg
                EterniumUI._Internal.EterniumUI_AddRadius(blackGrad, 6)
                local bg2 = Instance.new("UIGradient")
                bg2.Rotation = 90
                bg2.Color = ColorSequence.new(Color3.new(0, 0, 0))
                bg2.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0),
                })
                bg2.Parent = blackGrad

                local svCursor = Instance.new("Frame")
                svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
                svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
                svCursor.Size = UDim2.fromOffset(12, 12)
                svCursor.BackgroundColor3 = Color3.new(1, 1, 1)
                svCursor.BorderSizePixel = 0
                svCursor.ZIndex = 5
                svCursor.Parent = canvasBg
                EterniumUI._Internal.EterniumUI_AddRadius(svCursor, 6)
                EterniumUI._Internal.EterniumUI_AddStroke(svCursor, Color3.new(0, 0, 0), 2)

                local hueBar = Instance.new("Frame")
                hueBar.Position = UDim2.new(1, -40, 0, 12)
                hueBar.Size = UDim2.fromOffset(20, 120)
                hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
                hueBar.BorderSizePixel = 0
                hueBar.Parent = panel
                EterniumUI._Internal.EterniumUI_AddRadius(hueBar, 6)
                EterniumUI._Internal.EterniumUI_AddStroke(hueBar, EterniumUI_Theme.Border, 1)

                local hueGrad = Instance.new("UIGradient")
                hueGrad.Rotation = 90
                hueGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
                })
                hueGrad.Parent = hueBar

                local hueCursor = Instance.new("Frame")
                hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
                hueCursor.Position = UDim2.new(0.5, 0, h, 0)
                hueCursor.Size = UDim2.new(1, 4, 0, 4)
                hueCursor.BackgroundColor3 = Color3.new(1, 1, 1)
                hueCursor.BorderSizePixel = 0
                hueCursor.ZIndex = 5
                hueCursor.Parent = hueBar
                EterniumUI._Internal.EterniumUI_AddRadius(hueCursor, 2)
                EterniumUI._Internal.EterniumUI_AddStroke(hueCursor, Color3.new(0, 0, 0), 2)

                local bottomRow = Instance.new("Frame")
                bottomRow.Position = UDim2.fromOffset(12, 144)
                bottomRow.Size = UDim2.new(1, -24, 0, 28)
                bottomRow.BackgroundTransparency = 1
                bottomRow.Parent = panel

                local preview = Instance.new("Frame")
                preview.Size = UDim2.new(0, 28, 1, 0)
                preview.BackgroundColor3 = def
                preview.BorderSizePixel = 0
                preview.Parent = bottomRow
                EterniumUI._Internal.EterniumUI_AddRadius(preview, 6)
                EterniumUI._Internal.EterniumUI_AddStroke(preview, EterniumUI_Theme.Border, 1)

                local hexBox = Instance.new("TextBox")
                hexBox.Position = UDim2.fromOffset(36, 0)
                hexBox.Size = UDim2.new(1, -36, 1, 0)
                hexBox.BackgroundColor3 = EterniumUI_Theme.Card
                hexBox.BorderSizePixel = 0
                hexBox.Text = string.format("#%02X%02X%02X",
                    math.floor(def.R * 255 + 0.5),
                    math.floor(def.G * 255 + 0.5),
                    math.floor(def.B * 255 + 0.5))
                hexBox.Font = EterniumUI_Brand.FontMono
                hexBox.TextSize = 13
                hexBox.TextColor3 = EterniumUI_Theme.Text
                hexBox.TextXAlignment = Enum.TextXAlignment.Center
                hexBox.ClearTextOnFocus = false
                hexBox.Parent = bottomRow
                EterniumUI._Internal.EterniumUI_AddRadius(hexBox, 6)
                EterniumUI._Internal.EterniumUI_AddStroke(hexBox, EterniumUI_Theme.Border, 1)
                EterniumUI._Internal.EterniumUI_Paint(function()
                    hexBox.BackgroundColor3 = EterniumUI_Theme.Card
                    hexBox.TextColor3 = EterniumUI_Theme.Text
                end, obj)

                local updateScheduled = false
                local colorGeneration = 0
                local function refreshUI()
                    local col = Color3.fromHSV(h, s, v)
                    obj.Value = col
                    swatch.BackgroundColor3 = col
                    preview.BackgroundColor3 = col
                    canvasBg.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                    svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
                    hueCursor.Position = UDim2.new(0.5, 0, h, 0)
                    if not hexBox:IsFocused() then
                        hexBox.Text = string.format("#%02X%02X%02X",
                            math.floor(col.R * 255 + 0.5),
                            math.floor(col.G * 255 + 0.5),
                            math.floor(col.B * 255 + 0.5))
                    end
                end

                local function fire()
                    if updateScheduled then return end
                    updateScheduled = true
                    local generation = colorGeneration
                    local function flush(detachedCallback)
                        if not updateScheduled or generation ~= colorGeneration then return end
                        updateScheduled = false
                        if EterniumUI_Window._pendingColorUpdates[obj] == flush then EterniumUI_Window._pendingColorUpdates[obj] = nil end
                        if EterniumUI_Destroyed or not row.Parent then return end
                        local col, saveName, revision = obj.Value, nil, EterniumUI_Window._configRevision
                        local function scheduleColorSave()
                            if not obj.Flag or not EterniumUI_Window.AutoSave then return false end
                            local current = obj.Value
                            EterniumUI_Window.ConfigData[id] = {
                                type = "color",
                                value = {
                                    math.floor(current.R * 255 + 0.5),
                                    math.floor(current.G * 255 + 0.5),
                                    math.floor(current.B * 255 + 0.5),
                                }
                            }
                            return EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                        end
                        local originalName = EterniumUI_Window.CurrentConfig
                        if scheduleColorSave() then saveName = originalName end
                        local function notifyColor()
                            EterniumUI._Internal.EterniumUI_SafeUserCall(cb, col)

                            if saveName and not EterniumUI_Destroyed and row.Parent and EterniumUI_Window.CurrentConfig == saveName and EterniumUI_Window._configRevision == revision then
                                scheduleColorSave()
                            end
                        end

                        if detachedCallback then task.spawn(notifyColor) else notifyColor() end
                    end
                    EterniumUI_Window._pendingColorUpdates[obj] = flush
                    task.delay(0.06, flush)
                end

                local function svFromPtr(x, y)
                    local ap = canvasBg.AbsolutePosition
                    local sz = canvasBg.AbsoluteSize
                    s = math.clamp((x - ap.X) / sz.X, 0, 1)
                    v = 1 - math.clamp((y - ap.Y) / sz.Y, 0, 1)
                    refreshUI()
                    fire()
                end

                local function hueFromPtr(y)
                    local ap = hueBar.AbsolutePosition
                    local sz = hueBar.AbsoluteSize
                    h = math.clamp((y - ap.Y) / sz.Y, 0, 1)
                    refreshUI()
                    fire()
                end

                local svCap = Instance.new("TextButton")
                svCap.BackgroundTransparency = 1
                svCap.Size = UDim2.new(1, 0, 1, 0)
                svCap.Text = ""
                svCap.AutoButtonColor = false
                svCap.ZIndex = 4
                svCap.Parent = canvasBg

                svCap.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                        svFromPtr(i.Position.X, i.Position.Y)
                        EterniumUI._Internal.EterniumUI_StartPointer(i, function(event) svFromPtr(event.Position.X, event.Position.Y) end)
                    end
                end)

                local hueCap = Instance.new("TextButton")
                hueCap.BackgroundTransparency = 1
                hueCap.Size = UDim2.new(1, 0, 1, 0)
                hueCap.Text = ""
                hueCap.AutoButtonColor = false
                hueCap.ZIndex = 4
                hueCap.Parent = hueBar

                hueCap.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                        hueFromPtr(i.Position.Y)
                        EterniumUI._Internal.EterniumUI_StartPointer(i, function(event) hueFromPtr(event.Position.Y) end)
                    end
                end)

                hexBox.FocusLost:Connect(function(enter)
                    if not enter then refreshUI(); return end
                    local hex = hexBox.Text:match("^#?(%x%x%x%x%x%x)$")
                    if hex then
                        local r = tonumber(hex:sub(1, 2), 16)
                        local g = tonumber(hex:sub(3, 4), 16)
                        local bl = tonumber(hex:sub(5, 6), 16)
                        local col = Color3.fromRGB(r, g, bl)
                        h, s, v = col:ToHSV()
                        refreshUI()
                        fire()
                    else
                        refreshUI()
                    end
                end)

                local function setOpen(state)
                    if state then
                        EterniumUI._Internal.EterniumUI_Animate(row, EterniumUI_Ease.Med, {
                            Size = UDim2.new(1, 0, 0, ROW_H + BODY_H)
                        }):Play()
                        EterniumUI._Internal.EterniumUI_Animate(panel, EterniumUI_Ease.Med, {
                            Size = UDim2.new(1, -2, 0, BODY_H)
                        }):Play()
                        if chev then
                            EterniumUI._Internal.EterniumUI_Animate(chev, EterniumUI_Ease.Med, { Rotation = 180 }):Play()
                        end
                    else
                        EterniumUI._Internal.EterniumUI_Animate(row, EterniumUI_Ease.Med, {
                            Size = UDim2.new(1, 0, 0, ROW_H)
                        }):Play()
                        EterniumUI._Internal.EterniumUI_Animate(panel, EterniumUI_Ease.Med, {
                            Size = UDim2.new(1, -2, 0, 0)
                        }):Play()
                        if chev then
                            EterniumUI._Internal.EterniumUI_Animate(chev, EterniumUI_Ease.Med, { Rotation = 0 }):Play()
                        end
                    end
                end

                header.Activated:Connect(function()
                    setOpen(row.Size.Y.Offset <= ROW_H)
                end)

                refreshUI()

                function obj:Set(color, silent)
                    colorGeneration = colorGeneration + 1
                    updateScheduled = false
                    EterniumUI_Window._pendingColorUpdates[obj] = nil
                    color = color or Color3.new(1, 1, 1)
                    h, s, v = color:ToHSV()
                    refreshUI()
                    if not silent then
                        if EterniumUI_Window._applying then EterniumUI._Internal.EterniumUI_SafeUserCall(cb, obj.Value) else fire() end
                    end
                end
                function obj:Get()
                    return obj.Value
                end

                EterniumUI_Window:_RegisterElement(obj)
                obj._row = row
                return obj
            end

            function tab:AddKeybind(a, b)
                local page = elementParent
                local o = EterniumUI._Internal.EterniumUI_Normalize(a, b)
                EterniumUI_ValidateFlag(o.Flag)
                local onTriggered = o.OnTriggered or o.Callback or function() end
                local onChanged = o.OnChanged or function() end
                local id = o.Flag or o.Id or o.Title or "keybind_" .. os.clock()
                local defaultKey = o.Default or Enum.KeyCode.RightShift
                local defaultMods = type(o.DefaultMods) == "string" and o.DefaultMods or ""
                local obj = { Value = defaultKey, Id = id, Flag = o.Flag, Type = "keybind", Default = defaultKey, DefaultMods = defaultMods, Mods = defaultMods }
                local listening = false
                local pendingKey, pendingMods = nil, nil
                local row = EterniumUI._Internal.EterniumUI_NewRow(page, EterniumUI_Visual.RowHeight, obj)
                local titleLabel, descriptionLabel = EterniumUI._Internal.EterniumUI_RowTitle(row, o.Title or "Keybind", o.Description, 130, obj)
                local kl = Instance.new("TextButton")
                kl.Position = UDim2.new(1, -110, 0.5, -13)
                kl.Size = UDim2.fromOffset(96, 26)
                kl.BackgroundColor3 = EterniumUI_Theme.Background
                kl.BorderSizePixel = 0
                kl.Text = obj.Value and (obj.Mods .. obj.Value.Name) or EterniumUI_Locale.None
                kl.Font = EterniumUI_Brand.FontMedium
                kl.TextSize = 12
                kl.TextColor3 = EterniumUI_Theme.Text
                kl.TextXAlignment = Enum.TextXAlignment.Center
                kl.TextTruncate = Enum.TextTruncate.AtEnd
                kl.AutoButtonColor = false
                kl.Parent = row
                local klst = EterniumUI._Internal.EterniumUI_AddStroke(kl, EterniumUI_Theme.Border)
                EterniumUI._Internal.EterniumUI_AddRadius(kl, "Theme")
                EterniumUI._Internal.EterniumUI_RegTrans(kl)
                EterniumUI._Internal.EterniumUI_Paint(function()
                    kl.BackgroundColor3 = EterniumUI_Theme.Background
                    kl.TextColor3 = EterniumUI_Theme.Text
                    if not listening then
                        klst.Color = EterniumUI_Theme.Border
                        if not obj.Value then kl.Text = EterniumUI_Locale.None end
                    end
                end, obj)
                EterniumUI_ResponsiveRow(data, row, titleLabel, descriptionLabel, kl)
                local function cancelCapture()
                    listening = false
                    pendingKey, pendingMods = nil, nil
                    if EterniumUI_CapturingKeybind == obj then EterniumUI_CapturingKeybind = nil end
                    kl.Text = obj.Value and (obj.Mods .. obj.Value.Name) or EterniumUI_Locale.None
                    klst.Color = EterniumUI_Theme.Border
                end
                obj._cancelCapture = cancelCapture
                function obj:Set(key, silent, modifiers)
                    if type(modifiers) == "string" then obj.Mods = modifiers end
                    obj.Value = key
                    kl.Text = key and (obj.Mods .. key.Name) or EterniumUI_Locale.None
                    if not silent then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(onChanged, key, obj.Mods)
                        if obj.Flag and EterniumUI_Window.AutoSave then
                            EterniumUI_Window.ConfigData[id] = { type = "keybind", value = key and key.Name or nil, mods = obj.Mods }
                            EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig)
                        end
                    end
                end
                obj._captureEnded = function(input)
                    if not listening or input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode ~= pendingKey then return end
                    local key, mods = pendingKey, pendingMods
                    cancelCapture()
                    obj:Set(key, false, mods)
                end
                EterniumUI._Internal.EterniumUI_RegisterKeybind(function(input, processed)
                    if EterniumUI_LastCaptureInput == input then return end
                    if listening then
                        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
                        if input.KeyCode == Enum.KeyCode.Escape then
                            EterniumUI_LastCaptureInput = input
                            task.defer(function() if EterniumUI_LastCaptureInput == input then EterniumUI_LastCaptureInput = nil end end)
                            cancelCapture()
                        elseif EterniumUI._Internal.EterniumUI_ModifierToken(input.KeyCode) then
                            pendingKey, pendingMods = input.KeyCode, EterniumUI._Internal.EterniumUI_CurrentModifiers(input.KeyCode)
                        elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                            EterniumUI_LastCaptureInput = input
                            task.defer(function() if EterniumUI_LastCaptureInput == input then EterniumUI_LastCaptureInput = nil end end)
                            local mods = EterniumUI._Internal.EterniumUI_CurrentModifiers(input.KeyCode)
                            cancelCapture()
                            obj:Set(input.KeyCode, false, mods)
                        end
                        return
                    end
                    if EterniumUI_CapturingKeybind or processed then return end
                    if obj.Value and input.KeyCode == obj.Value and not UserInputService:GetFocusedTextBox() and EterniumUI._Internal.EterniumUI_CurrentModifiers(input.KeyCode) == obj.Mods then
                        EterniumUI._Internal.EterniumUI_SafeUserCall(onTriggered, obj.Value, obj.Mods)
                    end
                end)
                kl.MouseEnter:Connect(function() if not listening then klst.Color = EterniumUI_Theme.BorderHover end end)
                kl.MouseLeave:Connect(function() if not listening then klst.Color = EterniumUI_Theme.Border end end)
                kl.Activated:Connect(function()
                    if EterniumUI_CapturingKeybind and EterniumUI_CapturingKeybind._cancelCapture then EterniumUI_CapturingKeybind._cancelCapture() end
                    EterniumUI_CapturingKeybind = obj
                    listening = true
                    kl.Text = "..."
                    klst.Color = EterniumUI_Theme.Accent
                end)
                EterniumUI_Window:_RegisterElement(obj)
                obj._row = row
                return obj
            end

            tab.CreateSection = tab.AddSection
            tab.CreateBanner = tab.AddBanner
            tab.CreateDivider = tab.AddDivider
            tab.CreateParagraph = tab.AddParagraph
            tab.CreateLabel = tab.AddLabel
            tab.CreateToggle = tab.AddToggle
            tab.CreateButton = tab.AddButton
            tab.CreateSlider = tab.AddSlider
            tab.CreateRangeSlider = tab.AddRangeSlider
            tab.CreateDropdown = tab.AddDropdown
            tab.CreateInput = tab.AddInput
            tab.CreateTextArea = tab.AddTextArea
            tab.CreateProgressBar = tab.AddProgressBar
            tab.CreateColorPicker = tab.AddColorPicker
            tab.CreateKeybind = tab.AddKeybind

            return tab
        end


        function EterniumUI_Window:SetTransparency(t)
            EterniumUI._Internal.EterniumUI_ApplyTransparency(t)
            if self._transparencySlider then self._transparencySlider:Set(EterniumUI_GlobalTransparency * 100, true) end
        end

        function EterniumUI_Window:SetMinimizeKey(key, modifiers)
            EterniumUI_MinKey = key
            EterniumUI_MinMods = type(modifiers) == "string" and modifiers or ""
            if self._minimizeKeyBind then self._minimizeKeyBind:Set(key, true, EterniumUI_MinMods) end
        end

        function EterniumUI_Window:_BuildConfigData()
            local data = EterniumUI._Internal.EterniumUI_Copy(self.ConfigData or {})
            data._meta = type(data._meta) == "table" and data._meta or {}
            local previousSize = data._meta.windowSize
            local previousSizeVersion = data._meta.windowSizeVersion
            data._meta.windowSize, data._meta.windowSizeVersion = nil, nil
            data._meta.theme = EterniumUI_CurrentThemeName
            data._meta.transparency = EterniumUI_GlobalTransparency
            data._meta.autoSave = self.AutoSave ~= false
            data._meta.minimizeMode = self.MinimizeMode
            data._meta.sidebarCollapsed = true
            data._meta.minimizeKeyFormat = 2
            data._meta.uiScale = self.UIScale
            data._meta.reducedMotion = EterniumUI_ReducedMotion
            data._meta.accent = { math.floor(EterniumUI_Theme.Accent.R * 255 + 0.5), math.floor(EterniumUI_Theme.Accent.G * 255 + 0.5), math.floor(EterniumUI_Theme.Accent.B * 255 + 0.5) }
            data._meta.accentMode = EterniumUI_AccentMode
            data._meta.searchScope = self:GetSearchScope()
            if self._GetWindowPositionSnapshot then
                local positionOk, position = pcall(self._GetWindowPositionSnapshot, self)
                if positionOk and position then
                    data._meta.windowPosition = position
                    data._meta.windowPositionVersion = 1
                end
            end

            local ok, width, height = pcall(function()
                local size = (shrinkPhase and expandedSize) or (self.Frame and self.Frame.Size)
                if not size then return end
                local autoScale = self._layoutAutoScale or 1
                local width, height
                if self.Frame and self.Frame:GetAttribute("EterniumUI_UserResized") then
                    width = tonumber(self.Frame:GetAttribute("EterniumUI_DesiredWidth")) or size.X.Offset
                    height = tonumber(self.Frame:GetAttribute("EterniumUI_DesiredHeight")) or size.Y.Offset
                else
                    local base = EterniumUI._Internal.EterniumUI_BaseLogicalSize(EterniumUI_BaseSize, autoScale)
                    width, height = base.X, base.Y
                end
                return math.floor(width * autoScale + 0.5), math.floor(height * autoScale + 0.5)
            end)
            if ok and width ~= nil and height ~= nil then
                self._lastConfigWindowSize = { width, height }
                self._lastConfigWindowSizeVersion = 2
                self._warnedWindowSize = false
                data._meta.windowSize = { width, height }
                data._meta.windowSizeVersion = 2
            else
                local last = self._lastConfigWindowSize or previousSize
                if type(last) == "table" then
                    data._meta.windowSize = EterniumUI._Internal.EterniumUI_Copy(last)
                    data._meta.windowSizeVersion = self._lastConfigWindowSize and self._lastConfigWindowSizeVersion or previousSizeVersion
                end
                if not ok and not self._warnedWindowSize then
                    self._warnedWindowSize = true

                end
            end
            for _, el in ipairs(self.Elements) do
                if el.Type == "color" then
                    data[el.Id] = { type = "color", value = { math.floor(el.Value.R * 255 + 0.5), math.floor(el.Value.G * 255 + 0.5), math.floor(el.Value.B * 255 + 0.5) } }
                elseif el.Type == "keybind" then
                    data[el.Id] = { type = "keybind", value = el.Value and el.Value.Name or nil, mods = el.Mods }
                elseif el.Type == "multi" then
                    data[el.Id] = { type = "multi", value = EterniumUI._Internal.EterniumUI_Copy(el.Value) }
                elseif el.Type == "range" then
                    data[el.Id] = { type = "range", value = { el.MinValue, el.MaxValue } }
                else
                    data[el.Id] = { type = el.Type, value = el.Value }
                end
            end
            return data
        end

        function EterniumUI_Window:_FlushPendingColorUpdates(sharedCounts)

            local counts = self._colorFlushCounts
            if not counts then
                counts = sharedCounts or {}
                self._colorFlushCounts, self._colorFlushDepth = counts, 0
            end
            local flushed = 0
            self._colorFlushDepth = self._colorFlushDepth + 1
            while not EterniumUI_Destroyed do
                local selected, flush
                for obj, callback in pairs(self._pendingColorUpdates) do
                    if (counts[obj] or 0) < 32 then selected, flush = obj, callback; break end
                end
                if not selected then break end
                counts[selected] = (counts[selected] or 0) + 1
                flushed = flushed + 1
                EterniumUI._Internal.EterniumUI_SafeCall(flush, true)
            end
            if flushed > 0 and next(self._pendingColorUpdates) and not EterniumUI_Destroyed then

                for obj in pairs(self._pendingColorUpdates) do
                    if obj.Flag and self.AutoSave then self:_ScheduleSave(self.CurrentConfig); break end
                end
            end
            self._colorFlushDepth = self._colorFlushDepth - 1
            if self._colorFlushDepth == 0 then
                self._colorFlushCounts, self._colorFlushDepth = nil, nil
            end
            return flushed
        end

        function EterniumUI_Window:_CancelPendingSave(name)
            local pending = self._pendingSaves[name]
            if pending and pending.timer then pcall(task.cancel, pending.timer) end
            self._pendingSaves[name] = nil
        end

        function EterniumUI_Window:_ScheduleSave(configName)
            if self._applying or EterniumUI_Destroyed then return false end
            configName = configName or self.CurrentConfig
            if not EterniumUI._Internal.EterniumUI_ValidConfigName(configName) then return false, "Invalid config name" end

            local built, data = pcall(self._BuildConfigData, self)
            if not built then

                return false, tostring(data)
            end
            local pending = { data = data }
            local scheduled, timer = pcall(task.delay, 0.35, function()
                if EterniumUI_Destroyed or self._pendingSaves[configName] ~= pending then return end
                local ok, err = EterniumUI._Internal.EterniumUI_SaveConfig(EterniumUI_ConfigId, configName, pending.data)
                pending.timer = nil
                if ok and self._pendingSaves[configName] == pending then
                    self._pendingSaves[configName] = nil
                elseif not ok then

                end
            end)
            if not scheduled then

                return false, tostring(timer)
            end
            pending.timer = timer
            self:_CancelPendingSave(configName)
            self._pendingSaves[configName] = pending
            return true
        end

        function EterniumUI_Window:_RefreshPendingCurrentSnapshot()
            if self._applying or EterniumUI_Destroyed then return true end
            local configName = self.CurrentConfig
            local pending = self._pendingSaves[configName]
            if not pending then return true end
            local ok, data = pcall(self._BuildConfigData, self)
            if not ok then return false, tostring(data) end
            if self._pendingSaves[configName] == pending then pending.data = data end
            return true
        end

        function EterniumUI_Window:_FlushSaveSnapshots()
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            local names = {}
            for name in pairs(self._pendingSaves) do table.insert(names, name) end
            for _, name in ipairs(names) do
                local pending = self._pendingSaves[name]
                if pending then
                    local ok, err = EterniumUI._Internal.EterniumUI_SaveConfig(EterniumUI_ConfigId, name, pending.data)
                    if not ok then return false, err end
                    if self._pendingSaves[name] == pending then self:_CancelPendingSave(name) end
                end
            end
            return true
        end

        function EterniumUI_Window:FlushSaves()
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            self:_FlushPendingColorUpdates()
            local refreshed, refreshErr = self:_RefreshPendingCurrentSnapshot()
            if not refreshed then return false, refreshErr end
            return self:_FlushSaveSnapshots()
        end

        function EterniumUI_Window:SaveConfig(configName)
            if self._applying or EterniumUI_Destroyed then return false, "Window is applying a config or destroyed" end
            configName = configName or self.CurrentConfig
            if not EterniumUI._Internal.EterniumUI_ValidConfigName(configName) then return false, "Invalid config name" end
            self:_FlushPendingColorUpdates()
            if self._applying or EterniumUI_Destroyed then return false, "Window is applying a config or destroyed" end
            local built, data = pcall(self._BuildConfigData, self)
            if not built then return false, tostring(data) end
            local previousPending = self._pendingSaves[configName]
            local ok, err = EterniumUI._Internal.EterniumUI_SaveConfig(EterniumUI_ConfigId, configName, data)
            if not ok then return false, err end
            if self._pendingSaves[configName] == previousPending then self:_CancelPendingSave(configName) end
            self._configRevision = self._configRevision + 1
            self.ConfigData = data
            self.CurrentConfig = configName
            if self._configDropdown then self._configDropdown:SetValues(EterniumUI._Internal.EterniumUI_ListConfigs(EterniumUI_ConfigId)) end
            EterniumUI_SyncConfigDropdown(configName)
            return true
        end

        function EterniumUI_Window:LoadConfig(configName)
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            configName = configName or self.CurrentConfig
            local flushed, flushErr = self:FlushSaves()
            if not flushed then return false, flushErr end
            local data, err = EterniumUI._Internal.EterniumUI_LoadConfig(EterniumUI_ConfigId, configName)
            if not data then return false, err end
            self._configRevision = self._configRevision + 1
            self.CurrentConfig = configName
            self.ConfigData = EterniumUI._Internal.EterniumUI_Copy(data)
            self._lastConfigWindowSize = nil
            self._hasLoadedConfig = true
            self._applying = true
            local ok, result = pcall(EterniumUI_ApplyConfigData, self.ConfigData, false)
            self._applying = false
            if not ok then return false, tostring(result) end
            EterniumUI_SyncConfigDropdown(configName)
            return result
        end

        function EterniumUI_Window:ResetConfig(configName)
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            configName = configName or self.CurrentConfig
            if not EterniumUI._Internal.EterniumUI_ValidConfigName(configName) then return false, "Invalid config name" end
            self._configRevision = self._configRevision + 1
            self:_CancelPendingSave(configName)
            self.ConfigData = {}
            self.CurrentConfig = configName
            self._applying = true
            for _, el in ipairs(self.Elements) do
                if el.Default ~= nil or el.Type == "dropdown" then
                    if el.Type == "keybind" then el.Mods = el.DefaultMods or "" end
                    local default = (el.Type == "multi" or el.Type == "range") and EterniumUI._Internal.EterniumUI_Copy(el.Default) or el.Default
                    local ok, err = pcall(el.Set, el, default, false, el.Type == "slider" and true or nil)

                end
            end
            self._applying = false
            return self:SaveConfig(configName)
        end

        function EterniumUI_Window:DeleteConfig(configName)
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            configName = configName or self.CurrentConfig
            if not EterniumUI._Internal.EterniumUI_ValidConfigName(configName) then return false, "Invalid config name" end
            self:_FlushPendingColorUpdates()
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            local ok, err = EterniumUI._Internal.EterniumUI_DeleteConfig(EterniumUI_ConfigId, configName)
            if not ok then return false, err end
            self._configRevision = self._configRevision + 1
            self:_CancelPendingSave(configName)
            if self.CurrentConfig == configName then self.CurrentConfig = "default"; self.ConfigData = {} end
            if self._selectedConfig == configName then self._selectedConfig = nil end
            if self._configDropdown then self._configDropdown:SetValues(EterniumUI._Internal.EterniumUI_ListConfigs(EterniumUI_ConfigId)); self._configDropdown:Set(nil, true) end
            if EterniumUI._Internal.EterniumUI_GetAutoloadName(EterniumUI_ConfigId) == configName then
                local cleared, clearErr = EterniumUI._Internal.EterniumUI_SetAutoloadName(EterniumUI_ConfigId, "default")
                if not cleared then return true, "Config deleted, but autoload could not be reset: " .. tostring(clearErr) end
            end
            return true
        end

        function EterniumUI_Window:ListConfigs()
            if EterniumUI_Destroyed then return {} end
            return EterniumUI._Internal.EterniumUI_ListConfigs(EterniumUI_ConfigId)
        end

        function EterniumUI_Window:BuildAppearanceSection(tab)
            if not tab or tab._eterniumAppearanceBuilt then return end
            tab._eterniumAppearanceBuilt = true
            local themeDropdown
            local function persistAppearance(force)
                if force or EterniumUI_Window.AutoSave then EterniumUI_Window:_ScheduleSave(EterniumUI_Window.CurrentConfig) end
            end
            local function localized(control, titleKey, descriptionKey, buttonKey)
                local function update()
                    if not control or not control._row or not control._row.Parent then return end
                    if control._isSection then
                        control:Set(EterniumUI_Locale[titleKey])
                        EterniumUI._Internal.EterniumUI_SetSearchText(control._row, control._titleLabel.Text, "", EterniumUI_DefaultLocale[titleKey], "")
                    else
                        if control._titleLabel then control._titleLabel.Text = EterniumUI_Locale[titleKey] end
                        if control._descriptionLabel and descriptionKey then control._descriptionLabel.Text = EterniumUI_Locale[descriptionKey] end
                        if control._buttonLabel and buttonKey then control._buttonLabel.Text = EterniumUI_Locale[buttonKey] end
                        EterniumUI._Internal.EterniumUI_SetSearchText(control._row, EterniumUI_Locale[titleKey], descriptionKey and EterniumUI_Locale[descriptionKey] or "", EterniumUI_DefaultLocale[titleKey], descriptionKey and EterniumUI_DefaultLocale[descriptionKey] or "")
                    end
                end
                EterniumUI._Internal.EterniumUI_OnLocaleChange(update)
                update()
                return control
            end
            tab:AddSection({ Title = "Interface" })
            EterniumUI_Window._minimizeKeyBind = localized(tab:AddKeybind({
                Title = EterniumUI_Locale.MinimizeKey, Description = EterniumUI_Locale.MinimizeKeyDesc,
                Flag = "_minimize_key", Default = EterniumUI_MinKey, DefaultMods = EterniumUI_MinMods,
                OnChanged = function(key, modifiers)
                    if key then
                        EterniumUI_MinKey = key
                        EterniumUI_MinMods = modifiers or ""
                        persistAppearance()
                        if not EterniumUI_Window._applying then EterniumUI:Notify({ _TitleKey = "MinimizeKey", _ContentKey = "KeyChanged", _ContentArgs = { key.Name }, Style = "Success", Duration = 2 }) end
                    end
                end,
            }), "MinimizeKey", "MinimizeKeyDesc")
            EterniumUI_Window._minimizeModeDropdown = localized(tab:AddDropdown({
                Title = EterniumUI_Locale.MinimizeMode, Description = EterniumUI_Locale.MinimizeModeDesc,
                Values = { "Fade", "Shrink" }, Default = EterniumUI_Window.MinimizeMode == "shrink" and "Shrink" or "Fade",
                Callback = function(mode) EterniumUI_Window:SetMinimizeMode(mode:lower()); persistAppearance() end,
            }), "MinimizeMode", "MinimizeModeDesc")
            EterniumUI_Window._transparencySlider = localized(tab:AddSlider({
                Title = EterniumUI_Locale.Transparency, Description = EterniumUI_Locale.TransparencyDesc,
                Min = 0, Max = 90, Default = math.floor(EterniumUI_GlobalTransparency * 100), Step = 5,
                Callback = function(v) EterniumUI_Window:SetTransparency(v / 100); persistAppearance() end,
            }), "Transparency", "TransparencyDesc")
            EterniumUI_Window._scaleSlider = localized(tab:AddSlider({
                Title = EterniumUI_Locale.Scale, Description = EterniumUI_Locale.ScaleDesc,
                Min = 80, Max = 120, Default = EterniumUI_Window.UIScale * 100, Step = 5,
                Callback = function(v) EterniumUI_Window:SetScale(v / 100); persistAppearance() end,
            }), "Scale", "ScaleDesc")
            EterniumUI_Window._motionToggle = localized(tab:AddToggle({
                Title = EterniumUI_Locale.ReducedMotion, Description = EterniumUI_Locale.ReducedMotionDesc, Default = EterniumUI_ReducedMotion,
                Callback = function(enabled) EterniumUI_Window:SetReducedMotion(enabled); persistAppearance() end,
            }), "ReducedMotion", "ReducedMotionDesc")
            themeDropdown = localized(tab:AddDropdown({
                Title = EterniumUI_Locale.Theme, Description = EterniumUI_Locale.ThemeDesc,
                Values = EterniumUI:ListThemes(), Default = EterniumUI_CurrentThemeName,
                Callback = function(theme)
                    EterniumUI:SetTheme(theme)
                    persistAppearance()
                    EterniumUI:Notify({ _TitleKey = "Theme", _ContentKey = "ThemeChanged", _ContentArgs = { theme }, Style = "Success", Duration = 2 })
                end,
            }), "Theme", "ThemeDesc")
            EterniumUI._Internal.EterniumUI_OnThemeChange(function(name)
                if themeDropdown and themeDropdown.Value ~= name then themeDropdown:Set(name, true) end
            end)
            table.insert(EterniumUI_ThemeListListeners, function(names)
                if themeDropdown and themeDropdown._row and themeDropdown._row.Parent then themeDropdown:SetValues(names) end
            end)
            EterniumUI_Window._themeDropdown = themeDropdown
            EterniumUI_Window._accentPicker = localized(tab:AddColorPicker({
                Title = EterniumUI_Locale.AccentColor, Description = EterniumUI_Locale.AccentColorDesc, Default = EterniumUI_Theme.Accent,
                Callback = function(color) EterniumUI_Window:SetAccent(color); persistAppearance() end,
            }), "AccentColor", "AccentColorDesc")
            localized(tab:AddButton({
                Title = EterniumUI_Locale.ResetAccent, Description = EterniumUI_Locale.ResetAccentDesc, ButtonText = EterniumUI_Locale.Reset,
                Callback = function()
                    local theme = EterniumUI_Themes[EterniumUI_CurrentThemeName] or EterniumUI_Themes.Default
                    if not EterniumUI_Destroyed then EterniumUI._Internal.EterniumUI_SetAccentColor(theme.Accent, true) end
                    persistAppearance()
                end,
            }), "ResetAccent", "ResetAccentDesc", "Reset")
            localized(tab:AddSection({ Title = EterniumUI_Locale.Configuration }), "Configuration")
            EterniumUI_Window._autoSaveToggle = localized(tab:AddToggle({
                Title = EterniumUI_Locale.AutoSave, Description = EterniumUI_Locale.AutoSaveDesc,
                Default = EterniumUI_Window.AutoSave ~= false,
                Disabled = not EterniumUI.Compat.configSave,
                DisabledTooltip = "Saving configs requires writefile, isfolder, and makefolder",
                Callback = function(enabled)
                    EterniumUI_Window.AutoSave = enabled == true
                    persistAppearance(true)
                end,
            }), "AutoSave", "AutoSaveDesc")

            local currentConfigName = EterniumUI_Window.CurrentConfig or "default"
            EterniumUI_Window._configNameInput = localized(tab:AddInput({
                Title = EterniumUI_Locale.ConfigName, Description = EterniumUI_Locale.ConfigNameDesc,
                Default = currentConfigName, Placeholder = "my-config",
                Callback = function(value) EterniumUI_Window._pendingConfigName = value end,
            }), "ConfigName", "ConfigNameDesc")

            local function getConfigNames()
                local names = EterniumUI_Window:ListConfigs()
                local found = false
                for _, name in ipairs(names) do if name == currentConfigName then found = true break end end
                if not found then table.insert(names, currentConfigName) end
                if #names == 0 then names = { "default" } end
                table.sort(names, function(a, b) return a:lower() < b:lower() end)
                return names
            end
            local initialConfigs = getConfigNames()
            local selectedConfig = currentConfigName
            for _, name in ipairs(initialConfigs) do if name == currentConfigName then selectedConfig = name break end end
            EterniumUI_Window._configDropdown = localized(tab:AddDropdown({
                Title = EterniumUI_Locale.SavedConfigs, Description = EterniumUI_Locale.SavedConfigsDesc,
                Values = initialConfigs, Default = selectedConfig, Searchable = true,
                Disabled = not EterniumUI.Compat.configList,
                DisabledTooltip = "Listing configs requires listfiles and isfolder",
                Callback = function(name)
                    if type(name) == "string" and name ~= "" then
                        selectedConfig = name
                        EterniumUI_Window._selectedConfig = name
                        if EterniumUI_Window._configNameInput then EterniumUI_Window._configNameInput:Set(name, true) end
                    end
                end,
            }), "SavedConfigs", "SavedConfigsDesc")

            local function refreshConfigList(preferred)
                local names = getConfigNames()
                EterniumUI_Window._configDropdown:SetValues(names)
                local target = preferred or EterniumUI_Window.CurrentConfig or names[1]
                local found = false
                for _, name in ipairs(names) do if name == target then found = true break end end
                if not found then target = names[1] end
                selectedConfig = target
                EterniumUI_Window._configDropdown:Set(target, true)
                if EterniumUI_Window._configNameInput then EterniumUI_Window._configNameInput:Set(target, true) end
            end
            local function configNameFromInput()
                local value = EterniumUI_Window._configNameInput and EterniumUI_Window._configNameInput.Value or EterniumUI_Window.CurrentConfig or "default"
                value = tostring(value):gsub("^%s+", ""):gsub("%s+$", "")
                return value
            end
            local function configResult(ok, err, successKey, name)
                local message
                if ok then
                    message = successKey and string.format(EterniumUI_Locale[successKey], name or "") or tostring(err or "Done")
                else
                    message = string.format(EterniumUI_Locale.ConfigFailed, EterniumUI._Internal.EterniumUI_FormatError(err))
                end
                EterniumUI:Notify({ Title = EterniumUI_Locale.Configuration, Content = message, Style = ok and "Success" or "Error", Duration = 3 })
            end

            localized(tab:AddButton({
                Title = EterniumUI_Locale.SaveConfig, Description = EterniumUI_Locale.SaveConfigDesc, ButtonText = EterniumUI_Locale.Save,
                Disabled = not EterniumUI.Compat.configSave,
                DisabledTooltip = "Saving configs requires writefile, isfolder, and makefolder",
                Callback = function()
                    local name = configNameFromInput()
                    local ok, err = EterniumUI_Window:SaveConfig(name)
                    if ok then currentConfigName = name; refreshConfigList(name) end
                    configResult(ok, err, "ConfigSaved", name)
                end,
            }), "SaveConfig", "SaveConfigDesc", "Save")
            localized(tab:AddButton({
                Title = EterniumUI_Locale.LoadConfig, Description = EterniumUI_Locale.LoadConfigDesc, ButtonText = EterniumUI_Locale.Load,
                Disabled = not EterniumUI.Compat.configLoad,
                DisabledTooltip = "Loading configs requires readfile and isfile",
                Callback = function()
                    local name = selectedConfig or EterniumUI_Window._selectedConfig or EterniumUI_Window.CurrentConfig
                    local ok, err = EterniumUI_Window:LoadConfig(name)
                    if ok then currentConfigName = name; refreshConfigList(name) end
                    configResult(ok, err, "ConfigLoaded", name)
                end,
            }), "LoadConfig", "LoadConfigDesc", "Load")
            localized(tab:AddButton({
                Title = EterniumUI_Locale.SetAutoload, Description = EterniumUI_Locale.SetAutoloadDesc, ButtonText = EterniumUI_Locale.Set,
                Disabled = not EterniumUI.Compat.configSave,
                DisabledTooltip = "Autoload settings require writefile, isfolder, and makefolder",
                Callback = function()
                    local name = selectedConfig or EterniumUI_Window.CurrentConfig or "default"
                    local ok, err = EterniumUI._Internal.EterniumUI_SetAutoloadName(EterniumUI_ConfigId, name)
                    if ok then EterniumUI:Notify({ Title = EterniumUI_Locale.Configuration, Content = string.format(EterniumUI_Locale.AutoloadSet, name), Style = "Success", Duration = 3 })
                    else configResult(false, err) end
                end,
            }), "SetAutoload", "SetAutoloadDesc", "Set")
            localized(tab:AddButton({
                Title = EterniumUI_Locale.ClearAutoload, Description = EterniumUI_Locale.ClearAutoloadDesc, ButtonText = EterniumUI_Locale.Clear,
                Disabled = not EterniumUI.Compat.configSave,
                DisabledTooltip = "Autoload settings require writefile, isfolder, and makefolder",
                Callback = function()
                    local ok, err = EterniumUI._Internal.EterniumUI_SetAutoloadName(EterniumUI_ConfigId, "default")
                    if ok then EterniumUI:Notify({ Title = EterniumUI_Locale.Configuration, Content = EterniumUI_Locale.ClearAutoloadDesc, Style = "Success", Duration = 3 })
                    else configResult(false, err) end
                end,
            }), "ClearAutoload", "ClearAutoloadDesc", "Clear")
            localized(tab:AddButton({
                Title = EterniumUI_Locale.DeleteConfig, Description = EterniumUI_Locale.DeleteConfigDesc, ButtonText = EterniumUI_Locale.Delete,
                Disabled = not EterniumUI.Compat.configDelete,
                DisabledTooltip = "Deleting configs requires delfile and isfile",
                Callback = function()
                    local name = selectedConfig or EterniumUI_Window.CurrentConfig
                    local ok, err = EterniumUI_Window:DeleteConfig(name)
                    if ok then currentConfigName = EterniumUI_Window.CurrentConfig or "default"; refreshConfigList(currentConfigName) end
                    configResult(ok, err, "ConfigDeleted", name)
                end,
            }), "DeleteConfig", "DeleteConfigDesc", "Delete")
            localized(tab:AddButton({
                Title = EterniumUI_Locale.ResetDefaults, Description = EterniumUI_Locale.ResetDefaultsDesc, ButtonText = EterniumUI_Locale.Reset,
                Disabled = not EterniumUI.Compat.configSave,
                DisabledTooltip = "Resetting saved configs requires writefile, isfolder, and makefolder",
                Callback = function()
                    local name = selectedConfig or EterniumUI_Window.CurrentConfig or "default"
                    local ok, err = EterniumUI_Window:ResetConfig(name)
                    if ok then currentConfigName = name; refreshConfigList(name) end
                    if ok then EterniumUI:Notify({ Title = EterniumUI_Locale.Configuration, Content = EterniumUI_Locale.ConfigReset, Style = "Success", Duration = 3 })
                    else configResult(false, err) end
                end,
            }), "ResetDefaults", "ResetDefaultsDesc", "Reset")
        end

        EterniumUI_Window.Frame = frame
        EterniumUI_Window.Titlebar = titlebar
        EterniumUI_Window.Sidebar = sidebar

        function EterniumUI_Window:_GetWindowPositionSnapshot()
            local currentFrame = self.Frame
            local gui = EterniumUI_Gui
            if not currentFrame or not currentFrame.Parent or not gui or self.Minimized then return nil end
            if currentFrame:GetAttribute("EterniumUI_ShrinkBusy") then return nil end
            local guiSize = gui.AbsoluteSize
            if guiSize.X <= 1 or guiSize.Y <= 1 then return nil end
            local guiOrigin = gui.AbsolutePosition
            local absolute = currentFrame.AbsolutePosition
            local size = currentFrame.AbsoluteSize
            local anchor = currentFrame.AnchorPoint
            local anchorX = absolute.X + size.X * anchor.X
            local anchorY = absolute.Y + size.Y * anchor.Y
            return {
                x = math.clamp((anchorX - guiOrigin.X) / guiSize.X, 0, 1),
                y = math.clamp((anchorY - guiOrigin.Y) / guiSize.Y, 0, 1),
            }
        end

        function EterniumUI_Window:_SaveWindowPosition()
            if EterniumUI_Destroyed or self._applying or self._restoringWindowPosition then return false end
            local position = self:_GetWindowPositionSnapshot()
            if not position then return false end
            local configName = EterniumUI._Internal.EterniumUI_GetAutoloadName(EterniumUI_ConfigId) or self.CurrentConfig or "default"
            if not EterniumUI._Internal.EterniumUI_ValidConfigName(configName) then configName = "default" end

            local data = EterniumUI._Internal.EterniumUI_LoadConfig(EterniumUI_ConfigId, configName)
            if type(data) ~= "table" then
                local built, result = pcall(self._BuildConfigData, self)
                if not built then return false, tostring(result) end
                data = result
            end

            data._meta = type(data._meta) == "table" and data._meta or {}
            data._meta.windowPosition = position
            data._meta.windowPositionVersion = 1
            local saved, err = EterniumUI._Internal.EterniumUI_SaveConfig(EterniumUI_ConfigId, configName, data)
            if not saved then return false, err end

            if self.CurrentConfig == configName then
                self.ConfigData = type(self.ConfigData) == "table" and self.ConfigData or {}
                self.ConfigData._meta = type(self.ConfigData._meta) == "table" and self.ConfigData._meta or {}
                self.ConfigData._meta.windowPosition = position
                self.ConfigData._meta.windowPositionVersion = 1
            end

            local pending = self._pendingSaves and self._pendingSaves[configName]
            if pending and type(pending.data) == "table" then
                pending.data._meta = type(pending.data._meta) == "table" and pending.data._meta or {}
                pending.data._meta.windowPosition = position
                pending.data._meta.windowPositionVersion = 1
            end
            return true
        end

        local positionSaveGeneration = 0
        EterniumUI._Internal.EterniumUI_ConnectGlobal(frame:GetPropertyChangedSignal("Position"), function()
            if EterniumUI_Destroyed or EterniumUI_Window._applying
                or EterniumUI_Window._restoringWindowPosition or EterniumUI_Window.Minimized
                or frame:GetAttribute("EterniumUI_ShrinkBusy") then
                return
            end
            positionSaveGeneration = positionSaveGeneration + 1
            local generation = positionSaveGeneration
            task.delay(0.85, function()
                if generation ~= positionSaveGeneration or EterniumUI_Destroyed
                    or not frame.Parent or EterniumUI_Window.Minimized
                    or EterniumUI_Window._restoringWindowPosition then
                    return
                end
                EterniumUI_Window:_SaveWindowPosition()
            end)
        end)
        EterniumUI_Window.Dock = sidebar
        EterniumUI_Window.TabBar = tabsContainer
        EterniumUI_Window.TabList = dockList
        EterniumUI_Window.Content = content
        function EterniumUI_Window:SetMinimized(state) setMinimized(state == true) end

        function EterniumUI_Window:LoadAutoConfig()
            if EterniumUI_Destroyed then return false, "Window was destroyed" end
            if not EterniumUI_AutoLoad then return false, "AutoLoad is disabled" end
            if self._autoLoaded then return false, "AutoLoad already attempted" end
            self._autoLoaded = true
            local name = EterniumUI._Internal.EterniumUI_GetAutoloadName(EterniumUI_ConfigId) or "default"
            local saved, err = EterniumUI._Internal.EterniumUI_LoadConfig(EterniumUI_ConfigId, name)
            if not saved then return false, err end
            self._configRevision = self._configRevision + 1
            self.ConfigData = EterniumUI._Internal.EterniumUI_Copy(saved)
            self.CurrentConfig = name
            self._lastConfigWindowSize = nil
            self._hasLoadedConfig = true
            self._applying = true
            local ok, result = pcall(EterniumUI_ApplyConfigData, self.ConfigData, true)
            self._applying = false
            if not ok then return false, tostring(result) end
            EterniumUI_SyncConfigDropdown(name)
            EterniumUI._Internal.EterniumUI_Repaint()
            EterniumUI._Internal.EterniumUI_ApplyTransparency(EterniumUI_GlobalTransparency)
            return result
        end

        if EterniumUI_AutoLoad then EterniumUI_Window:LoadAutoConfig() end

        return EterniumUI_Window
    end

    return EterniumUI_BuildWindow()
end

function EterniumUI:Destroy()
    if EterniumUI_DestroyState.complete then return true end
    if EterniumUI_Destroying then return false, "Destruction is already in progress" end
    for _, window in ipairs(EterniumUI_Windows) do
        if type(window.FlushSaves) == "function" then pcall(window.FlushSaves, window) end
        if type(window._SaveWindowPosition) == "function" then pcall(window._SaveWindowPosition, window) end
    end
    EterniumUI_Destroying = true
    local ok, err = pcall(function()
        if not EterniumUI_Destroyed then
            local focused = UserInputService:GetFocusedTextBox()
            if focused then
                for _, window in ipairs(EterniumUI_Windows) do
                    for _, element in ipairs(window.Elements) do
                        if element._box == focused then
                            local text = focused.Text
                            if EterniumUI_DestroyState.focused[element] ~= text then
                                local ok, err = pcall(element.Set, element, text, false)
                                if ok then
                                    EterniumUI_DestroyState.focused[element] = text
                                else
                                    error("[Eternium UI] Could not commit focused text: " .. tostring(err), 0)
                                end
                            end
                        end
                    end
                end
            end

            local shutdownColorCounts = {}
            for _ = 1, 32 do
                local madeProgress = false
                for _, window in ipairs(EterniumUI_Windows) do
                    if window._FlushPendingColorUpdates and next(window._pendingColorUpdates or {}) then
                        if window:_FlushPendingColorUpdates(shutdownColorCounts) > 0 then madeProgress = true end
                    end
                end
                if not madeProgress then break end
            end

            local failedWindows = {}
            for _ = 1, 32 do
                local madeProgress = false
                for _, window in ipairs(EterniumUI_Windows) do
                    if window._FlushPendingColorUpdates and next(window._pendingColorUpdates or {}) then
                        if window:_FlushPendingColorUpdates(shutdownColorCounts) > 0 then madeProgress = true end
                    end
                end
                for _, window in ipairs(EterniumUI_Windows) do
                    if window._FlushSaveSnapshots and not failedWindows[window] and next(window._pendingSaves or {}) then
                        madeProgress = true
                        if window._RefreshPendingCurrentSnapshot then
                            local refreshed, refreshErr = window:_RefreshPendingCurrentSnapshot()

                        end
                        local ok, err = window:_FlushSaveSnapshots()
                        if not ok then
                            failedWindows[window] = true

                        end
                    end
                end
                if not madeProgress then break end
            end
            for _, window in ipairs(EterniumUI_Windows) do
                if next(window._pendingColorUpdates or {}) then

                    for obj in pairs(window._pendingColorUpdates) do
                        if obj.Flag and window.AutoSave then window:_ScheduleSave(window.CurrentConfig); break end
                    end
                end
                if window._FlushSaveSnapshots and not failedWindows[window] and next(window._pendingSaves or {}) then
                    if window._RefreshPendingCurrentSnapshot then
                        local refreshed, refreshErr = window:_RefreshPendingCurrentSnapshot()

                    end
                    local ok, err = window:_FlushSaveSnapshots()

                end

                for name in pairs(window._pendingSaves or {}) do window:_CancelPendingSave(name) end
            end
            EterniumUI._Internal.EterniumUI_CloseDropdown()
            EterniumUI_Destroyed = true
        end
        EterniumUI_CapturingKeybind = nil
        EterniumUI_HoveredSlider = nil
        EterniumUI_LastCaptureInput = nil
        EterniumUI_Pointer.input, EterniumUI_Pointer.move, EterniumUI_Pointer.finish = nil, nil, nil
        table.clear(EterniumUI_KeybindHandlers)
        EterniumUI_LogoRequest = EterniumUI_LogoRequest + 1
        EterniumUI_LogoLoading = false
        EterniumUI._Internal.EterniumUI_CancelLogoTask()
        table.clear(EterniumUI_LogoWatchers)
        if EterniumUI_IconTask then pcall(function() task.cancel(EterniumUI_IconTask) end); EterniumUI_IconTask = nil end
        table.clear(EterniumUI_IconWatchers)
        for connection in pairs(EterniumUI_ServiceConnections) do
            if connection.Connected then connection:Disconnect() end
        end
        table.clear(EterniumUI_ServiceConnections)
        table.clear(EterniumUI_Notify.Queue)
        if not EterniumUI_DestroyState.notifications then EterniumUI_DestroyState.notifications = table.clone(EterniumUI_Notify.Visible) end
        while #EterniumUI_DestroyState.notifications > 0 do
            local entry = EterniumUI_DestroyState.notifications[1]
            if entry.destroy then entry.destroy("Destroy") end
            table.remove(EterniumUI_DestroyState.notifications, 1)
        end
        table.clear(EterniumUI_Notify.Visible)
        table.clear(EterniumUI_Windows)
        if not EterniumUI_DestroyState.transient then
            EterniumUI_DestroyState.transient = {}
            for gui in pairs(EterniumUI_TransientGuis) do EterniumUI_DestroyState.transient[gui] = true end
        end
        for gui in pairs(EterniumUI_DestroyState.transient) do
            EterniumUI._Internal.EterniumUI_CloseTransientGui(gui)
            EterniumUI_DestroyState.transient[gui] = nil
        end
        table.clear(EterniumUI_TransientGuis)
        if not EterniumUI_DestroyState.gui then
            EterniumUI_Gui:Destroy()
            EterniumUI_DestroyState.gui = true
        end
        if not EterniumUI_DestroyState.notifyGui then
            EterniumUI_Notify.Gui:Destroy()
            EterniumUI_DestroyState.notifyGui = true
        end
        table.clear(EterniumUI_Painters)
        table.clear(EterniumUI_PaintersByElement)
        table.clear(EterniumUI_TransSurf)
        table.clear(EterniumUI_TransFactors)
        table.clear(EterniumUI_StrokeSurf)
        for _, list in pairs(EterniumUI_Connections) do
            for _, conn in ipairs(list) do
                if conn.Connected then conn:Disconnect() end
            end
        end
        table.clear(EterniumUI_Connections)
        for conn in pairs(EterniumUI_ScaleConns) do
            if conn.Connected then conn:Disconnect() end
        end
        table.clear(EterniumUI_ScaleConns)
        table.clear(EterniumUI_ThemeListeners)
        table.clear(EterniumUI_ThemeListListeners)
        table.clear(EterniumUI_LocaleListeners)
        for owner in pairs(EterniumUI_TextBindingsByOwner) do EterniumUI_ClearTextBindings(owner) end
        for owner in pairs(EterniumUI_TextOwnerConnections) do EterniumUI_ClearTextBindings(owner) end
        table.clear(EterniumUI_TextBindings)
        table.clear(EterniumUI_TextBindingsByOwner)
        table.clear(EterniumUI_TextOwnerConnections)
        table.clear(EterniumUI_SearchParents)
        table.clear(EterniumUI_SearchRefresh)
        EterniumUI_PreviousInstance = nil
        EterniumUI_CurrentWindow = nil
        table.clear(EterniumUI_DestroyState.focused)
        if EterniumUI_Environment and EterniumUI_Environment.EazyUI == EterniumUI then
            local previous
            if EterniumUI_InstanceRegistry then
                for i = #EterniumUI_InstanceRegistry, 1, -1 do
                    if EterniumUI_InstanceRegistry[i] ~= EterniumUI then previous = EterniumUI_InstanceRegistry[i]; break end
                end
            end
            EterniumUI_Environment.EazyUI = previous
        end
        if EterniumUI_InstanceRegistry then
            for i = #EterniumUI_InstanceRegistry, 1, -1 do if EterniumUI_InstanceRegistry[i] == EterniumUI then table.remove(EterniumUI_InstanceRegistry, i) end end
        end
        EterniumUI_DestroyState.complete = true
    end)
    EterniumUI_Destroying = false
    if not ok then error(err, 0) end
    return true
end

function EterniumUI:Logout()
    if EterniumUI_CurrentWindow then
        local configId = EterniumUI_CurrentWindow.ConfigId or tostring(game.PlaceId)
        EterniumUI._Internal.EterniumUI_ClearKey(EterniumUI._Internal.EterniumUI_KeyFilePath(configId))
    end
    EterniumUI:Notify({ Title = "Eternium UI", _ContentKey = "LogoutMessage", Style = "Info", Duration = 3 })
end

if EterniumUI_Environment then
    table.insert(EterniumUI_InstanceRegistry, EterniumUI)
    EterniumUI_Environment.EazyUI = EterniumUI
end

return EterniumUI
end)()

return EterniumUI
