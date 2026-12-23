            Default = espConfig.Blackhole.NameOutlineColor,
            Title = "Name Outline",
            Callback = function(arg)
                fn21("Blackhole", "NameOutlineColor", arg)
            end,
        })

        local Config = esp:AddTab("Config", "settings")

        Config:AddDropdown("EspConfDD", {
            Values = { "Player ESP", "Server ESP", "Sticky ESP", "Blackhole ESP" },
            Default = 1,
            Multi = false,
            Text = "Select which to configure",
        })

        Config:AddDivider()
        local v20 = Config:AddDependencyBox()
        v20:SetupDependencies({ { options.EspConfDD, "Player ESP" } })
        v20:AddDivider("Highlight")

        v20:AddToggle("PlayerHighlightEnabled", {
            Text = "Enabled",
            Default = espConfig.Player.HighlightEnabled,
            Callback = function(arg)
                fn21("Player", "HighlightEnabled", arg)
            end,
        })

        v20:AddSlider("PlayerFillTrans", {
            Text = "Fill Transparency",
            Default = espConfig.Player.FillTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Player", "FillTransparency", arg)
            end,
        })

        v20:AddSlider("PlayerOutlTrans", {
            Text = "Outline Transparency",
            Default = espConfig.Player.OutlineTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = function(arg)
                fn21("Player", "OutlineTransparency", arg)
            end,
        })

        tbl12.AddRainbowToggle(v20, "PlayerFillRainbow", "Rainbow Fill", "HighlightFill")
        tbl12.AddRainbowToggle(v20, "PlayerOutlineRainbow", "Rainbow Outline", "HighlightOutline")
        local v21 = Config:AddDependencyBox()
        v21:SetupDependencies({ { options.EspConfDD, "Player ESP" } })
        v21:AddDivider("Name")

        v21:AddToggle("NameESPEnabled", {
            Text = "Enabled",
            Default = true,
            Callback = function(arg)
                fn21("Player", "NameEnabled", arg)
            end,
        })

        v21:AddDropdown("FFNameESP", {
            Values = tbl7.ESPFonts,
            Default = 2,
            Multi = false,
            Text = "Font Face",
            Callback = function(arg)
                local value = toggles.BoldToggleFF and toggles.BoldToggleFF.Value
                local v22 = fn21
                local str5

                if value then
                    str5 = "|Bold"
                else
                    str5 = ""
                end

                v22("Player", "NameFont", arg .. str5)
            end,
        })

        v21:AddToggle("BoldToggleFF", {
            Text = "Bold?",
            Default = true,
            Callback = function(arg)
                local value

                if options.FFNameESP then
                    value = options.FFNameESP.Value
                else
                    value = "Arial"
                end

                local v22 = fn21
                local str5

                if arg then
                    str5 = "|Bold"
                else
                    str5 = ""
                end

                v22("Player", "NameFont", value .. str5)
            end,
        })

        v21:AddToggle("NameShowIconToggle", {
            Text = "Show Icon",
            Default = espConfig.Player.NameShowIcon,
            Callback = function(arg)
                fn21("Player", "NameShowIcon", arg)
            end,
        })

        tbl12.AddRainbowToggle(v21, "NameFillRainbow", "Rainbow Name", "NameEspFill")
