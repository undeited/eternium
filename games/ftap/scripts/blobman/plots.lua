            local processPlayer = arg5 or tbl12.ProcessPlayer
            local flag12 = processPlayer == tbl12.ProcessPlayer

            arg:AddButton({
                Text = "Apply Method " .. str5,
                Func = function()
                    task.spawn(function()
                        if arg3 and tbl9.BlobMethod == "Kick" then
                            tbl14.KickTargets(tbl12.GetTargets(arg2, arg4), arg2)
                            return
                        end

                        if arg3 and arg2 and tbl9.BlobMethod == "Grab" then
                            if next(tbl14.GrabServerHeld) then
                                tbl14.ClearGrabServer()
                            else
                                tbl14.GrabServer(function()
                                    return not flag11
                                end)
                            end
                            return
                        end

                        if flag12 and not arg3 and arg2 and tbl7.TargetMethods.Kick and tbl9.KickServerMethod == "Circle + Lag" then
                            tbl12.KickServer(false)
                        end

                        for _, v22 in ipairs(tbl12.GetTargets(arg2, arg4)) do
                            processPlayer(v22, false, arg2, arg3)
                        end
                    end)
                end,
            })
        end

        tbl12.AddRainbowToggle = function(arg, arg2, arg3, arg4)
            local value = nil
            local n36 = 0
            local flag12 = false

            arg:AddToggle(arg2, {
                Text = arg3,
                Default = false,
                Callback = function(arg5)
                    if arg5 == flag12 then
                        return
                    end
                    flag12 = arg5
                    n36 += 1

                    if not arg5 then
                        if value and options[arg4] then
                            options[arg4]:SetValue(value)
                        end

                        value = nil
                        return
                    end

                    value = options[arg4] and options[arg4].Value
                    local v22 = n36

                    task.spawn(function()
                        while n36 == v22 and toggles[arg2] and toggles[arg2].Value do
                            if options[arg4] then
                                options[arg4]:SetValue(Color3.fromHSV(os.clock() / 5 % 1, 1, 1))
                            end

                            task.wait(0.05)
                        end
                    end)
                end,
            })
        end

        if inOwnedPlot.Value then
            local plotItems = workspace.PlotItems

            for _, child in pairs(workspace.Plots:GetChildren()) do
                for _, child2 in pairs(child.PlotSign.ThisPlotsOwners:GetChildren()) do
                    if child2:IsA("StringValue") and child2.Value == localPlayer.Name then
                        task.spawn(function()
                            local v22 = plotItems:FindFirstChild(child.Name)
                            v17 = v22
                            v20 = child2
                            table.insert(tbl7.Inventories, v22)

                            repeat
                                task.wait()
                            until not child2.Parent

                            v20 = nil
                            local v23 = table.find(tbl7.Inventories, v22)

                            if v23 then
                                table.remove(tbl7.Inventories, v23)
                            end
                        end)
                    end
                end
            end
        end

        inOwnedPlot:GetPropertyChangedSignal("Value"):Connect(function()
            if inOwnedPlot.Value then
                local plotItems = workspace.PlotItems

                for _, child in pairs(workspace.Plots:GetChildren()) do
                    for _, child2 in pairs(child.PlotSign.ThisPlotsOwners:GetChildren()) do
                        if child2:IsA("StringValue") and child2.Value == localPlayer.Name then
                            local v22 = plotItems:FindFirstChild(child.Name)
                            v17 = v22
                            v20 = child2
                            table.insert(tbl7.Inventories, v22)

                            repeat
                                task.wait()
                            until not child2.Parent

                            v20 = nil
                            local v23 = table.find(tbl7.Inventories, v22)

                            if v23 then
                                table.remove(tbl7.Inventories, v23)
                            end
                        end
                    end
                end
            else
                v17 = workspace:FindFirstChild(localPlayer.Name .. "SpawnedInToys")
            end
        end)

        task.spawn(function()
            local connection = nil

            local function fn21()
                local v22, v23, v24 = tbl12.Char()

                if connection then
                    connection:Disconnect()
                    connection = nil
                end

                if not v24 then
                    parent = nil
                    return
                end

                local function updateSeat(seatPart)
                    if seatPart and seatPart.Parent and seatPart.Parent.Name == "CreatureBlobman" then
                        parent = seatPart.Parent
                    else
                        parent = nil
                    end
                end

                connection = v24.Seated:Connect(function(active, seatPart)
                    updateSeat(active and seatPart or nil)
                end)

                updateSeat(v24.SeatPart)
            end

            fn21()

            localPlayer.CharacterAdded:Connect(function(character)
                while true do
                    task.wait()
                    local humanoid = flag11

                    if not flag11 then
                        humanoid = character:FindFirstChild("HumanoidRootPart") and character:FindFirstChild("Humanoid")
                    end

                    if not humanoid then
                        continue
                    end
                    break
                end

                if flag11 then
                    return
                end
                fn21()
            end)
        end)

        task.spawn(function()
            while task.wait(0.2) do
                if flag11 then
                    return
                end
                local v22 = tbl12.Char()

                if v22 then
                    for _, child in pairs(v22:GetChildren()) do
                        if not (child.Name == "HumanoidRootPart" or child.Name == "CamPart" or child.Name == "RagdollLimbPart" or child.Name == "TypingKeyboardMyWorld") then
                            if child:IsA("BasePart") and child.Transparency == 1 then
                                child.Transparency = 0
                            end

                            if child:IsA("Accessory") then
                                for _, child2 in pairs(child:GetChildren()) do
                                    if child2:IsA("BasePart") then
                                        child2.Transparency = 0
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)

        task.spawn(function()
            while task.wait(0.1) do
                if flag11 then
                    return
                end

                if not tbl8.AutoHouse and not tbl12.WaitForRuntimeToggle("AutoHouse") then
                    return
                end

                if v20 and tbl8.AutoHouse then
                    local timeRemainingNum = v20 and v20:WaitForChild("TimeRemainingNum", 2.5)

                    if timeRemainingNum then
                        while true do
                            task.wait(0.1)
                            if not (not timeRemainingNum.Parent or timeRemainingNum.Value < 15 or not tbl8.AutoHouse) then
                                continue
                            end
                            break
                        end

                        if not (not tbl8.AutoHouse or not timeRemainingNum.Parent) then
                            local v22, v23 = tbl12.Char()
                            local cFrame2 = v23.CFrame
