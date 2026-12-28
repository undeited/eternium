return function(EterniumUI, Window, Hub, GameKey)
    local counters = {}
    local icons = {
        ["Auto Farm"] = "sprout",
        Autofarm = "activity",
        Combat = "swords",
        Visual = "eye",
        Misc = "sliders-horizontal",
        Gym = "dumbbell",
        Boss = "crown",
        Appearance = "palette",
    }
    local function slug(value)
        local text = tostring(value or "control"):lower()
        text = text:gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", "")
        return text ~= "" and text or "control"
    end
    local function nextFlag(kind, title)
        local base = kind .. "_" .. slug(title)
        counters[base] = (counters[base] or 0) + 1
        return "hub_" .. slug(GameKey) .. "_" .. base .. "_" .. tostring(counters[base])
    end
    local function copyOptions(options)
        local result = {}
        if type(options) == "table" then
            for key, value in pairs(options) do result[key] = value end
        end
        return result
    end
    local function copySerializable(value, seen, depth)
        local valueType = type(value)
        if valueType == "nil" or valueType == "boolean" or valueType == "string" then return value, true end
        if valueType == "number" then
            if value ~= value or value == math.huge or value == -math.huge then return nil, false end
            return value, true
        end
        local runtimeType = typeof(value)
        if runtimeType == "Color3" then
            return { __eterniumType = "Color3", r = value.R, g = value.G, b = value.B }, true
        end
        if runtimeType == "EnumItem" then
            local enumType = tostring(value.EnumType):match("^Enum%.(.+)$")
            if not enumType then return nil, false end
            return { __eterniumType = "EnumItem", enumType = enumType, name = value.Name }, true
        end
        if valueType ~= "table" or depth > 5 or seen[value] then return nil, false end
        seen[value] = true
        local result = {}
        for key, item in pairs(value) do
            if type(key) ~= "string" and type(key) ~= "number" then
                seen[value] = nil
                return nil, false
            end
            local copied, valid = copySerializable(item, seen, depth + 1)
            if not valid then
                seen[value] = nil
                return nil, false
            end
            result[key] = copied
        end
        seen[value] = nil
        return result, true
    end
    local function restoreSerializable(value, seen, depth)
        if type(value) ~= "table" then return value, true end
        if depth > 5 or seen[value] then return nil, false end
        if value.__eterniumType == "Color3" then
            if type(value.r) ~= "number" or type(value.g) ~= "number" or type(value.b) ~= "number" then return nil, false end
            return Color3.new(math.clamp(value.r, 0, 1), math.clamp(value.g, 0, 1), math.clamp(value.b, 0, 1)), true
        end
        if value.__eterniumType == "EnumItem" then
            local enum = Enum[value.enumType]
            local item = enum and enum[value.name]
            if item == nil then return nil, false end
            return item, true
        end
        seen[value] = true
        local result = {}
        for key, item in pairs(value) do
            local restored, valid = restoreSerializable(item, seen, depth + 1)
            if not valid then
                seen[value] = nil
                return nil, false
            end
            result[key] = restored
        end
        seen[value] = nil
        return result, true
    end
    local function validValue(kind, value, options)
        if kind == "toggle" then return type(value) == "boolean" end
        if kind == "slider" then return type(value) == "number" end
        if kind == "input" then return type(value) == "string" end
        if kind == "color" then return typeof(value) == "Color3" end
        if kind == "keybind" then return value == nil or (typeof(value) == "EnumItem" and tostring(value.EnumType) == "Enum.KeyCode") end
        if kind == "dropdown" then
            if options.Multi == true then
                if type(value) ~= "table" then return false end
                local allowed = options.Values or options.Options or {}
                if #allowed == 0 then return true, value end
                local filtered = {}
                for _, item in ipairs(value) do
                    for _, option in ipairs(allowed) do
                        if item == option then
                            filtered[#filtered + 1] = item
                            break
                        end
                    end
                end
                return true, filtered
            end
            if type(value) ~= "string" and type(value) ~= "number" and type(value) ~= "boolean" then return false end
            local allowed = options.Values or options.Options or {}
            if #allowed == 0 then return true end
            for _, option in ipairs(allowed) do
                if value == option then return true end
            end
            return false
        end
        return true
    end
    local function prepare(options, kind)
        local result = copyOptions(options)
        if result.Flag == nil then result.Flag = nextFlag(kind, result.Title) end
        local savedState
        local stored = type(Hub.Toggles) == "table" and Hub.Toggles[result.Flag] or nil
        if stored ~= nil then
            if kind == "keybind" and type(stored) == "table" and stored.__eterniumType == "Keybind" then
                local key, valid = restoreSerializable(stored.key, {}, 0)
                if stored.key == false then key = nil; valid = true end
                if valid and (key == nil or validValue(kind, key, result)) then
                    result.Default = key
                    result.DefaultMods = type(stored.mods) == "string" and stored.mods or ""
                    savedState = { Key = key, Mods = result.DefaultMods }
                end
            else
                local restored, valid = restoreSerializable(stored, {}, 0)
                if valid then
                    local accepted, filtered = validValue(kind, restored, result)
                    if accepted then
                        if kind == "dropdown" and result.Multi == true then restored = filtered end
                        result.Default = restored
                        savedState = restored
                    end
                end
            end
        end
        if result.Default == nil then result.Default = result.Value end
        return result, savedState
    end
    local function saveValue(flag, value)
        if flag == nil or type(Hub.Toggles) ~= "table" then return end
        local stored, valid = copySerializable(value, {}, 0)
        if valid then
            Hub.Toggles[flag] = stored
            if type(Hub.SaveSettings) == "function" then pcall(Hub.SaveSettings) end
        end
    end
    local function wrapCallback(options, kind)
        if kind == "keybind" then
            local callback = options.OnChanged
            options.OnChanged = function(value, modifiers, ...)
                local ok, err = true, nil
                if type(callback) == "function" then ok, err = pcall(callback, value, modifiers, ...) end
                if ok then
                    local key, valid = copySerializable(value, {}, 0)
                    if valid then
                        if key == nil then key = false end
                        saveValue(options.Flag, {
                            __eterniumType = "Keybind",
                            key = key,
                            mods = type(modifiers) == "string" and modifiers or "",
                        })
                    end
                end
                if not ok then error(err, 0) end
            end
        else
            local callback = options.Callback
            options.Callback = function(value, ...)
                local ok, err = true, nil
                if type(callback) == "function" then ok, err = pcall(callback, value, ...) end
                if ok then saveValue(options.Flag, value) end
                if not ok then error(err, 0) end
            end
        end
        return options
    end
    local function restoreControl(control, kind, savedState)
        if savedState == nil or type(control) ~= "table" or type(control.Set) ~= "function" then return end
        local ok
        if kind == "keybind" then
            ok = pcall(control.Set, control, savedState.Key, false, savedState.Mods)
        else
            ok = pcall(control.Set, control, savedState, false)
        end
        if not ok and type(EterniumUI.Notify) == "function" then
            pcall(function()
                EterniumUI:Notify({
                    Title = "Settings restore",
                    Content = "A saved setting could not be applied: " .. tostring(control.Id or control.Flag or kind),
                    Duration = 5,
                    Style = "Warning",
                })
            end)
        end
    end
    local function addControl(tab, options, kind, methodName)
        local prepared, savedState = prepare(options, kind)
        wrapCallback(prepared, kind)
        local control = tab[methodName](tab, prepared)
        restoreControl(control, kind, savedState)
        return control
    end
    local function attach(tab)
        function tab:Toggle(options)
            return addControl(self, options, "toggle", "AddToggle")
        end
        function tab:Button(options)
            local prepared = copyOptions(options)
            local callback = prepared.Callback
            prepared.Callback = function(...)
                local ok, err = true, nil
                if type(callback) == "function" then ok, err = pcall(callback, ...) end
                if not ok then error(err, 0) end
            end
            return self:AddButton(prepared)
        end
        function tab:Dropdown(options)
            local control = addControl(self, options, "dropdown", "AddDropdown")
            if control then
                function control:Refresh(values, preserve)
                    self:SetValues(values)
                    if preserve ~= true then
                        local current = self.Value
                        local found = false
                        for _, value in ipairs(values or {}) do
                            if value == current then found = true break end
                        end
                        if not found then self:Set((values or {})[1], true) end
                    end
                    return true
                end
            end
            return control
        end
        function tab:Slider(options)
            return addControl(self, options, "slider", "AddSlider")
        end
        function tab:Input(options)
            return addControl(self, options, "input", "AddInput")
        end
        function tab:Keybind(options)
            return addControl(self, options, "keybind", "AddKeybind")
        end
        function tab:Colorpicker(options)
            return addControl(self, options, "color", "AddColorPicker")
        end
        tab.ColorPicker = tab.Colorpicker
        function tab:Paragraph(options)
            return self:AddParagraph(options)
        end
        function tab:Section(options)
            return self:AddSection(options)
        end
        function tab:Divider()
            return self:AddDivider()
        end
        return tab
    end
    function Window:Tab(options)
        options = options or {}
        local title = options.Title or options.Name or "Tab"
        return attach(self:AddTab({ Title = title, Icon = options.Icon or icons[title] or "layout-dashboard" }))
    end
    function Window:SetToggleKey(key)
        if type(self.SetMinimizeKey) == "function" then
            self:SetMinimizeKey(key)
        end
    end
    Window.UIElements = { Main = Window.Frame }
    function Window:Destroy()
        return EterniumUI:Destroy()
    end
    return Window
end
