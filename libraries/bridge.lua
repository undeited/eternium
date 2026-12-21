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
    local function wrapCallback(options)
        local callback = options.Callback
        options.Callback = function(value, ...)
            local ok, err = true, nil
            if type(callback) == "function" then
                ok, err = pcall(callback, value, ...)
            end
            if type(Hub.SaveSettings) == "function" then pcall(Hub.SaveSettings) end
            if not ok then error(err, 0) end
        end
        return options
    end
    local function prepare(options, kind)
        local result = copyOptions(options)
        if result.Flag == nil then result.Flag = nextFlag(kind, result.Title) end
        if result.Default == nil then result.Default = result.Value end
        return result
    end
    local function attach(tab)
        function tab:Toggle(options)
            local prepared = wrapCallback(prepare(options, "toggle"))
            return self:AddToggle(prepared)
        end
        function tab:Button(options)
            local prepared = copyOptions(options)
            local callback = prepared.Callback
            prepared.Callback = function(...)
                local ok, err = true, nil
                if type(callback) == "function" then ok, err = pcall(callback, ...) end
                if type(Hub.SaveSettings) == "function" then pcall(Hub.SaveSettings) end
                if not ok then error(err, 0) end
            end
            return self:AddButton(prepared)
        end
        function tab:Dropdown(options)
            local prepared = wrapCallback(prepare(options, "dropdown"))
            local control = self:AddDropdown(prepared)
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
            return self:AddSlider(wrapCallback(prepare(options, "slider")))
        end
        function tab:Input(options)
            return self:AddInput(wrapCallback(prepare(options, "input")))
        end
        function tab:Keybind(options)
            return self:AddKeybind(wrapCallback(prepare(options, "keybind")))
        end
        function tab:Colorpicker(options)
            return self:AddColorPicker(wrapCallback(prepare(options, "color")))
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
