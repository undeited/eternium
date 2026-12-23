local requireModule = ...
local EterniumUI = requireModule("EterniumUI")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")
local Library = {
    Options = {},
    Toggles = {},
    Buttons = {},
    Labels = {},
    Tabs = {},
    Signals = {},
    UnloadSignals = {},
    IsMobile = UserInputService.TouchEnabled,
    CornerRadius = 8,
    ShowCustomCursor = true,
    Unloaded = false,
}
local NativeWindow
local OverlayGui
local ActiveDraggables = {}
local PlayerDropdowns = {}
local CursorLayer
local CursorImage
local CursorConnection
local OriginalMouseIconEnabled
local DefaultCursorImage = "rbxasset://textures/ArrowCursor.png"
table.insert(Library.Signals, Players.PlayerAdded:Connect(function(player)
    task.defer(function()
        for index = #PlayerDropdowns, 1, -1 do
            local dropdown = PlayerDropdowns[index]
            if not dropdown._row or not dropdown._row.Parent then
                table.remove(PlayerDropdowns, index)
            elseif not (dropdown._options.ExcludeLocalPlayer and player == LocalPlayer) then
                dropdown:AddValues({ player })
            end
        end
    end)
end))
table.insert(Library.Signals, Players.PlayerRemoving:Connect(function(player)
    task.defer(function()
        for index = #PlayerDropdowns, 1, -1 do
            local dropdown = PlayerDropdowns[index]
            if not dropdown._row or not dropdown._row.Parent then
                table.remove(PlayerDropdowns, index)
            else
                local filtered = {}
                for _, value in ipairs(dropdown.Values or {}) do
                    if value ~= player then filtered[#filtered + 1] = value end
                end
                dropdown:SetValues(filtered)
                local selected = dropdown:GetValue()
                if dropdown._multi and type(selected) == "table" and selected[player] then
                    selected[player] = nil
                    dropdown:SetValue(selected, false)
                elseif not dropdown._multi and selected == player then
                    dropdown:SetValue(nil, false)
                end
            end
        end
    end)
end))
table.insert(Library.UnloadSignals, function() table.clear(PlayerDropdowns) end)
local function stripMarkup(value)
    return tostring(value or ""):gsub("<[^>]->", ""):gsub("&nbsp;", " ")
end
local function getGuiParent()
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    local ok, result = pcall(function() return CoreGui end)
    if ok and result then return result end
    return LocalPlayer:WaitForChild("PlayerGui")
end
local function ensureOverlay()
    if OverlayGui and OverlayGui.Parent then return OverlayGui end
    OverlayGui = Instance.new("ScreenGui")
    OverlayGui.Name = "EterniumFTAPOverlay"
    OverlayGui.ResetOnSpawn = false
    OverlayGui.IgnoreGuiInset = true
    OverlayGui.DisplayOrder = 10000
    OverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local parent = getGuiParent()
    local ok = pcall(function() OverlayGui.Parent = parent end)
    if not ok or not OverlayGui.Parent then
        OverlayGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    return OverlayGui
end
local function getCursorSize()
    local size = Library.CursorIconSize
    if typeof(size) == "UDim2" then
        return UDim2.fromOffset(math.clamp(size.X.Offset, 8, 64), math.clamp(size.Y.Offset, 8, 64))
    end
    local value = tonumber(size) or 20
    value = math.clamp(value, 8, 64)
    return UDim2.fromOffset(value, value)
end
local function ensureCursor()
    if CursorImage and CursorImage.Parent then return CursorImage end
    local gui = ensureOverlay()
    CursorLayer = Instance.new("Frame")
    CursorLayer.Name = "EterniumCustomCursorLayer"
    CursorLayer.Size = UDim2.fromScale(1, 1)
    CursorLayer.Position = UDim2.fromScale(0, 0)
    CursorLayer.BackgroundTransparency = 1
    CursorLayer.BorderSizePixel = 0
    CursorLayer.Active = false
    CursorLayer.Selectable = false
    CursorLayer.ZIndex = 11000
    CursorLayer.Parent = gui
    CursorImage = Instance.new("ImageLabel")
    CursorImage.Name = "EterniumCustomCursor"
    CursorImage.Size = getCursorSize()
    CursorImage.BackgroundTransparency = 1
    CursorImage.BorderSizePixel = 0
    CursorImage.Image = Library.CursorIcon or DefaultCursorImage
    CursorImage.ImageColor3 = Library.CursorIconColor or Color3.new(1, 1, 1)
    CursorImage.ScaleType = Enum.ScaleType.Fit
    CursorImage.ZIndex = 3
    CursorImage.Parent = CursorLayer
    return CursorImage
end
local function updateCursorImage()
    if not CursorImage or not CursorImage.Parent then return end
    CursorImage.Image = Library.CursorIcon or DefaultCursorImage
    CursorImage.Size = getCursorSize()
    CursorImage.ImageColor3 = Library.CursorIconColor or Color3.new(1, 1, 1)
end
local function updateCursor()
    if Library.Unloaded or not Library.ShowCustomCursor or not UserInputService.MouseEnabled then
        if CursorImage then CursorImage.Visible = false end
        if CursorConnection then
            CursorConnection:Disconnect()
            CursorConnection = nil
        end
        if OriginalMouseIconEnabled ~= nil then
            pcall(function() UserInputService.MouseIconEnabled = OriginalMouseIconEnabled end)
            OriginalMouseIconEnabled = nil
        end
        return false
    end
    ensureCursor()
    updateCursorImage()
    CursorImage.Visible = true
    if OriginalMouseIconEnabled == nil then
        OriginalMouseIconEnabled = UserInputService.MouseIconEnabled
        pcall(function() UserInputService.MouseIconEnabled = false end)
    end
    if not CursorConnection then
        CursorConnection = RunService.RenderStepped:Connect(function()
            if Library.Unloaded or not Library.ShowCustomCursor or not CursorImage or not CursorImage.Parent then return end
            local location = UserInputService:GetMouseLocation()
            CursorImage.Position = UDim2.fromOffset(location.X, location.Y)
        end)
    end
    return true
end
local function fireChanged(proxy, value, ...)
    local callbacks = proxy._changed
    for index = 1, #callbacks do
        pcall(callbacks[index], value, ...)
    end
end
local function isArray(value)
    if type(value) ~= "table" then return false end
    local count = 0
    for key in pairs(value) do
        if type(key) ~= "number" then return false end
        count += 1
    end
    return count == #value
end
local function toNativeMulti(value)
    if type(value) ~= "table" then return {} end
    if isArray(value) then return table.clone(value) end
    local result = {}
    for key, enabled in pairs(value) do
        if enabled then result[#result + 1] = key end
    end
    table.sort(result, function(a, b) return tostring(a) < tostring(b) end)
    return result
end
local function fromNativeMulti(value)
    local result = {}
    if type(value) == "table" then
        for _, item in ipairs(value) do result[item] = true end
    end
    return result
end
local function makeControlProxy(raw, kind, flag, group, options)
    local proxy = {
        _raw = raw,
        _group = group,
        _changed = {},
        _options = options,
        _multi = options.Multi == true,
        Type = kind,
        Flag = flag,
        Text = options.Text or options.Title or flag,
    }
    local function getValue()
        if proxy._multi then return fromNativeMulti(raw.Value) end
        return raw.Value
    end
    local function setValue(value, silent)
        if proxy._multi then value = toNativeMulti(value) end
        if type(raw.Set) == "function" then return raw:Set(value, silent == true) end
        raw.Value = value
        fireChanged(proxy, getValue())
        return true
    end
    function proxy:SetValue(value, silent)
        return setValue(value, silent)
    end
    function proxy:Set(value, silent)
        return setValue(value, silent)
    end
    function proxy:GetValue()
        return getValue()
    end
    function proxy:Get()
        return getValue()
    end
    function proxy:OnChanged(callback)
        if type(callback) == "function" then self._changed[#self._changed + 1] = callback end
        return self
    end
    function proxy:SetVisible(visible)
        if raw._row then raw._row.Visible = visible == true end
        return self
    end
    function proxy:SetDisabled(disabled)
        if type(raw.SetDisabled) == "function" then
            return raw:SetDisabled(disabled == true)
        end
        raw.Disabled = disabled == true
        if raw._row then raw._row:SetAttribute("EterniumUI_Disabled", raw.Disabled) end
        return true
    end
    function proxy:SetEnabled(enabled)
        return self:SetDisabled(not enabled)
    end
    function proxy:IsDisabled()
        return raw.Disabled == true
    end
    function proxy:SetText(value)
        if type(raw.Set) == "function" then raw:Set(stripMarkup(value)) end
        if raw._titleLabel and raw._titleLabel:IsA("TextLabel") then raw._titleLabel.Text = stripMarkup(value) end
        return self
    end
    function proxy:SetTitle(value)
        if type(raw.SetTitle) == "function" then raw:SetTitle(stripMarkup(value)) end
        return self
    end
    function proxy:SetValues(values)
        values = type(values) == "table" and values or {}
        if self._options.SpecialType == "Player" and self._options.ExcludeLocalPlayer then
            local filtered = {}
            for _, value in ipairs(values) do
                if value ~= LocalPlayer then filtered[#filtered + 1] = value end
            end
            values = filtered
        end
        if type(raw.SetValues) == "function" then raw:SetValues(values) end
        self._options.Values = values
        return self
    end
    function proxy:AddValues(values)
        local merged = {}
        local current = type(raw.getValues) == "function" and raw.getValues() or self._options.Values or {}
        for _, value in ipairs(current) do merged[#merged + 1] = value end
        if type(values) ~= "table" then values = { values } end
        for _, value in ipairs(values) do
            if not table.find(merged, value) then merged[#merged + 1] = value end
        end
        return self:SetValues(merged)
    end
    function proxy:SetDisabledValues(values)
        self._disabledValues = type(values) == "table" and table.clone(values) or {}
        self._options.DisabledValues = self._disabledValues
        if type(raw.SetDisabledValues) == "function" then raw:SetDisabledValues(self._disabledValues) end
        return self
    end
    function proxy:AddColorPicker(name, pickerOptions)
        return group:AddColorPicker(name, pickerOptions)
    end
    function proxy:AddButton(buttonOptions)
        return group:AddButton(buttonOptions)
    end
    function proxy:Fire()
        if type(raw.Fire) == "function" then return raw:Fire() end
    end
    setmetatable(proxy, {
        __index = function(self, key)
            if key == "Value" then return getValue() end
            if key == "Default" then
                if self._multi then return fromNativeMulti(raw.Default) end
                return raw.Default
            end
            if key == "Values" then
                if type(raw.getValues) == "function" then return raw.getValues() end
                return options.Values
            end
            if key == "Disabled" then return raw.Disabled end
            if key == "Mode" or key == "Modifiers" then return raw[key] end
            return raw[key]
        end,
        __newindex = function(self, key, value)
            if key == "Value" then setValue(value, true); return end
            raw[key] = value
        end,
    })
    if type(raw.Set) == "function" then
        local originalSet = raw.Set
        raw.Set = function(element, value, silent, ...)
            local result = originalSet(element, proxy._multi and toNativeMulti(value) or value, silent, ...)
            return result
        end
    end
    if type(raw.Set) == "function" and kind ~= "Button" then
        local originalCallback = options.Callback
        if type(originalCallback) == "function" then
            proxy._originalCallback = originalCallback
        end
    end
    if flag then
        Library.Options[flag] = proxy
        if kind == "Toggle" then Library.Toggles[flag] = proxy end
    end
    if group then group:_Track(proxy) end
    return proxy
end
local function registerNativeControl(group, nativeMethod, kind, id, suppliedOptions)
    local options = type(id) == "table" and table.clone(id) or table.clone(type(suppliedOptions) == "table" and suppliedOptions or {})
    local flag = type(id) == "string" and id or options.Flag or options.Id
    local title = options.Title or options.Text or (type(id) == "string" and id) or kind
    local callback = options.Callback or options.Func
    local multi = options.Multi == true
    local proxy
    local dropdownValues = options.Values or options.Options
    local isPlayerDropdown = nativeMethod == "AddDropdown" and options.SpecialType == "Player"
    if isPlayerDropdown then
        dropdownValues = type(dropdownValues) == "table" and table.clone(dropdownValues) or {}
        local filtered = {}
        for _, player in ipairs(dropdownValues) do
            if player ~= LocalPlayer or not options.ExcludeLocalPlayer then
                if not table.find(filtered, player) then filtered[#filtered + 1] = player end
            end
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if (player ~= LocalPlayer or not options.ExcludeLocalPlayer) and not table.find(filtered, player) then
                filtered[#filtered + 1] = player
            end
        end
        dropdownValues = filtered
        options.Values = dropdownValues
    end
    if nativeMethod == "AddDropdown" and multi then
        options.Default = toNativeMulti(options.Default)
    elseif nativeMethod == "AddDropdown" and type(options.Default) == "number" and type(dropdownValues) == "table" and not table.find(dropdownValues, options.Default) then
        options.Default = dropdownValues[options.Default]
    end
    local formatter = options.DisplayValue or options.FormatDisplayValue or options.FormatListValue
    local displayValue = type(formatter) == "function" and function(value)
        local ok, result = pcall(formatter, value)
        return ok and tostring(result) or tostring(value)
    end or nil
    local loadOptionImage = options.LoadOptionImage
    if not loadOptionImage and isPlayerDropdown and options.EnablePlayerImages then
        loadOptionImage = function(player)
            if typeof(player) ~= "Instance" or not player:IsA("Player") then return "" end
            local ok, image = pcall(function()
                local content = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                return content
            end)
            return ok and image or ""
        end
    end
    local nativeOptions = {
        Title = stripMarkup(title),
        Description = stripMarkup(options.Description or options.Tooltip or ""),
        Flag = flag,
        Default = options.Default,
        Min = options.Min,
        Max = options.Max,
        Step = options.Step or options.Increment or (type(options.Rounding) == "number" and 10 ^ -options.Rounding) or 1,
        Values = dropdownValues,
        Multi = multi,
        Searchable = options.Searchable,
        Placeholder = options.Placeholder,
        AllowNull = options.AllowNull == true,
        DisplayValue = displayValue,
        OptionImage = options.OptionImage,
        LoadOptionImage = loadOptionImage,
        OptionImageSize = options.OptionImageSize,
        OptionHeight = options.OptionHeight,
        Virtualized = options.Virtualized == true,
        DisabledValues = options.DisabledValues,
        ClearTextOnFocus = options.ClearTextOnFocus,
        AllowEmpty = options.AllowEmpty,
        EmptyReset = options.EmptyReset,
        Suffix = options.Suffix,
        ButtonText = options.ButtonText or "Run",
        Disabled = options.Disabled == true,
        Callback = function(value, ...)
            local publicValue = multi and fromNativeMulti(value) or value
            if type(callback) == "function" then callback(publicValue, ...) end
            if proxy then fireChanged(proxy, publicValue, ...) end
        end,
    }
    if nativeMethod == "AddButton" then
        nativeOptions.Callback = function(...)
            if type(callback) == "function" then callback(...) end
        end
    end
    if nativeMethod == "AddSlider" and nativeOptions.Step <= 0 then nativeOptions.Step = 1 end
    local raw
    if nativeMethod == "AddButton" then
        raw = group._tab:AddButton(nativeOptions)
    elseif nativeMethod == "AddDropdown" then
        raw = group._tab:AddDropdown(nativeOptions)
    elseif nativeMethod == "AddToggle" then
        raw = group._tab:AddToggle(nativeOptions)
    elseif nativeMethod == "AddSlider" then
        raw = group._tab:AddSlider(nativeOptions)
    elseif nativeMethod == "AddInput" then
        raw = group._tab:AddInput(nativeOptions)
    elseif nativeMethod == "AddColorPicker" then
        raw = group._tab:AddColorPicker(nativeOptions)
    elseif nativeMethod == "AddKeyPicker" then
        nativeOptions.OnTriggered = options.OnTriggered or callback
        nativeOptions.Default = options.Default or Enum.KeyCode.RightShift
        raw = group._tab:AddKeybind(nativeOptions)
    else
        return nil
    end
    local kindName = kind
    proxy = makeControlProxy(raw, kindName, flag, group, options)
    if isPlayerDropdown then
        table.insert(PlayerDropdowns, proxy)
    end
    if nativeMethod == "AddButton" then Library.Buttons[#Library.Buttons + 1] = proxy end
    group._lastCreated = proxy
    return proxy
end
local GroupMethods = {}
local function dependencyMatches(control, expected)
    if not control then return false end
    local actual = control.Value
    if type(actual) == "table" and type(expected) ~= "table" then
        return actual[expected] == true or table.find(actual, expected) ~= nil
    end
    return actual == expected
end
local function makeGroup(tabProxy, title, inheritedDependencies, isDependency, icon)
    local group = {
        _tab = tabProxy._native,
        _tabProxy = tabProxy,
        _controls = {},
        _dependencies = inheritedDependencies and table.clone(inheritedDependencies) or {},
        _section = nil,
        _isDependency = isDependency == true,
        _lastCreated = nil,
    }
    if title and title ~= "" then
        group._section = group._tab:AddSection({ Title = stripMarkup(title), Icon = icon })
    end
    if type(tabProxy._groups) == "table" then
        tabProxy._groups[#tabProxy._groups + 1] = group
    end
    if title and title ~= "" and type(tabProxy.Groupboxes) == "table" then
        tabProxy.Groupboxes[#tabProxy.Groupboxes + 1] = group
    end
    function group:_Track(control)
        self._controls[#self._controls + 1] = control
        self:_RefreshDependencies()
    end
    function group:_RefreshDependencies()
        local visible = true
        for _, dependency in ipairs(self._dependencies) do
            if not dependencyMatches(dependency[1], dependency[2]) then
                visible = false
                break
            end
        end
        if self._section and self._section._row then self._section._row.Visible = visible end
        for _, control in ipairs(self._controls) do control:SetVisible(visible) end
    end
    function group:_WatchDependency(control)
        if type(control) == "table" and type(control.OnChanged) == "function" then
            self._dependencyConnections = self._dependencyConnections or {}
            if not self._dependencyConnections[control] then
                self._dependencyConnections[control] = true
                control:OnChanged(function() self:_RefreshDependencies() end)
            end
        end
    end
    for _, dependency in ipairs(group._dependencies) do
        group:_WatchDependency(dependency[1])
    end
    function group:SetupDependencies(dependencies)
        if type(dependencies) == "table" then
            for _, dependency in ipairs(dependencies) do
                if type(dependency) == "table" and dependency[1] then
                    self._dependencies[#self._dependencies + 1] = { dependency[1], dependency[2] }
                    self:_WatchDependency(dependency[1])
                end
            end
        end
        self:_RefreshDependencies()
        return self
    end
    function group:AddDependencyBox()
        local dependencies = table.clone(self._dependencies)
        return makeGroup(tabProxy, "Additional settings", dependencies, true)
    end
    function group:AddToggle(id, options) return registerNativeControl(self, "AddToggle", "Toggle", id, options) end
    function group:AddButton(id, options) return registerNativeControl(self, "AddButton", "Button", id, options) end
    function group:AddSlider(id, options) return registerNativeControl(self, "AddSlider", "Slider", id, options) end
    function group:AddDropdown(id, options) return registerNativeControl(self, "AddDropdown", "Dropdown", id, options) end
    function group:AddInput(id, options) return registerNativeControl(self, "AddInput", "Input", id, options) end
    function group:AddColorPicker(id, options) return registerNativeControl(self, "AddColorPicker", "ColorPicker", id, options) end
    function group:AddKeyPicker(id, options) return registerNativeControl(self, "AddKeyPicker", "KeyPicker", id, options) end
    function group:AddDivider(titleText)
        if titleText and titleText ~= "" then
            local section = self._tab:AddSection({ Title = stripMarkup(titleText) })
            local proxy = { _raw = section }
            function proxy:SetVisible(visible) if section._row then section._row.Visible = visible == true end end
            self:_Track(proxy)
            return proxy
        end
        local proxy = { _raw = nil }
        function proxy:SetVisible() end
        self:_Track(proxy)
        return proxy
    end
    function group:AddLabel(id, options)
        local flag
        local text
        if type(id) == "table" then
            options = id
            text = options.Text or options.Title or options.Content or ""
        elseif type(options) == "table" then
            flag = id
            text = options.Text or options.Title or options.Content or id or ""
        else
            text = id or ""
        end
        local raw = self._tab:AddLabel(stripMarkup(text))
        local proxy = { _raw = raw, _row = raw._row, _group = self, Type = "Label", Flag = flag }
        function proxy:SetText(value)
            raw:Set(stripMarkup(value))
            return self
        end
        function proxy:Set(value) return self:SetText(value) end
        function proxy:SetVisible(visible)
            if raw._row then raw._row.Visible = visible == true end
            return self
        end
        function proxy:AddColorPicker(name, pickerOptions)
            return self._group:AddColorPicker(name, pickerOptions)
        end
        setmetatable(proxy, { __index = function(_, key) return raw[key] end })
        if flag then Library.Labels[flag] = proxy end
        if self._section then self:_Track(proxy) end
        return proxy
    end
    function group:AddParagraph(id, options)
        local data = type(id) == "table" and id or (type(options) == "table" and options or { Content = id })
        local raw = self._tab:AddParagraph({ Title = stripMarkup(data.Title or data.Text or ""), Content = stripMarkup(data.Content or data.Description or "") })
        local proxy = { _raw = raw, _row = raw._row, _group = self }
        function proxy:Set(value) raw:Set(stripMarkup(value)) end
        function proxy:SetText(value) raw:Set(stripMarkup(value)) end
        function proxy:SetVisible(value) if raw._row then raw._row.Visible = value == true end end
        if self._section then self:_Track(proxy) end
        return proxy
    end
    function group:AddImage(id, options)
        options = type(options) == "table" and options or {}
        local raw = self._tab:AddBanner({
            Image = options.Image,
            Height = options.Height or 120,
            Title = options.Title,
            SubTitle = options.SubTitle,
        })
        local proxy = { _raw = raw, _row = raw._holder, _group = self }
        function proxy:SetVisible(value) if raw._holder then raw._holder.Visible = value == true end end
        function proxy:SetText(value) if type(raw.SetTitle) == "function" then raw:SetTitle(stripMarkup(value)) end end
        if self._section then self:_Track(proxy) end
        return proxy
    end
    function group:AddTabbox(titleText)
        local parentTitle = titleText or "Options"
        local tabbox = { _group = self, _tabs = {} }
        function tabbox:AddTab(tabTitle, icon)
            local child = makeGroup(tabProxy, tabTitle or (parentTitle .. " " .. tostring(#self._tabs + 1)), self._group._dependencies, false, icon)
            self._tabs[#self._tabs + 1] = child
            return child
        end
        return tabbox
    end
    group.AddLeftTabbox = group.AddTabbox
    group.AddRightTabbox = group.AddTabbox
    function group:AddLeftGroupbox(titleText, icon) return makeGroup(tabProxy, titleText, self._dependencies, false, icon) end
    function group:AddRightGroupbox(titleText, icon) return makeGroup(tabProxy, titleText, self._dependencies, false, icon) end
    function group:Resize() return true end
    return setmetatable(group, { __index = GroupMethods })
end
function GroupMethods:AddTab(titleText, icon)
    return makeGroup(self._tabProxy, titleText or "Options", self._dependencies, false, icon)
end
local function makeTabProxy(nativeTab)
    local proxy = { _native = nativeTab, _groups = {}, Groupboxes = {} }
    function proxy:AddLeftGroupbox(title, icon)
        return makeGroup(self, title, nil, false, icon)
    end
    proxy.AddRightGroupbox = proxy.AddLeftGroupbox
    function proxy:AddLeftTabbox(title)
        local group = makeGroup(self, title or "Options", nil, false)
        return group:AddTabbox(title)
    end
    proxy.AddRightTabbox = proxy.AddLeftTabbox
    function proxy:AddDependencyBox()
        return makeGroup(self, "Additional settings", nil, true)
    end
    function proxy:AddSection(title) return self._native:AddSection({ Title = stripMarkup(title) }) end
    function proxy:AddDivider(title)
        local group = makeGroup(self, nil, nil, false)
        local result = group:AddDivider(title)
        return result
    end
    function proxy:AddLabel(...) return makeGroup(self, nil, nil, false):AddLabel(...) end
    function proxy:AddParagraph(...) return makeGroup(self, nil, nil, false):AddParagraph(...) end
    function proxy:AddToggle(...) return makeGroup(self, nil, nil, false):AddToggle(...) end
    function proxy:AddButton(...) return makeGroup(self, nil, nil, false):AddButton(...) end
    function proxy:AddSlider(...) return makeGroup(self, nil, nil, false):AddSlider(...) end
    function proxy:AddDropdown(...) return makeGroup(self, nil, nil, false):AddDropdown(...) end
    function proxy:AddInput(...) return makeGroup(self, nil, nil, false):AddInput(...) end
    function proxy:AddColorPicker(...) return makeGroup(self, nil, nil, false):AddColorPicker(...) end
    function proxy:AddKeyPicker(...) return makeGroup(self, nil, nil, false):AddKeyPicker(...) end
    function proxy:AddImage(...) return makeGroup(self, nil, nil, false):AddImage(...) end
    return proxy
end
function Library:CreateWindow(options)
    options = options or {}
    NativeWindow = EterniumUI:CreateWindow({
        Name = "Eternium",
        SubTitle = "by Coolio",
        Size = UDim2.fromOffset(760, 560),
        TwoColumns = true,
        Layout = { PagePadding = 18, ColumnGap = 18, MinColumnWidth = 230 },
        MinimizeKey = Enum.KeyCode.Z,
        ConfigId = "Eternium_FTAP",
        AutoLoad = true,
        NotifyPosition = options.NotifyPosition or "BottomRight",
        SearchEnabled = true,
        Theme = options.Theme,
    })
    assert(NativeWindow, "EterniumUI could not create the FTAP window")
    NativeWindow.MainFrame = NativeWindow.Frame
    function NativeWindow:GetSidebarWidth()
        return self._legacySidebarWidth or 178
    end
    function NativeWindow:SetSidebarWidth(width)
        self._legacySidebarWidth = tonumber(width) or self._legacySidebarWidth or 178
        return true
    end
    function NativeWindow:SetCornerRadius(radius)
        local value = tonumber(radius)
        if not value then return false, "Expected a numeric corner radius" end
        Library.CornerRadius = math.clamp(value, 0, 20)
        return EterniumUI:SetCornerRadius(Library.CornerRadius)
    end
    function NativeWindow:AddDialog(id, dialogOptions)
        dialogOptions = dialogOptions or {}
        local buttons = {}
        for _, button in ipairs(dialogOptions.FooterButtons or dialogOptions.Buttons or {}) do
            local buttonData = button
            buttons[#buttons + 1] = {
                Title = stripMarkup(buttonData.Title or "Continue"),
                Callback = function()
                    if type(buttonData.Callback) == "function" then buttonData.Callback() end
                end,
            }
        end
        return EterniumUI:Notify({
            Title = stripMarkup(dialogOptions.Title or tostring(id or "Eternium")),
            Content = stripMarkup(dialogOptions.Description or ""),
            Style = "Warning",
            Duration = #buttons > 0 and 0 or 5,
            Buttons = buttons,
        })
    end
    local nativeAddTab = NativeWindow.AddTab
    function NativeWindow:AddTab(title, icon)
        if type(title) == "table" then
            icon = title.Icon
            title = title.Title
        end
        local cleanTitle = stripMarkup(title or "Tab")
        local nativeTab = nativeAddTab(self, { Title = cleanTitle, Icon = icon })
        if cleanTitle:lower() == "settings" and not self._eterniumSettingsBuilt then
            self._eterniumSettingsBuilt = true
            self:BuildAppearanceSection(nativeTab)
        end
        local proxy = makeTabProxy(nativeTab)
        Library.Tabs[#Library.Tabs + 1] = proxy
        return proxy
    end
    NativeWindow:SetCornerRadius(Library.CornerRadius)
    updateCursor()
    return NativeWindow
end
function Library:GiveSignal(connection)
    if connection then
        if self.Unloaded then
            pcall(function() connection:Disconnect() end)
        else
            self.Signals[#self.Signals + 1] = connection
        end
    end
    return connection
end
function Library:OnUnload(callback)
    if type(callback) == "function" then self.UnloadSignals[#self.UnloadSignals + 1] = callback end
    return callback
end
function Library:Notify(options)
    options = options or {}
    return EterniumUI:Notify({
        Title = stripMarkup(options.Title or "Eternium"),
        Content = stripMarkup(options.Content or options.Description or options.Text or ""),
        Duration = options.Duration or options.Time or 3,
        Style = options.Style or "Info",
    })
end
function Library:SetDPIScale(value)
    if NativeWindow and NativeWindow.SetScale then
        return NativeWindow:SetScale(math.clamp((tonumber(value) or 100) / 100, 0.8, 1.2))
    end
end
function Library:SetNotifySide(value)
    local side = tostring(value or "Right"):lower()
    return EterniumUI:SetNotifyPosition(side == "left" and "BottomLeft" or "BottomRight")
end
function Library:SetCustomCursorEnabled(enabled)
    self.ShowCustomCursor = enabled == true
    return updateCursor()
end
function Library:ChangeCursorIcon(value)
    self.CursorIcon = type(value) == "string" and value or nil
    updateCursor()
    updateCursorImage()
    return true
end
function Library:SetCursorIconColor(value)
    if typeof(value) ~= "Color3" then return false end
    self.CursorIconColor = value
    updateCursorImage()
    return true
end
function Library:ChangeCursorIconSize(value)
    self.CursorIconSize = value
    updateCursorImage()
    return true
end
function Library:ResetCursorIcon()
    self.CursorIcon = nil
    self.CursorIconSize = UDim2.fromOffset(20, 20)
    updateCursorImage()
    return true
end
function Library:AddDraggableLabel(text)
    local gui = ensureOverlay()
    local label = Instance.new("TextLabel")
    label.Name = "EterniumDraggableLabel"
    label.AnchorPoint = Vector2.new(0.5, 0.5)
    label.Position = UDim2.fromScale(0.5, 0.8)
    label.Size = UDim2.fromOffset(240, 30)
    label.BackgroundColor3 = Color3.fromRGB(26, 27, 31)
    label.BackgroundTransparency = 0.08
    label.BorderSizePixel = 0
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Color3.fromRGB(242, 243, 245)
    local sourceText = stripMarkup(text)
    local function updateText()
        label.Text = sourceText
    end
    updateText()
    label.Visible = true
    label.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label
    local proxy = { Label = label }
    function proxy:SetVisible(value) label.Visible = value == true end
    function proxy:SetText(value)
        sourceText = stripMarkup(value)
        updateText()
    end
    function proxy:Destroy()
        if label.Parent then label:Destroy() end
    end
    ActiveDraggables[#ActiveDraggables + 1] = proxy
    return proxy
end
function Library:AddDraggableButton(text, callback)
    local gui = ensureOverlay()
    local button = Instance.new("TextButton")
    button.Name = "EterniumDraggableButton"
    button.Size = UDim2.fromOffset(120, 38)
    button.Position = UDim2.new(0.5, -60, 0.7, 0)
    button.BackgroundColor3 = Color3.fromRGB(26, 27, 31)
    button.TextColor3 = Color3.fromRGB(242, 243, 245)
    button.Font = Enum.Font.GothamMedium
    button.TextSize = 13
    local sourceText = stripMarkup(text)
    local function updateText()
        button.Text = sourceText
    end
    updateText()
    button.AutoButtonColor = false
    button.BorderSizePixel = 0
    button.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(70, 72, 79)
    stroke.Transparency = 0.2
    stroke.Parent = button
    button.Activated:Connect(function()
        if type(callback) == "function" then pcall(callback) end
    end)
    local dragging = false
    local dragStart, startPosition
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = button.Position
        end
    end)
    table.insert(Library.Signals, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            button.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end))
    table.insert(Library.Signals, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
    local proxy = { Button = button }
    function proxy:Destroy()
        if button.Parent then button:Destroy() end
    end
    ActiveDraggables[#ActiveDraggables + 1] = proxy
    return proxy
end
function Library:Unload()
    if self.Unloaded then return end
    self.Unloaded = true
    if CursorConnection then
        pcall(function() CursorConnection:Disconnect() end)
        CursorConnection = nil
    end
    if OriginalMouseIconEnabled ~= nil then
        pcall(function() UserInputService.MouseIconEnabled = OriginalMouseIconEnabled end)
        OriginalMouseIconEnabled = nil
    end
    for index = #self.UnloadSignals, 1, -1 do
        pcall(self.UnloadSignals[index])
    end
    for index = #self.Signals, 1, -1 do
        local connection = self.Signals[index]
        if connection and connection.Connected then pcall(function() connection:Disconnect() end) end
    end
    for index = #ActiveDraggables, 1, -1 do
        pcall(function() ActiveDraggables[index]:Destroy() end)
    end
    if OverlayGui and OverlayGui.Parent then OverlayGui:Destroy() end
    pcall(function() EterniumUI:Destroy() end)
end
Library.ScreenGui = {
    QueryDescendants = function(_, className)
        local result = {}
        if NativeWindow and NativeWindow.Frame then
            for _, item in ipairs(NativeWindow.Frame:GetDescendants()) do
                if item:IsA(className) then result[#result + 1] = item end
            end
        end
        if OverlayGui and OverlayGui.Parent then
            for _, item in ipairs(OverlayGui:GetDescendants()) do
                if item:IsA(className) then result[#result + 1] = item end
            end
        end
        return result
    end,
}
local environment = type(getgenv) == "function" and getgenv() or _G
environment.EterniumUI = EterniumUI
EterniumUI._EterniumShutdown = function()
    return EterniumUI:Destroy()
end
return Library
