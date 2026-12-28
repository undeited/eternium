                "FoodMayonnaise",
                "FoodMeatStick",
                "FoodMushroomPoison",
                "FoodPizzaCheese",
                "FoodPizzaPepperoni",
                "FoodSodaCan",
                "PoopPile",
                "PoopPileSparkle",
            },
            Default = 1,
            Multi = false,
            Text = "Type",
            Tooltip = "What interactable item will you use when doing Anti Net-Owner",
            Callback = function(antiInputType)
                tbl9.AntiInputType = antiInputType
            end,
        })

        Config:AddSlider("AntiInpLagDel", {
            Text = "Grab & Drop Delay",
            Default = 0.05,
            Min = 0,
            Max = 0.3,
            Suffix = " sec",
            Rounding = 2,
            Callback = function(inputLgDelay)
                tbl9.InputLgDelay = inputLgDelay
            end,
        })

        Config:AddLabel("Below 0.05 can cause high ping")

        Config:AddSlider("ItemTransAK", {
            Text = "Item Transparency",
            Default = tbl9.AILTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Callback = function(ailTransparency)
                tbl9.AILTransparency = ailTransparency
            end,
        })

        Config:AddDivider("Anti-Kick")
        local antiKickSettings = tbl7.AntiKickSettings

        local AntiKickHL = Config:AddToggle("AntiKickHL", {
            Text = "Highlight",
            Default = antiKickSettings.Highlight,
            Tooltip = "Highlights the shuriken",
            Callback = function(highlight)
                antiKickSettings.Highlight = highlight
            end,
        })

        AntiKickHL:AddColorPicker("AKFill", {
            Default = antiKickSettings.HighlightFill,
            Title = "Fill Color",
            Callback = function(highlightFill)
                antiKickSettings.HighlightFill = highlightFill
            end,
        })

        AntiKickHL:AddColorPicker("AKOutline", {
            Default = antiKickSettings.HighlightOutl,
            Title = "Outline Color",
            Callback = function(highlightOutl)
                antiKickSettings.HighlightOutl = highlightOutl
            end,
        })

        tbl12.AddRainbowToggle(Config, "RGBAKFill", "RGB Fill", "AKFill")
        tbl12.AddRainbowToggle(Config, "RGBAKOutline", "RGB Outline", "AKOutline")

        Config:AddSlider("FillTransAK", {
            Text = "Fill Transparency",
            Default = antiKickSettings.HighlightFT,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Callback = function(highlightFT)
                antiKickSettings.HighlightFT = highlightFT
            end,
        })

        Config:AddSlider("OutlTransAK", {
            Text = "Outline Transparency",
            Default = antiKickSettings.HighlightOT,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Callback = function(highlightOT)
                antiKickSettings.HighlightOT = highlightOT
            end,
        })

        Config:AddSlider("ShurTransAK", {
            Text = "Shuriken Transparency",
            Default = antiKickSettings.Transparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Callback = function(transparency)
                antiKickSettings.Transparency = transparency
            end,
        })
    end

    do
        local selectedPlayers = tbl7.SelectedPlayers
        tbl12.CreatePlayerDropdown(tbl15.Target:AddLeftGroupbox("Target", "circle-user-round"), "Target", selectedPlayers)
    end

    do
        local Apply = tbl15.Target:AddLeftGroupbox("Apply", "dock")
        tbl12.CreateLoopToggle(Apply, "LoopApplyMethodTSel", "LoopApplyMethodT", false, false, tbl7.SelectedPlayers)
        tbl12.CreateLoopToggle(Apply, "LoopApplyMethodTServ", "LoopApplyMethodTServer", true, false, tbl7.SelectedPlayers)
        tbl12.CreateApplyButton(Apply, false, false, tbl7.SelectedPlayers)
        tbl12.CreateApplyButton(Apply, true, false, tbl7.SelectedPlayers)
    end

    do
        local v20 = tbl15.Target:AddRightGroupbox("Method Settings", "apple")

        v20:AddDropdown("MethodSettingsTargets", {
            Values = {
                "Kick",
                "Void",
                "Kill",
                "Bring",
                "Destroy Food",
                "Remove Gucci",
                "Remove Invisibility",
                "Delete Seatables",
            },
            Multi = true,
            AllowNull = true,
            Text = "Methods",
            Callback = function(targetMethods)
                tbl7.TargetMethods = targetMethods
            end,
        })

        local v21 = v20:AddDependencyBox()
        v21:SetupDependencies({ { options.MethodSettingsTargets, "Kick" } })
        v21:AddDivider("Kick Settings")

        v21:AddDropdown("NKDelayConf", {
            Values = { "Normal", "Faster but worse" },
            Multi = false,
            Default = 1,
            Text = "Delay Mode",
            Callback = function(nkDelayMode)
                tbl9.NKDelayMode = nkDelayMode
            end,
        })

        v21:AddToggle("RagdollNK", {
            Text = "Loop Ragdoll",
            Default = true,
            Callback = function(ragdollInNK)
                tbl8.RagdollInNK = ragdollInNK
            end,
        })

        v21:AddToggle("AntiKickRemoverNK", {
            Text = "Remove Anti-Kick",
            Default = true,
            Callback = function(deleteShurInNK)
                tbl8.DeleteShurInNK = deleteShurInNK
            end,
        })

        v21:AddToggle("EKIToggle", {
            Text = "Experimental Kick Improvements [BETA]",
            Risky = true,
            Default = tbl8.EKI,
            Tooltip = "Improves the kick, but can get very buggy! This also doesn't work on bad executors",
            DisabledTooltip = "Missing executor API: " .. compat.MissingText("Experimental Kick Improvements"),
            Disabled = not compat.IsSupported("Experimental Kick Improvements"),
            Callback = function(eki)
                tbl8.EKI = eki
            end,
        })

        v21:AddSlider("HeightNK", {
            Text = "Kick Height",
            Default = 15,
            Min = 0,
            Max = 28,
            Compact = true,
            Rounding = 0,
            Callback = function(nkOffset)
                tbl9.NKOffset = nkOffset
            end,
        })

        v21:AddButton({
            Text = "TP to Void Platform",
            Tooltip = "Teleports you to a platform where victim cant spawn anti-kick shurikens, though it affects you as well [Only works when you have Anti-Kick on and only works good on cheaters]",
            Func = function()
                local v22
                v22, v22 = tbl12.Char()

                if v22 then
                    tbl12.Teleport(v22, part3.CFrame + Vector3.new(0, 10, 0))
                end
            end,
        })

        v21:AddDivider("Kick Server Settings")

        v21:AddDropdown("KickServerMethod", {
            Values = { "Circle + Lag", "Void" },
            Multi = false,
            Default = 1,
            Text = "Kick Server Method",
            Callback = function(kickServerMethod)
                tbl9.KickServerMethod = kickServerMethod
            end,
        })

        local v22 = v20:AddDependencyBox()
        v22:SetupDependencies({ { options.MethodSettingsTargets, "Remove Gucci" } })
        v22:AddDivider("Remove-Gucci Settings")

        v22:AddToggle("RagdollInRG", {
            Text = "Break Player? [Inf Ragdoll]",
            Default = false,
            Tooltip = "This takes 1.5 seconds, use only if you have time!",
            Callback = function(ragdollInRG)
                tbl8.RagdollInRG = ragdollInRG
            end,
        })

        v22:AddButton({
            Text = "Fix Gucci Remover",
            Tooltip = "Fixes Remove Gucci bugs if it's not working",
            Func = function()
                for k in tbl7.SelectedPlayers, nil, nil do
                    local v23, v24 = tbl12.GetInventory(k)

                    if v23 then
                        for _, v25 in v23:GetChildren() do
                            local vehicleSeat = v25:FindFirstChildWhichIsA("VehicleSeat") or v25:FindFirstChildWhichIsA("Seat")

                            if vehicleSeat then
                                tbl12.ResetGucciSeat(vehicleSeat)
                            end
                        end

                        if v24 then
                            for _, v25 in v24:GetChildren() do
                                local vehicleSeat = v25:FindFirstChildWhichIsA("VehicleSeat") or v25:FindFirstChildWhichIsA("Seat")

                                if vehicleSeat then
                                    tbl12.ResetGucciSeat(vehicleSeat)
                                end
                            end
                        end
                    end
                end
            end,
        })
    end

    do
        local selectedPlayersBlob = tbl7.SelectedPlayersBlob
        tbl12.CreatePlayerDropdown(tbl15.Blobman:AddLeftGroupbox("Target", "circle-user-round"), "Blobman", selectedPlayersBlob)
    end

    do
        local Apply = tbl15.Blobman:AddLeftGroupbox("Apply", "dock")
        tbl12.CreateLoopToggle(Apply, "LoopApplyMethodSel", "LoopApplyMethod", false, true, tbl7.SelectedPlayersBlob)
        tbl12.CreateLoopToggle(Apply, "LoopApplyMethodServ", "LoopApplyMethodServer", true, true, tbl7.SelectedPlayersBlob)
        tbl12.CreateApplyButton(Apply, false, true, tbl7.SelectedPlayersBlob)
        tbl12.CreateApplyButton(Apply, true, true, tbl7.SelectedPlayersBlob)
    end

    do
        local Settings = tbl15.Blobman:AddRightGroupbox("Settings", "settings")

        local autoSeatToken = 0

        Settings:AddToggle("AutoSeatBlobman", {
            Text = "Auto Sit Blobman",
            Default = false,
            Callback = function(autoSeatBlobman)
                tbl8.AutoSeatBlobman = autoSeatBlobman
                autoSeatToken += 1
                local token = autoSeatToken

                if not autoSeatBlobman then
                    return
                end

                task.spawn(function()
                    while not flag11 and tbl8.AutoSeatBlobman and autoSeatToken == token and task.wait(0.1) do
                        pcall(tbl14.Sit)
                    end
                end)
            end,
        })

        Settings:AddToggle("FreezeBlob", { Text = "Freeze Blobman", Default = false, Callback = tbl14.SetFrozen })
    end

    do
        local v20 = tbl15.Blobman:AddRightGroupbox("Method Settings", "apple")

        v20:AddDropdown("MethodSettingsBlobs", {
            Values = { "Kick", "Kill", "Bring", "Grab", "Lock", "Follow", "Remove Gucci" },
            Default = 1,
            Multi = false,
            Text = "Blobman Method",
            Callback = function(blobMethod)
                tbl9.BlobMethod = blobMethod
            end,
        })

        v20:AddDivider()
        local v21 = v20:AddDependencyBox()
        v21:SetupDependencies({ { options.MethodSettingsBlobs, "Kick" } })

        v21:AddDropdown("KickSettingBlob", {
            Values = { "Grab-Drop", "Grab-Release" },
            Default = 1,
            Multi = false,
            Text = "Kick Method",
            Callback = function(arg)
                if arg == "Grab-Drop" then
                    tbl9.BKMethod = 1
                elseif arg == "Grab-Release" then
                    tbl9.BKMethod = 2
                end
            end,
        })

        v21:AddToggle("ShurikenDeleteBlob", {
            Text = "Remove Anti-Kick [Sticky]",
            Default = true,
            Callback = function(deleteShurInBlobK)
                tbl8.DeleteShurInBlobK = deleteShurInBlobK
            end,
        })

        local v22 = v21:AddDependencyBox()
        v22:SetupDependencies({ { options.KickSettingBlob, "Grab-Drop" } })

        v22:AddToggle("NetOwninKick", {
            Default = false,
            Text = "Net Owner Spam",
            Callback = function(networkOwnerInKick)
                tbl8.NetworkOwnerInKick = networkOwnerInKick
            end,
        })

        v21:AddDivider()
        v21:AddSlider("BlobKickX", { Text = "X Offset", Default = 0, Min = -5, Max = 5, Compact = true, Rounding = 1 })
        v21:AddSlider("BlobKickY", { Text = "Y Offset", Default = 25, Min = 10, Max = 40, Compact = true, Rounding = 1 })
        v21:AddSlider("BlobKickZ", { Text = "Z Offset", Default = 0, Min = -5, Max = 5, Compact = true, Rounding = 1 })
    end

    do
        local Barrier = tbl15.Toys:AddRightGroupbox("Barrier", "circle-slash")
        local flag12 = false
        local flag13 = false

        Barrier:AddToggle("BreakBarrierT", {
            Text = "Disable House Barrier",
            Default = false,
            Tooltip = "Disables the destruction of non-house toys inside houses and vice-versa",
            Callback = function(arg)
                flag12 = arg and not flag11
                if not flag12 or flag13 then
                    return
                end
                flag13 = true

                task.spawn(function()
                    local FoodHamburger = nil
                    local v20 = nil
                    local v21 = nil
                    local flag14 = false

                    local function fn21()
                        if v21 and v20 and v20.Parent and localPlayer.Character and v20:IsDescendantOf(localPlayer.Character) then
                            tbl12.Teleport(v20, v21)
                        end

                        v21 = nil
                        v20 = nil

                        if flag14 then
                            tbl7.States.Owning = false
                            flag14 = false
                        end

                        if FoodHamburger then
                            tbl7.ToyAuraReserved[FoodHamburger] = nil
                            tbl12.DestroyToy(FoodHamburger)
                            FoodHamburger = nil
                        end
                    end

                    local ok, result = pcall(function()
                        if tbl12.IsBarrierBroken() then
                            if flag12 then
                                fn18("Barrier is already broken!")

                                if toggles.DeleteBarriers then
                                    toggles.DeleteBarriers:SetValue(true)
                                end
                            end

                            return
                        end

                        while true do
                            if flag12 and task.wait() then
                                local v22, v23, v24 = tbl12.Char()

                                if not (v23 and v24 and v24.Health > 0) or tbl7.States.Owning then
                                    continue
                                else
                                    local function fn22()
                                        return flag12 and localPlayer.Character == v22 and v23.Parent and v24.Health > 0
                                    end

                                    FoodHamburger = tbl12.SpawnToy("FoodHamburger", nil, 4, true)

                                    if not FoodHamburger then
                                        continue
                                    else
                                        local holdPart = FoodHamburger:WaitForChild("HoldPart", 0.35)
                                        local holdItemRemoteFunction = holdPart and holdPart:WaitForChild("HoldItemRemoteFunction", 0.35)
                                        local rigidConstraint = holdItemRemoteFunction and holdPart:WaitForChild("RigidConstraint", 0.35)

                                        if not (fn22() and holdItemRemoteFunction and rigidConstraint) then
                                            fn21()
                                            continue
                                        else
                                            while fn22() and tbl7.States.Owning do
                                                task.wait()
                                            end

                                            if not fn22() then
                                                fn21()
                                                break
                                            else
                                                local cFrame2 = v23.CFrame
                                                v20 = v23
                                                v21 = cFrame2
                                                flag14 = true
                                                tbl7.States.Owning = true
                                                tbl12.Teleport(v23, workspace.Waypoints.BlueHouse)
                                                local now2 = os.clock()

                                                while true do
                                                    task.wait()
                                                    if not (not fn22() or localPlayer.InPlot.Value or os.clock() - now2 > 0.7) then
                                                        continue
                                                    end
                                                    break
                                                end

                                                if not fn22() or not localPlayer.InPlot.Value then
                                                    fn21()
                                                    continue
                                                else
                                                    local v25 = FoodHamburger

                                                    task.spawn(function()
                                                        if fn22() and v25.Parent and holdItemRemoteFunction.Parent then
                                                            pcall(function()
                                                                holdItemRemoteFunction:InvokeServer(v25, v22)
                                                            end)
                                                        end
                                                    end)

                                                    local now3 = os.clock()

                                                    while true do
                                                        task.wait()
                                                        if not (not fn22() or not rigidConstraint.Parent or rigidConstraint.Attachment1 or os.clock() - now3 > 0.7) then
                                                            continue
                                                        end
                                                        break
                                                    end

                                                    if not fn22() or not rigidConstraint.Parent or not rigidConstraint.Attachment1 then
                                                        fn21()
                                                        continue
                                                    else
                                                        tbl12.DestroyToy(FoodHamburger)
                                                        tbl7.ToyAuraReserved[FoodHamburger] = nil
                                                        FoodHamburger = nil
                                                        task.wait(0.5)
                                                        fn21()

                                                        if not fn22() then
                                                            break
                                                        else
                                                            task.wait(1)

                                                            if flag12 and tbl12.IsBarrierBroken() then
                                                                if flag12 then
                                                                    fn18("Barrier has been broken!")

                                                                    if toggles.DeleteBarriers then
                                                                        toggles.DeleteBarriers:SetValue(true)
                                                                    end
                                                                end

                                                                break
                                                            else
                                                                continue
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end

                            break
                        end
                    end)

                    fn21()
                    flag13 = false

                    if not ok then
                    end
                end)
            end,
        })

        Barrier:AddLabel("BarrierStatus", { Text = "Current barrier status: Active" })
    end

    do
        local Effects = tbl15.Toys:AddRightGroupbox("Effects", "flask-conical")
        tbl12.CreatePlayerDropdown(Effects, "Toy Effects", tbl7.SelectedPlayersEffect)
        Effects:AddDivider("Method")

        Effects:AddDropdown("MethodSettingsTEf", {
            Values = { "Oven", "Microwave", "Campfire", "Banana", "Delete Limbs", "Fling" },
            Multi = true,
            AllowNull = true,
            Text = "Effects",
            Callback = function(toyEffects)
                tbl7.ToyEffects = toyEffects

                if not toyEffects.Fling then
                    tbl12.ClearFling()
                end
            end,
        })

        tbl12.CreateLoopToggle(Effects, "LoopApplyMethodEFSel", "LoopApplyMethodEF", false, false, tbl7.SelectedPlayersEffect, tbl12.ProcessToyEffects)
        tbl12.CreateLoopToggle(Effects, "LoopApplyMethodEFServ", "LoopApplyMethodEFServer", true, false, tbl7.SelectedPlayersEffect, tbl12.ProcessToyEffects)
        tbl12.CreateApplyButton(Effects, false, false, tbl7.SelectedPlayersEffect, tbl12.ProcessToyEffects)
        tbl12.CreateApplyButton(Effects, true, false, tbl7.SelectedPlayersEffect, tbl12.ProcessToyEffects)
        local v20 = Effects:AddDependencyBox()
        v20:SetupDependencies({ { options.MethodSettingsTEf, "Delete Limbs" } })
        v20:AddDivider("Delete Limb Settings")

        v20:AddDropdown("BLTEDropdown", {
            Values = { "Legs", "Arms", "All" },
            Default = 3,
            Multi = false,
            Searchable = true,
            Text = "Limbs to delete",
            Tooltip = "What limbs will you delete in the delete limbs toy effect",
            Callback = function(targetedLimbTE)
                tbl9.TargetedLimbTE = targetedLimbTE
            end,
        })

        local v21 = Effects:AddDependencyBox()
        v21:SetupDependencies({ { options.MethodSettingsTEf, "Fling" } })
        v21:AddDivider("Fling Settings")

        v21:AddDropdown("FlingMethod", {
            Values = { "PalletLightBrown", "YouDecoy", "GlassBoxGray", "TableWoodTwoLegs", "TableWoodFourLegsBrown", "TableSmallLabTable", "NormalShelves", "" },
            Default = "PalletLightBrown",
            Multi = false,
            Text = "Fling Method",
            Callback = function(method)
                if tbl7.FlingState.Method ~= method then
                    tbl12.ClearFling()
                end

                tbl7.FlingState.Method = method
            end,
        })
    end

    do
        local v20 = tbl15.Toys:AddLeftGroupbox("Toys Aura", "tornado")
        local toysAuraSettings = tbl7.ToysAuraSettings

        local function fn21(arg, arg2, arg3)
            v20:AddToggle(arg, {
                Text = arg2,
                Default = toysAuraSettings[arg3],
                Callback = function(arg4)
                    toysAuraSettings[arg3] = arg4

                    if arg3 == "Enabled" then
                        tbl12.SetToysAuraConnection(arg4)
                        tbl12.WakeRuntimeGate("ToyAuraEffects")
                    end
                end,
            })
        end

        local function fn22(arg, arg2, arg3, min, max, rounding, arg4)
            local v21 = v20
            local addSlider = v21.AddSlider
            local tbl16 = { Text = arg2 }
            local v22

            if arg4 then
                v22 = toysAuraSettings[arg3][arg4]
            else
                v22 = toysAuraSettings[arg3]
            end

            tbl16.Default = v22
            tbl16.Min = min
            tbl16.Max = max
            tbl16.Compact = true
            tbl16.Rounding = rounding

            tbl16.Callback = function(arg5)
                if not arg4 then
                    toysAuraSettings[arg3] = arg5
                    return
                end
                local v23 = toysAuraSettings[arg3]
                local x

                if arg4 == "X" then
                    x = arg5
                else
                    x = v23.X
                end

                local y

                if arg4 == "Y" then
                    y = arg5
                else
                    y = v23.Y
                end

                if arg4 ~= "Z" then
                    arg5 = v23.Z
                end

                local v24 = toysAuraSettings
                local v25 = arg3
                local cframe

                if arg3 == "Offset" then
                    cframe = CFrame.new(x, y, arg5)
                else
                    cframe = Vector3.new(x, y, arg5)
                end

                v24[v25] = cframe
            end

            addSlider(v21, arg, tbl16)
        end

        fn21("ToggleToysAura", "Enabled", "Enabled")

        v20:AddDropdown("ShapesDropdown", {
            Values = tbl13.ShapeNames,
            Default = table.find(tbl13.ShapeNames, toysAuraSettings.Shape) or 1,
            Multi = false,
            Searchable = true,
            Text = "Shape",
            Callback = function(shape)
                toysAuraSettings.Shape = shape
            end,
        })

        v20:AddDivider("Grabbing")

        v20:AddDropdown("GrabTypeDropdown", {
            Values = { "Aura", "Grab", "None" },
            Default = table.find({ "Aura", "Grab", "None" }, toysAuraSettings.OwnType) or 1,
            Multi = false,
            Searchable = true,
            Text = "Grab Type",
            Callback = function(ownType)
                toysAuraSettings.OwnType = ownType
                tbl12.WakeRuntimeGate("ToyAuraEffects")
            end,
        })

        local ToysAuraLimitEnabled = v20:AddToggle("ToysAuraLimitEnabled", {
            Text = "Limit Toys",
            Default = toysAuraSettings.LimitEnabled,
            Callback = function(limitEnabled)
                toysAuraSettings.LimitEnabled = limitEnabled
                tbl13.TrimModels()
            end,
        })

        local v21 = v20:AddDependencyBox()
        v21:SetupDependencies({ { ToysAuraLimitEnabled, true } })

        v21:AddSlider("ToysAuraLimit", {
            Text = "Toys Limit",
            Default = toysAuraSettings.Limit,
            Min = 1,
            Max = 100,
            Rounding = 0,
            Compact = true,
            Callback = function(limit)
                toysAuraSettings.Limit = limit
                tbl13.TrimModels()
            end,
        })

        v20:AddToggle("ToysAuraOwnInventory", {
            Text = "Only Your Inventory",
            Default = toysAuraSettings.OwnInventoryOnly,
            Callback = function(ownInventoryOnly)
                toysAuraSettings.OwnInventoryOnly = ownInventoryOnly

                if ownInventoryOnly then
                    for i = #toysAuraSettings.Models, 1, -1 do
                        local v22 = toysAuraSettings.Models[i]

                        if v22 and not v22:IsDescendantOf(v17) then
                            tbl13.RemoveModel(v22, true)
                        end
                    end
                end
            end,
        })

        v20:AddButton({
            Text = "Grab All Toys",
            Func = function()
                task.spawn(function()
                    local v22 = pairs
                    local tbl16

                    if toysAuraSettings.OwnInventoryOnly then
                        tbl16 = { v17 }
                    else
                        tbl16 = tbl7.Inventories
                    end

                    for _, v23 in v22(tbl16) do
                        for _, child in pairs(v23:GetChildren()) do
                            if child:IsA("Model") and child.Name ~= "ShurikenRSC" then
                                tbl13.AddModel(child, true, 0.25)
                            end
                        end

                        task.wait()
                    end
                end)
            end,
        })

        v20:AddButton({
            Text = "Release Toys",
            Func = function()
                tbl13.ClearModels(true)
            end,
        })

        fn21("ToysAuraFaceCenter", "Face Center", "FaceCenter")
        v20:AddDivider("Shape Movement")
        fn21("AutoMoveTA", "Auto Move", "AutoMove")
        fn22("AutoMoveSp", "Move Speed", "MoveSpeed", 0.1, 25, 1)
        fn21("AutoRotateTA", "Auto Rotate", "AutoRotate")
        fn22("AutoRotateSp", "Rotate Speed", "RotationSpeed", 0.1, 20, 1)
        fn21("ToysAuraBob", "Bob", "Bob")
        fn22("ToysAuraBobHeight", "Bob Height", "BobHeight", 0, 50, 1)
        fn22("ToysAuraBobSpeed", "Bob Speed", "BobSpeed", 0.1, 12, 1)
        v20:AddDivider("Shape Size")
        fn22("ToysAuraRadius", "Radius", "Radius", 5, 200, 0)
        fn22("ToysAuraHeight", "Height", "Height", 0, 200, 0)
        fn22("ToysAuraSpread", "Spread", "Spacing", 0.25, 3, 2)
        fn22("ToysAuraRows", "Rows", "Rows", 1, 20, 0)
        fn22("ToysAuraRotations", "Turns", "Rotations", 0, 12, 1)
        v20:AddDivider("Position")

        v20:AddDropdown("PositionTypeDropdown", {
            Values = { "You", "Players", "Custom Pos" },
            Default = table.find({ "You", "Players", "Custom Pos" }, toysAuraSettings.PosType) or 1,
            Multi = false,
            Searchable = true,
            Text = "Position Type",
            Callback = function(posType)
                toysAuraSettings.PosType = posType
            end,
        })

        local v22 = v20:AddDependencyBox()
        v22:SetupDependencies({ { options.PositionTypeDropdown, "Players" } })

        tbl12.CreatePlayerDropdown(v22, "TAPDD", tbl7.SelectedToysAuraPlayers, false, false, function(selectedTAPlayer)
            tbl9.SelectedTAPlayer = selectedTAPlayer
        end)

        v20:AddButton({
            Text = "Set Custom Position",
            Func = function()
                local v23
                v23, v23 = tbl12.Char()

                if v23 then
                    toysAuraSettings.CustomPos = CFrame.new(v23.Position)
                end
            end,
        })

        v20:AddDivider("Offset")
        fn22("ToysAuraXO", "X Offset", "Offset", -100, 100, 0, "X")
        fn22("ToysAuraYO", "Y Offset", "Offset", -100, 100, 0, "Y")
        fn22("ToysAuraZO", "Z Offset", "Offset", -100, 100, 0, "Z")
        v20:AddDivider("Rotation")
        fn22("ToysAuraXR", "X Rotation", "Rotation", -180, 180, 0, "X")
        fn22("ToysAuraYR", "Y Rotation", "Rotation", -180, 180, 0, "Y")
        fn22("ToysAuraZR", "Z Rotation", "Rotation", -180, 180, 0, "Z")
    end

    do
        local Explosions = tbl15.Toys:AddRightGroupbox("Explosions", "bomb")
        tbl12.CreatePlayerDropdown(Explosions, "Explosions", tbl7.SelectedPlayersExp)
        Explosions:AddDivider()

        Explosions:AddDropdown("ExplosionType", {
            Values = { "BombMissile", "BombDarkMatter", "BombBalloon", "BallSnowball", "FireworkMissile" },
            Default = nil,
            ExcludeLocalPlayer = true,
            Multi = false,
            AllowNull = true,
            Searchable = true,
            Text = "Explosion Type",
            Callback = function(explosionMethod)
                tbl9.ExplosionMethod = explosionMethod
            end,
        })

        Explosions:AddSlider("missilesToFire", {
            Text = "How much to fire at once?",
            Default = 1,
            Min = 1,
            Max = 17,
            Rounding = 0,
            Callback = function(missilesToFire)
                tbl9.MissilesToFire = missilesToFire
            end,
        })

        Explosions:AddLabel("Only go above 8 if you have \"Raised Toys Limit\" gamepass!", true)
        Explosions:AddDivider()

        Explosions:AddToggle("AutoExpTarget", {
            Text = "Auto Explode Target",
            Default = false,
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AutoExplodeTarget", arg)
                tbl12.WakeRuntimeGate("AutoExplodeLoop")
            end,
        })

        Explosions:AddToggle("AutoExpServer", {
            Text = "Loop Apply to Server",
            Default = false,
            Tooltip = "Keeps exploding all players in the server",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AutoExplodeServer", arg)
                tbl12.WakeRuntimeGate("AutoExplodeLoop")
            end,
        })
    end

    do
        local anchorSettings = tbl7.AnchorSettings
        local v20 = tbl15.Toys:AddLeftGroupbox("Anchor System", "anchor")

        v20:AddLabel("Fill Color"):AddColorPicker("AnchorFill", {
            Default = anchorSettings.FillColor,
            Title = "Fill Color",
            Callback = function(fillColor)
                anchorSettings.FillColor = fillColor
                tbl12.UpdateAnchorColors()
            end,
        })

        v20:AddLabel("Outline Color"):AddColorPicker("AnchorOutline", {
            Default = anchorSettings.OutlineColor,
            Title = "Outline Color",
            Callback = function(outlineColor)
                anchorSettings.OutlineColor = outlineColor
                tbl12.UpdateAnchorColors()
            end,
        })

        v20:AddButton({
            Text = "Release All",
            Func = function()
                tbl12.ClearAnchors()
            end,
        })
    end

    do
        local v20 = tbl15.Toys:AddLeftGroupbox("Object Groups", "group")
        local flag12 = false

        local function fn21(arg, arg2)
            local v21 = tbl7.ObjectGroups[tbl9.ObjectGroup]
            if flag12 or flag11 or not v21 then
                return
            end
            v21[arg] = arg2
            tbl12.UpdateObjectGroup(v21)
        end

        local function fn22()
            local v21 = tbl7.ObjectGroups[tbl9.ObjectGroup]
            flag12 = true

            for k, v22 in pairs({ GroupNoclip = "Noclip", GroupHighlight = "Highlight" }) do
                if toggles[k] then
                    toggles[k]:SetDisabled(not v21)
                    local v23 = toggles[k]
                    local setValue = v23.SetValue
                    local flag13

                    if v21 then
                        flag13 = v21[v22]
                    else
                        flag13 = false
                    end

                    setValue(v23, flag13)
                end
            end

            if options.GroupFill then
                local groupFill = options.GroupFill
                local setValue = groupFill.SetValue
                local fillColor

                if v21 then
                    fillColor = v21.FillColor
                else
                    fillColor = tbl7.AnchorSettings.FillColor
                end

                setValue(groupFill, fillColor)
            end

            if options.GroupOutline then
                local groupOutline = options.GroupOutline
                local setValue = groupOutline.SetValue
                local outlineColor

                if v21 then
                    outlineColor = v21.OutlineColor
                else
                    outlineColor = tbl7.AnchorSettings.OutlineColor
                end

                setValue(groupOutline, outlineColor)
            end

            flag12 = false
        end

        v20:AddDropdown("ObjectGroup", {
            Text = "Group",
            Values = {},
            Multi = false,
            AllowNull = true,
            Callback = function(objectGroup)
                tbl9.ObjectGroup = objectGroup
                local v21 = tbl7.ObjectGroups[objectGroup]
                local objects = 0

                if v21 then
                    for k in pairs(v21.Members) do
                        objects += 1
                    end
                end

                if tbl9.ObjectGroupLabel then
                    tbl9.ObjectGroupLabel:SetText("Objects: " .. objects)
                end

                fn22()
            end,
        })

        tbl9.ObjectGroupLabel = v20:AddLabel("Objects: 0", true)
        v20:AddButton({ Text = "Create Group", Func = tbl12.CreateObjectGroup })

        v20:AddToggle("GroupNoclip", {
            Text = "Noclip Toys",
            Default = false,
            Callback = function(arg)
                fn21("Noclip", arg)
            end,
        })

        v20:AddToggle("GroupHighlight", {
            Text = "Highlight Group",
            Default = false,
            Callback = function(arg)
                fn21("Highlight", arg)
            end,
        }):AddColorPicker("GroupFill", {
            Title = "Fill Color",
            Default = tbl7.AnchorSettings.FillColor,
            Callback = function(arg)
                fn21("FillColor", arg)
            end,
        }):AddColorPicker("GroupOutline", {
            Title = "Outline Color",
            Default = tbl7.AnchorSettings.OutlineColor,
            Callback = function(arg)
                fn21("OutlineColor", arg)
            end,
        })

        fn22()
        v20:AddDivider()
        v20:AddButton({ Text = "Add Object", Func = tbl12.AddObjectToGroup })

        v20:AddButton({
            Text = "Remove Object",
            Func = function()
                local v21 = tbl12.GetObjectTarget()

                if v21 then
                    tbl12.RemoveObjectFromGroup(v21)
                end
            end,
        })

        v20:AddDivider()

        v20:AddButton({
            Text = "Anchor / Release Group",
            Func = function()
                local v21 = tbl7.ObjectGroups[tbl9.ObjectGroup]

                if v21 and v21.Leader then
                    tbl12.SetAnchored(v21.Leader.Target, not v21.Anchored)
                end
            end,
        })

        v20:AddButton({
            Text = "Delete Group",
            Func = function()
                tbl12.DeleteObjectGroup(tbl9.ObjectGroup)
            end,
        })
    end

    do
        local Experimental = tbl15.Toys:AddRightGroupbox("Experimental", "flask-conical")
        Experimental:AddDivider("Anchored Parts")
        local n36 = 1
        local enabled = false
        local n37 = 0
        local obj = setmetatable({}, { __mode = "k" })
        local brokenPartHighlight = tbl7.BrokenPartHighlight

        Experimental:AddToggle("BreakPartAffectsYou", {
            Text = "Affects you",
            Default = false,
            Callback = function(enabled2)
                enabled = enabled2

                for k in obj, nil, nil do
                    if k.Parent then
                        k.Enabled = enabled2
                    else
                        obj[k] = nil
                    end
                end
            end,
        })

        local HighlightBrokenParts = Experimental:AddToggle("HighlightBrokenParts", {
            Text = "Highlight Broken Parts",
            Default = false,
            Callback = tbl12.SetBrokenPartHighlights,
        })

        HighlightBrokenParts:AddColorPicker("BrokenPartFill", {
            Default = brokenPartHighlight.FillColor,
            Transparency = brokenPartHighlight.FillTransparency,
            Title = "Fill Color",
            Callback = function(fillColor)
                local brokenPartFill = options.BrokenPartFill
                brokenPartHighlight.FillColor = fillColor
                brokenPartHighlight.FillTransparency = brokenPartFill and brokenPartFill.Transparency or brokenPartHighlight.FillTransparency
                tbl12.SetBrokenPartHighlights(tbl8.HighlightBrokenParts)
            end,
        })

        HighlightBrokenParts:AddColorPicker("BrokenPartOutline", {
            Default = brokenPartHighlight.OutlineColor,
            Transparency = brokenPartHighlight.OutlineTransparency,
            Title = "Outline Color",
            Callback = function(outlineColor)
                local brokenPartOutline = options.BrokenPartOutline
                brokenPartHighlight.OutlineColor = outlineColor
                brokenPartHighlight.OutlineTransparency = brokenPartOutline and brokenPartOutline.Transparency or brokenPartHighlight.OutlineTransparency
                tbl12.SetBrokenPartHighlights(tbl8.HighlightBrokenParts)
            end,
        })

        local function fn21(arg)
            local v20 = arg or tbl12.GetTarget()
            if not v20 or not v20:IsA("BasePart") then
                return
            end
            local cframe

            if n36 == 1 then
                cframe = CFrame.new(1e15, 1e15, 1e15)
            else
                cframe = CFrame.new(0, -2.3e9, 0)
            end

            local NinjaShuriken = tbl12.SpawnToy("NinjaShuriken")
            local stickyPart = NinjaShuriken and NinjaShuriken:WaitForChild("StickyPart", 0.5)
            local stickyWeld = stickyPart and stickyPart:WaitForChild("StickyWeld", 0.5)
            if not stickyWeld then
                return tbl12.DestroyToy(NinjaShuriken)
            end

            if not tbl12.SNO(stickyPart) then
                return tbl12.DestroyToy(NinjaShuriken)
            end
            tbl12.TrackBrokenPart(v20, stickyWeld)
            n37 += 1
            local str5 = "BreakPartAffectsYou" .. n37

            tbl12.SetRuntimeConnection(str5, stickyWeld:GetPropertyChangedSignal("Enabled"), true, function()
                if stickyWeld.Enabled ~= enabled then
                    stickyWeld.Enabled = enabled
                end
            end)

            tbl12.SetRuntimeConnection(str5 .. "Cleanup", stickyWeld.Destroying, true, function()
                obj[stickyWeld] = nil
                tbl12.UntrackBrokenPart(v20, stickyWeld)
                tbl12.SetRuntimeConnection(str5, nil, false)
                tbl12.SetRuntimeConnection(str5 .. "Cleanup", nil, false)
            end)

            local v21 = enabled
            obj[stickyWeld] = true
            stickyWeld.Enabled = v21
            tbl11.StickyPartEvent:FireServer(stickyPart, v20, cframe)
        end

        local v20 = nil

        Experimental:AddButton({
            Text = "Create Button",
            Func = function()
                v20 = lib:AddDraggableButton("Break Part", function()
                    fn21()
                end)
            end,
        }):AddButton({
            Text = "Remove Button",
            Func = function()
                if v20 and v20.Button then
                    v20:Destroy()
                end
            end,
        })

        Experimental:AddButton({
            Text = "Break Spawn",
            Func = function()
                local v21 = nil

                for _, v22 in map.BaseGround:GetChildren() do
                    if v22:IsA("BasePart") then
                        if (v22.Position - Vector3.new(107.5, -101.35, 43.375)).Magnitude <= 0.1 then
                            v21 = v22
                            break
                        else
                            v21 = nil
                        end
                    else
                        v21 = nil
                    end
                end

                if v21 then
                    fn21(v21)
                end
            end,
        })

        Experimental:AddDropdown("BreakMethod", {
            Values = { "Non-collidable part", "Kickable part" },
            Default = 1,
            Multi = false,
            Searchable = true,
            Text = "Break Method",
            Callback = function(arg)
                local n38

                if arg == "Non-collidable part" then
                    n38 = 1
                else
                    n38 = 2
                end

                n36 = n38
            end,
        })

        Experimental:AddLabel("Fix part: delete the shuriken that was spawned from your inventory!", true)
        Experimental:AddDivider("Flying Parts")

        Experimental:AddDropdown("WhichToBreak", {
            Values = {
                "InnerUFO",
                "OuterUFO",
                "CaveCart",
                "Train",
                "Flying Rock 1",
                "Flying Rock 2",
                "Flying Rock 3",
                "Flying Rock 4",
            },
            Default = nil,
            Multi = false,
            AllowNull = true,
            Searchable = true,
            Text = "Which to Break",
        })

        Experimental:AddButton({
            Text = "Break",
            Func = function()
                local value = options.WhichToBreak.Value
                local v21 = tbl7.BreakParts[value]

                if v21 then
                    local v22 = v21()

                    if v22 then
                        for _, child in pairs(v22:GetChildren()) do
                            if child:IsA("BasePart") then
                                tbl12.BlackHole(child.AssemblyRootPart)
                                break
                            end
                        end

                        if v22.Parent:FindFirstChild("FollowThisPart") then
                            v22.Parent:FindFirstChild("FollowThisPart").AlignPosition.Enabled = false
                            v22.Parent:FindFirstChild("FollowThisPart").AlignOrientation.Enabled = false
                        end
                    else
                    end
                else
                end
            end,
        })

        Experimental:AddDivider("Misc")
        Experimental:AddButton({ Text = "Destroy Train", Func = tbl12.DestroyTrain })

        Experimental:AddButton({
            Text = "Make Tsunami",
            Func = function()
                local cframe = CFrame.new
                tbl12.BlackHole(workspace.Map.AlwaysHereTweenedObjects.Ocean.Object.ObjectModel:GetChildren()[22], cframe(4294967296, 2147483648, 2147483648))
            end,
        })
    end

    do
        local Misc = tbl15.Toys:AddLeftGroupbox("Misc", "funnel")

        Misc:AddDropdown("CoconutFormsDropdown", {
            Values = tbl7.CoconutForms.Names,
            Multi = true,
            AllowNull = true,
            Text = "Forms",
            Callback = function(selected)
                local coconutForms = tbl7.CoconutForms

                for i = #coconutForms.Order, 1, -1 do
                    if not selected[coconutForms.Order[i]] then
                        table.remove(coconutForms.Order, i)
                    end
                end

                for _, v20 in coconutForms.Names, nil, nil do
                    if selected[v20] and not table.find(coconutForms.Order, v20) then
                        coconutForms.Order[#coconutForms.Order + 1] = v20
                    end
                end

                coconutForms.Selected = selected
                tbl12.RefreshCoconutForms()
            end,
        })

        Misc:AddToggle("CoconutFormsToggle", { Text = "Coconut Forms", Callback = tbl12.SetCoconutForms })

        Misc:AddSlider("CoconutFormsTransparency", {
            Text = "Transparency",
            Default = tbl7.CoconutForms.Transparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
            Compact = true,
            Callback = tbl12.SetCoconutTransparency,
        })

        local v20 = Misc:AddDependencyBox()
        v20:SetupDependencies({ { options.CoconutFormsDropdown, "Penis" } })

        v20:AddSlider("CoconutShaftLength", {
            Text = "Penis Shaft Length",
            Default = tbl7.CoconutForms.ShaftLength,
            Min = 2,
            Max = 11,
            Rounding = 0,
            Compact = true,
            Callback = tbl12.SetCoconutShaftLength,
        })

        v20:AddSlider("CoconutShaftSpacing", {
            Text = "Penis Shaft Spacing",
            Default = tbl7.CoconutForms.ShaftSpacing,
            Min = 0.9,
            Max = 3,
            Rounding = 2,
            Compact = true,
            Callback = function(shaftSpacing)
                tbl7.CoconutForms.ShaftSpacing = shaftSpacing
                tbl12.RefreshCoconutForms()
            end,
        })

        local v21 = Misc:AddDependencyBox()
        v21:SetupDependencies({ { options.CoconutFormsDropdown, "Wings" } })

        v21:AddSlider("CoconutWingsSpacing", {
            Text = "Wings Spacing",
            Default = tbl7.CoconutForms.WingSpacing,
            Min = 0.9,
            Max = 3,
            Rounding = 2,
            Compact = true,
            Callback = function(wingSpacing)
                tbl7.CoconutForms.WingSpacing = wingSpacing
            end,
        })

        local v22 = Misc:AddDependencyBox()
        v22:SetupDependencies({ { options.CoconutFormsDropdown, "Cape" } })

        v22:AddDropdown("CoconutCapeMode", {
            Text = "Cape Layout",
            Values = { "2x3", "4x3" },
            Default = tbl7.CoconutForms.CapeMode,
            Multi = false,
            Callback = function(capeMode)
                tbl7.CoconutForms.CapeMode = capeMode
                tbl12.RefreshCoconutForms()
            end,
        })

        local v23 = Misc:AddDependencyBox()
        v23:SetupDependencies({ { options.CoconutFormsDropdown, "67" } })

        v23:AddSlider("Coconut67Spacing", {
            Text = "67 Spacing",
            Default = tbl7.CoconutForms.Spacing67,
            Min = 0,
            Max = 3,
            Rounding = 2,
            Compact = true,
            Callback = function(spacing67)
                tbl7.CoconutForms.Spacing67 = spacing67
                tbl12.RefreshCoconutForms()
            end,
        })

        v23:AddDropdown("Coconut67Display", {
            Values = { "Show to Front", "Show to Back" },
            Default = tbl7.CoconutForms.Display67,
            Multi = false,
            Text = "67 Direction",
            Callback = function(display67)
                tbl7.CoconutForms.Display67 = display67
                tbl12.RefreshCoconutForms()
            end,
        })

        Misc:AddLabel("CoconutFormsLimit", { Text = "0/13 coconuts used", DoesWrap = true })
        Misc:AddDivider()

        Misc:AddToggle("DestroyAllHoldables", {
            Text = "Break All Holdables",
            Callback = function(breakAllHoldables)
                tbl8.BreakAllHoldables = breakAllHoldables

                while tbl8.BreakAllHoldables do
                    if tbl12.Char() then
                        for _, v24 in tbl7.Inventories, nil, nil do
                            for _, v25 in v24:GetChildren() do
                                if v25:IsA("Model") and v25:FindFirstChild("HoldPart") then
                                    tbl12.BreakHoldable(v25)
                                end
                            end

                            task.wait()
                        end
                    end

                    task.wait()
                end
            end,
        })

        Misc:AddButton({
            Text = "Destroy All Toys",
            Func = function()
                if tbl7.States.DestroyingToys then
                    return
                end
                tbl7.States.DestroyingToys = true

                local menuToys = ReplicatedStorage:FindFirstChild("MenuToys")
                local destroyRemote = menuToys and menuToys:FindFirstChild("DestroyToy")

                if not (destroyRemote and destroyRemote:IsA("RemoteEvent")) then
                    destroyRemote = nil
                end

                local ownFolder = workspace:FindFirstChild(localPlayer.Name .. "SpawnedInToys")
                local toys = {}
                local legacy = {}
                local protectedNames = {}

                if tbl8.AntiKick == true then
                    for _, name in ipairs({
                        "NinjaShuriken",
                        "ShurikenRSC",
                        "FoodHamburger",
                        "InstrumentDrumBongos",
                        "InstrumentBrassTrumpet",
                        "InstrumentBrassBugle",
                        "InstrumentVoiceMicrophone",
                        "InstrumentWoodwindOcarina",
                        "InstrumentGuitarUkulele",
                        "InstrumentGuitarLyre",
                        "InstrumentGuitarBanjo",
                        "InstrumentGuitarAcoustic",
                        "CupMugBrown",
                        "CupMugWhite",
                        "FoodBanana",
                        "FoodBread",
                        "FoodBroccoli",
                        "FoodCakePink",
                        "FoodCoconut",
                        "FoodDippyEgg",
                        "FoodDonut",
                        "FoodFrenchFries",
                        "FoodHotdog",
                        "FoodMayonnaise",
                        "FoodMeatStick",
                        "FoodMushroomPoison",
                        "FoodPizzaCheese",
                        "FoodPizzaPepperoni",
                        "FoodSodaCan",
                        "PoopPile",
                        "PoopPileSparkle",
                    }) do
                        protectedNames[name] = true
                    end
                end

                if tbl8.AntiGrab == true then
                    for _, name in ipairs({ "CreatureBlobman", "TractorGreen", "Train", "SantaSleigh" }) do
                        protectedNames[name] = true
                    end
                end

                local hasProtection = next(protectedNames) ~= nil
                local protectedPrefixes = tbl8.AntiGrab == true and { "Tractor", "Train", "Sleigh", "SantaSleigh" } or {}

                local function isProtectedName(name)
                    if protectedNames[name] then
                        return true
                    end

                    for _, prefix in ipairs(protectedPrefixes) do
                        if string.sub(name, 1, #prefix) == prefix then
                            return true
                        end
                    end

                    return false
                end

                local function isProtected(object)
                    if not hasProtection then
                        return false
                    end

                    local current = object

                    while current and current ~= ownFolder and current ~= workspace do
                        if isProtectedName(current.Name) then
                            return true
                        end

                        current = current.Parent
                    end

                    return false
                end

                if ownFolder then
                    for _, object in ipairs(ownFolder:GetDescendants()) do
                        if object:IsA("Model") and not isProtected(object) then
                            toys[#toys + 1] = object
                        end
                    end
                end

                local _, ownPlotFolder = tbl12.GetInventory(localPlayer)
                if ownPlotFolder then
                    for _, child in pairs(ownPlotFolder:GetChildren()) do
                        if child:IsA("Model") and not isProtected(child) then
                            legacy[#legacy + 1] = child
                        end
                    end
                end

                local total = #toys + #legacy

                local v24 = lib:Notify({
                    Title = "Eternium",
                    Description = "Destroyed 0/" .. total .. " toys",
                    Persist = true,
                    SoundId = n34,
                    BigIcon = "rbxassetid://79685990879972",
                    Volume = n35,
                    IconColor = Color3.new(1, 1, 1),
                })

                local done = 0

                for _, toy in ipairs(toys) do
                    if toy.Parent then
                        pcall(function()
                            if destroyRemote then
                                destroyRemote:FireServer(toy)
                            else
                                toy:Destroy()
                            end
                        end)
                    end

                    done += 1
                    v24:ChangeDescription("Destroyed " .. done .. "/" .. total .. " toys")
                end

                for _, toy in ipairs(legacy) do
                    tbl12.DestroyObject(toy)
                    done += 1
                    v24:ChangeDescription("Destroyed " .. done .. "/" .. total .. " toys")
                end

                while tbl9.DestroyThread and not flag11 do
                    RunService.Heartbeat:Wait()
                end

                tbl7.States.DestroyingToys = false

                task.delay(0.25, function()
                    v24:Destroy()
                end)
            end,
        })
    end

    do
        local espConfig = tbl7.ESPConfig

        local function fn21(arg, arg2, arg3)
            espConfig[arg][arg2] = arg3
            tbl12.UpdateESP(arg)
        end

        local esp = tbl15.Visual:AddLeftTabbox("ESP")
        local Toggles = esp:AddTab("Toggles", "toggle-right")

        Toggles:AddToggle("PlrESPT", {
            Text = "Player ESP",
            Default = false,
            Callback = function(playerESP)
                tbl8.PlayerESP = playerESP
                tbl12.UpdateESP("Player")

                if playerESP then
                    tbl12.RefreshESP("Player")
                end
            end,
        })

        toggles.PlrESPT:AddColorPicker("HighlightFill", {
            Default = espConfig.Player.FillColor,
            Title = "Fill Color",
            Callback = function(arg)
                fn21("Player", "FillColor", arg)
            end,
        })

        toggles.PlrESPT:AddColorPicker("HighlightOutline", {
            Default = espConfig.Player.OutlineColor,
            Title = "Outline Color",
            Callback = function(arg)
                fn21("Player", "OutlineColor", arg)
            end,
        })

        toggles.PlrESPT:AddColorPicker("NameEspFill", {
            Default = espConfig.Player.NameColor,
            Title = "Name Color",
            Callback = function(arg)
                fn21("Player", "NameColor", arg)
            end,
        })

        toggles.PlrESPT:AddColorPicker("NameOutline", {
            Default = espConfig.Player.NameOutlineColor,
            Title = "Name Outline",
            Callback = function(arg)
                fn21("Player", "NameOutlineColor", arg)
            end,
        })

        Toggles:AddToggle("PCLDESPT", {
            Text = "Server ESP [PCLD]",
            Default = false,
            Callback = function(arg)
                tbl12.SetRuntimeToggle("PCLDESP", arg)
                tbl12.WakeRuntimeGate("PCLDTracking")
                tbl12.SetSmoothPCLDConnection()
                tbl12.UpdateESP("Server")

                if arg then
                    tbl12.RefreshESP("Server")
                    task.defer(tbl12.SnapPCLDESP)
                end
            end,
        })

        toggles.PCLDESPT:AddColorPicker("PCLDFill", {
            Default = espConfig.Server.FillColor,
            Title = "Fill Color",
            Callback = function(arg)
                fn21("Server", "FillColor", arg)
            end,
        })

        toggles.PCLDESPT:AddColorPicker("PCLDOutline", {
            Default = espConfig.Server.OutlineColor,
            Title = "Outline Color",
            Callback = function(arg)
                fn21("Server", "OutlineColor", arg)
            end,
        })

        toggles.PCLDESPT:AddColorPicker("PCLDNameEspFill", {
            Default = espConfig.Server.NameColor,
            Title = "Name Color",
            Callback = function(arg)
                fn21("Server", "NameColor", arg)
            end,
        })

        toggles.PCLDESPT:AddColorPicker("PCLDNameOutline", {
            Default = espConfig.Server.NameOutlineColor,
            Title = "Name Outline",
            Callback = function(arg)
                fn21("Server", "NameOutlineColor", arg)
            end,
        })

        Toggles:AddToggle("StickyESPT", {
            Text = "Sticky ESP",
            Default = false,
            Callback = function(stickyESP)
                tbl8.StickyESP = stickyESP
                tbl12.UpdateESP("Sticky")

                if stickyESP then
                    tbl12.RefreshESP("Sticky")
                end
            end,
        })

        toggles.StickyESPT:AddColorPicker("StickyFill", {
            Default = espConfig.Sticky.FillColor,
            Title = "Fill Color",
            Callback = function(arg)
                fn21("Sticky", "FillColor", arg)
            end,
        })

        toggles.StickyESPT:AddColorPicker("StickyOutline", {
            Default = espConfig.Sticky.OutlineColor,
            Title = "Outline Color",
            Callback = function(arg)
                fn21("Sticky", "OutlineColor", arg)
            end,
        })

        Toggles:AddToggle("BlackholeESPT", {
            Text = "Blackhole ESP",
            Default = false,
            Callback = function(blackholeESP)
                tbl8.BlackholeESP = blackholeESP
                tbl12.UpdateESP("Blackhole")
            end,
        })

        toggles.BlackholeESPT:AddColorPicker("BlackholeFill", {
            Default = espConfig.Blackhole.FillColor,
            Title = "Fill Color",
            Callback = function(arg)
                fn21("Blackhole", "FillColor", arg)
            end,
        })

        toggles.BlackholeESPT:AddColorPicker("BlackholeOutline", {
            Default = espConfig.Blackhole.OutlineColor,
            Title = "Outline Color",
            Callback = function(arg)
                fn21("Blackhole", "OutlineColor", arg)
            end,
        })

        toggles.BlackholeESPT:AddColorPicker("BlackholeNameFill", {
            Default = espConfig.Blackhole.NameColor,
            Title = "Name Color",
            Callback = function(arg)
                fn21("Blackhole", "NameColor", arg)
            end,
        })

        toggles.BlackholeESPT:AddColorPicker("BlackholeNameOutline", {
