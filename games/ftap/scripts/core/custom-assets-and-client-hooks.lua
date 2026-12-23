                                        return tostring(v24)
                                    end)
                                end

                                fn18(str6, arg3 or arg)
                            end

                            fn20 = function(arg)
                                local n36 = arg or 0
                                local heartbeat2 = RunService.Heartbeat
                                local now3 = tick()

                                repeat
                                    heartbeat2:Wait()
                                until n36 <= tick() - now3

                                return true
                            end

                            tbl12.GetRuntimeGate = function(arg)
                                local v24 = tbl7.RuntimeGates[arg]
                                if v24 then
                                    return v24
                                end
                                local bindableEvent = Instance.new("BindableEvent")
                                tbl7.RuntimeGates[arg] = bindableEvent
                                return bindableEvent
                            end

                            tbl12.SetRuntimeToggle = function(arg, arg2)
                                tbl8[arg] = arg2
                                local v24 = tbl7.RuntimeGates[arg]

                                if v24 then
                                    v24:Fire()
                                end
                            end

                            tbl12.WaitForRuntimeToggle = function(arg)
                                if tbl8[arg] then
                                    return true
                                end
                                local v24 = tbl12.GetRuntimeGate(arg)

                                while true do
                                    v24.Event:Wait()
                                    if not (flag11 or tbl8[arg]) then
                                        continue
                                    end
                                    break
                                end

                                return not flag11
                            end

                            tbl12.WakeRuntimeGates = function()
                                for _, runtimeGate in pairs(tbl7.RuntimeGates) do
                                    runtimeGate:Fire()
                                end
                            end

                            tbl12.WakeRuntimeGate = function(arg)
                                local v24 = tbl7.RuntimeGates[arg]

                                if v24 then
                                    v24:Fire()
                                end
                            end

                            tbl12.WaitForRuntimeCondition = function(arg, arg2)
                                if arg2() then
                                    return true
                                end
                                local v24 = tbl12.GetRuntimeGate(arg)

                                while true do
                                    v24.Event:Wait()
                                    local v25 = flag11
                                    local v26

                                    if flag11 then
                                        v26 = v25
                                    else
                                        v26 = arg2()
                                    end

                                    if not v26 then
                                        continue
                                    end
                                    break
                                end

                                return not flag11
                            end

                            tbl12.IsMovementPhysicsEnabled = function()
                                return tbl8.JumpPower or tbl8.Noclip
                            end

                            tbl12.IsToyAuraEffectsEnabled = function()
                                local toysAuraSettings = tbl7.ToysAuraSettings
                                return toysAuraSettings.Enabled and toysAuraSettings.OwnType == "Aura" or tbl8.ToyAuras and next(tbl7.ToyAuras) ~= nil
                            end

                            tbl12.SetRuntimeConnection = function(arg, arg2, arg3, arg4)
                                local v24 = tbl7.RuntimeConnections[arg]

                                if not arg3 then
                                    if v24 then
                                        v24:Disconnect()
                                    end

                                    tbl7.RuntimeConnections[arg] = nil
                                    return
                                end

                                if v24 and v24.Connected then
                                    return
                                end
                                tbl7.RuntimeConnections[arg] = arg2:Connect(arg4)
                            end

                            tbl12.DisconnectRuntimeConnections = function()
                                for k, runtimeConnection in pairs(tbl7.RuntimeConnections) do
                                    runtimeConnection:Disconnect()
                                    tbl7.RuntimeConnections[k] = nil
                                end
                            end

                            tbl12.UpdateKeybindMenu = function()
                                local onlyAssignedKeybinds = not lib.IsMobile and tbl8.OnlyAssignedKeybinds

                                for _, v24 in options, nil, nil do
                                    if not (v24.Type ~= "KeyPicker" or not v24.SetMenuVisibility) then
                                        local v25 = tbl7.KeybindMenuDefaults[v24]

                                        if v25 == nil then
                                            local flag12 = v24.MenuVisible ~= false
                                            tbl7.KeybindMenuDefaults[v24] = flag12
                                            v25 = flag12
                                        end

                                        v24:SetMenuVisibility(v25 and (not onlyAssignedKeybinds or v24.Value ~= "None"))
                                    end
                                end
                            end

                            if listfiles and delfile then
                                local ok, result = pcall(listfiles, ".")

                                if not (ok and type(result) == "table") then
                                    result = {}
                                end

                                for _, v24 in result, nil, nil do
                                    local match, flag12

                                    do
                                        local v25
                                        match, v25 = (v24:match("[^/\\]+$") or v24):match("^(%w+)_(%x+)%.[%w]+$")
                                        flag12 = match and #v25 == 32
                                    end

                                    local match2

                                    if flag12 then
                                        match2 = match:match("^Eternium") or match == "AdminSound"
                                    else
                                        match2 = flag12
                                    end

                                    if match2 then
                                        pcall(delfile, v24)
                                    end
                                end
                            end

                            tbl12.LoadCustomAsset = function(arg, arg2, arg3)
                                if type(arg) ~= "string" or arg == "" then
                                    return nil, "Empty URL"
                                end

                                if not compat.IsSupported("Custom Assets") then
                                    return nil, "Missing executor APIs: " .. compat.MissingText("Custom Assets")
                                end
                                local str6 = (arg2 or "EterniumAsset") .. "_" .. HttpService:GenerateGUID(false):gsub("%-", "") .. (arg3 or "")
                                local ok, result = pcall(game.HttpGet, game, arg)
                                if not ok or type(result) ~= "string" or result == "" then
                                    return nil, "Download failed"
                                end

                                if not pcall(writefile, str6, result) then
                                    if delfile then
                                        pcall(delfile, str6)
                                    end

                                    return nil, "File write failed"
                                end

                                tbl7.CustomAssets.Files[str6] = str6
                                local ok2, result2 = pcall(getcustomasset, str6)
                                if not ok2 or not result2 then
                                    tbl12.ClearCustomAsset(str6)
                                    return nil, "Custom asset registration failed"
                                end
                                task.delay(2, tbl12.ClearCustomAsset, str6)
                                return result2, str6
                            end

                            tbl12.ClearCustomAsset = function(arg)
                                local v24 = tbl7.CustomAssets.Files[arg]

                                if v24 and delfile then
                                    pcall(delfile, v24)
                                end

                                tbl7.CustomAssets.Files[arg] = nil
                            end

                            tbl12.ClearCustomAssets = function()
                                for k in pairs(tbl7.CustomAssets.Requests) do
                                    local requests = tbl7.CustomAssets.Requests
                                    requests[k] = requests[k] + 1
                                end

                                for k in pairs(tbl7.CustomAssets.Files) do
                                    tbl12.ClearCustomAsset(k)
                                end
                            end

                            tbl12.SetCursorIconColor = function(cursorIconColor)
                                tbl9.CursorIconColor = cursorIconColor
                                local cursorIconImage = tbl7.CursorIconImage

                                if not (cursorIconImage and cursorIconImage.Parent) then
                                    for _, v24 in lib.ScreenGui:QueryDescendants("ImageLabel") do
                                        local parent2 = v24.Parent

                                        if v24.ZIndex == 3 and parent2 and parent2:IsA("GuiObject") and parent2.ZIndex == 11000 then
                                            tbl7.CursorIconImage = v24
                                            cursorIconImage = v24
                                            break
                                        end
                                    end
                                end

                                if cursorIconImage then
                                    cursorIconImage.ImageColor3 = cursorIconColor
                                end
                            end

                            tbl12.ResolveAssetInput = function(arg, arg2, arg3, arg4, arg5, arg6)
                                local match = tostring(arg or ""):match("^%s*(.-)%s*$")
                                local customAssets = tbl7.CustomAssets
                                customAssets.Requests[arg2] = (customAssets.Requests[arg2] or 0) + 1
                                local v24 = customAssets.Requests[arg2]

                                if match == "" then
                                    tbl12.ClearCustomAsset(arg2)
                                    arg4(arg5)
                                    return
                                end

                                local str6 = match:lower()
                                local match2 = match:match("^%d+$") or str6:match("^rbxassetid://(%d+)$")

                                if not match2 and str6:find("roblox.com", 1, true) then
                                    match2 = str6:match("[?&]id=(%d+)") or str6:match("/asset/(%d+)") or str6:match("/library/(%d+)")
                                end

                                if match2 then
                                    tbl12.ClearCustomAsset(arg2)
                                    local num

                                    if arg6 then
                                        num = tonumber(match2)
                                    else
                                        num = "rbxassetid://" .. match2
                                    end

                                    arg4(num, false)
                                    return
                                end

                                local str7

                                if arg3 == "sound" then
                                    str7 = ".mp3"
                                else
                                    str7 = "image"
                                end

                                if not str6:match("^https?://") or arg3 == "sound" and not str6:match("%.mp3[?#]?.*$") then
                                    local v25 = fn18
                                    local str8 = ("Enter a Roblox %* ID or a direct %* link."):format(arg3, str7)
                                    v25(str8)
                                    return
                                end

                                local str8 = ".mp3"

                                if arg3 ~= "sound" then
                                    local match3 = (str6:match("^[^?#]+") or str6):match("%.([%w]+)$")

                                    if match3 ~= "png" and match3 ~= "jpg" and match3 ~= "jpeg" and match3 ~= "webp" then
                                        match3 = "png"
                                    end

                                    str8 = "." .. match3
                                end

                                task.spawn(function()
                                    local v25, v26 = tbl12.LoadCustomAsset(match, "Eternium" .. arg2, str8)

                                    if v24 ~= customAssets.Requests[arg2] or flag11 then
                                        v25 = v25 and v26

                                        if v25 then
                                            tbl12.ClearCustomAsset(v26)
                                        end

                                        return
                                    end

                                    if not v25 then
                                        local str9 = arg2:gsub("(%l)(%u)", "%1 %2")
                                        local v27 = fn18
                                        local str10 = ("Couldn't load the %*: %*."):format(str9:lower(), v26)
                                        v27(str10)
                                        return
                                    end

                                    tbl12.ClearCustomAsset(arg2)
                                    customAssets.Files[arg2] = v26
                                    arg4(v25, true)
                                end)
                            end

                            tbl12.Char = function(arg)
                                if arg == nil then
                                    arg = localPlayer
                                end

                                if arg then
                                    if obj[arg] then
                                        local character = obj[arg].Character
                                        local rootPart = obj[arg].RootPart
                                        local humanoid = obj[arg].Humanoid
                                        if character and character.Parent and rootPart and rootPart.Parent and humanoid and humanoid.Parent then
                                            return character, rootPart, humanoid
                                        end
                                        obj[arg] = nil
                                    end

                                    local character = arg.Character

                                    if character then
                                        local realHrp = character:FindFirstChild("realHrp") or character:FindFirstChild("HumanoidRootPart")
                                        local humanoid = character:FindFirstChild("Humanoid")
                                        obj[arg] = { Character = character, RootPart = realHrp, Humanoid = humanoid }
                                        return character, realHrp, humanoid
                                    end
                                end
                            end
                        end
                    end

                    do
                        tbl12.ToggleMotor6D = function(arg, enabled, arg2)
                            if not arg then
                                return
                            end
                            local humanoid = arg:FindFirstChild("Humanoid")
                            local torso = arg:FindFirstChild("Torso")
                            humanoid = humanoid and humanoid:FindFirstChild("Ragdolled")
                            if not torso or not humanoid then
                                return
                            end

                            if not humanoid.Value then
                                for _, v24 in torso:GetChildren() do
                                    if v24:IsA("Motor6D") then
                                        v24.Enabled = enabled
                                    end
                                end
                            end

                            if arg2 and (enabled == false or humanoid.Value) then
                                for _, v24 in { "Left Leg", "Right Leg", "Left Arm", "Right Arm", "Head" }, nil, nil do
                                    local ballSocketConstraint = arg:FindFirstChild(v24)
                                    ballSocketConstraint = ballSocketConstraint and ballSocketConstraint:FindFirstChild("BallSocketConstraint")

                                    if ballSocketConstraint then
                                        ballSocketConstraint.Enabled = enabled
                                    end
                                end
                            end
                        end

                        tbl12.RepositionLimbs = function(arg, arg2)
                            local humanoidRootPart = arg:FindFirstChild("HumanoidRootPart")
                            local torso = arg:FindFirstChild("Torso")
                            if not humanoidRootPart or not torso then
                                return
                            end
                            local neck = torso:FindFirstChild("Neck")
                            if neck and neck.Enabled then
                                return
                            end
                            local lookVector = humanoidRootPart.CFrame.LookVector
                            local vector = Vector3.new(lookVector.X, 0, lookVector.Z)
                            if vector.Magnitude < 0.001 then
                                return
                            end
                            local cframe = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + vector.Unit)

                            for k, v24 in pairs(tbl7.LimbOffsetsRL) do
                                local v25 = arg:FindFirstChild(k)

                                if v25 and v25:IsA("BasePart") then
                                    local cFrame2 = cframe * v24

                                    if v25.CFrame ~= cFrame2 then
                                        v25.CFrame = cFrame2
                                    end

                                    if arg2 then
                                        tbl12.ResetVelocity(v25)
                                    end
                                end
                            end
                        end

                        bodyVelocity = nil
                        bodyGyro = nil
                        v23 = nil

                        tbl12.StopFly = function()
                            if bodyVelocity then
                                bodyVelocity:Destroy()
                                bodyVelocity = nil
                            end

                            if bodyGyro then
                                bodyGyro:Destroy()
                                bodyGyro = nil
                            end

                            local v24, v25, v26 = tbl12.Char()

                            if v26 then
                                v26.PlatformStand = false
                            end
                        end

                        tbl12.StartFly = function(parent2)
                            bodyGyro = Instance.new("BodyGyro")
                            bodyGyro.P = 90000
                            bodyGyro.D = 1000
                            bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                            bodyGyro.CFrame = parent2.CFrame
                            bodyGyro.Parent = parent2
                            bodyVelocity = Instance.new("BodyVelocity")
                            bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                            bodyVelocity.Velocity = Vector3.zero
                            bodyVelocity.Parent = parent2
                        end

                        tbl12.LightPhysicalProperties = PhysicalProperties.new(0.01, 0.01, 0.01, 0.01, 0.01)

                        tbl12.ToggleCollisions = function(arg, canCollide, arg2, arg3)
                            if canCollide == nil then
                                canCollide = false
                            end

                            local lightPhysicalProperties

                            if arg3 then
                                lightPhysicalProperties = tbl12.LightPhysicalProperties
                            else
                                lightPhysicalProperties = nil
                            end

                            for _, child in pairs(arg:GetChildren()) do
                                if child:IsA("BasePart") then
                                    local flag12

                                    if canCollide then
                                        flag12 = child.Name == "Torso" or child.Name == "Head"
                                    else
                                        flag12 = canCollide
                                    end

                                    if flag12 then
                                        if child.CanCollide ~= canCollide then
                                            child.CanCollide = canCollide
                                        end
                                    elseif not canCollide then
                                        if child.CanCollide ~= canCollide then
                                            child.CanCollide = canCollide
                                        end

                                        if not arg2 then
                                            local ragdollLimbPart = child:FindFirstChild("RagdollLimbPart")

                                            if ragdollLimbPart and ragdollLimbPart.CanCollide then
                                                ragdollLimbPart.CanCollide = false
                                            end
                                        end
                                    end

                                    if child.Name ~= "HumanoidRootPart" and child.CustomPhysicalProperties ~= lightPhysicalProperties then
                                        child.CustomPhysicalProperties = lightPhysicalProperties
                                    end
                                end
                            end
                        end

                        tbl12.CreateAlign = function(parent2, arg)
                            local attachment = Instance.new("Attachment")
                            attachment.Name = "RSC"
                            attachment.Parent = parent2
                            local alignPosition = Instance.new("AlignPosition")
                            alignPosition.Mode = 0
                            alignPosition.Name = "RSC"
                            alignPosition.MaxForce = math.huge
                            alignPosition.Responsiveness = 200
                            alignPosition.Parent = parent2
                            alignPosition.Attachment0 = attachment

                            alignPosition.Destroying:Once(function()
                                if attachment then
                                    attachment:Destroy()
                                end
                            end)

                            if arg then
                                local alignOrientation = Instance.new("AlignOrientation")
                                alignOrientation.Mode = 0
                                alignOrientation.Name = "RSC"
                                alignOrientation.MaxTorque = math.huge
                                alignOrientation.Responsiveness = 200
                                alignOrientation.Parent = parent2
                                alignOrientation.Attachment0 = attachment

                                alignOrientation.Destroying:Once(function()
                                    if attachment then
                                        attachment:Destroy()
                                    end
                                end)

                                return alignPosition, alignOrientation
                            end

                            return alignPosition
                        end

                        tbl12.ResetVelocity = function(arg)
                            if not arg or not arg:IsA("BasePart") then
                                return false
                            end

                            if arg.AssemblyAngularVelocity ~= Vector3.zero then
                                arg.AssemblyAngularVelocity = Vector3.zero
                            end

                            if arg.AssemblyLinearVelocity ~= Vector3.zero then
                                arg.AssemblyLinearVelocity = Vector3.zero
                            end

                            return true
                        end

                        tbl12.Teleport = function(arg, cFrame2, arg2, arg3)
                            if not arg or not arg:IsA("BasePart") or not cFrame2 then
                                return false
                            end
                            local v24 = tbl12.Char()
                            local v25 = v24 and arg:IsDescendantOf(v24)

                            if typeof(cFrame2) == "CFrame" then
                                if arg2 then
                                    cFrame2 *= arg2
                                end
                            elseif typeof(cFrame2) == "Vector3" then
                                local cframe = CFrame.new

                                if arg2 then
                                    cFrame2 += arg2.Position
                                end

                                cFrame2 = cframe(cFrame2)
                            else
                                if not (typeof(cFrame2) == "Instance" and cFrame2:IsA("BasePart")) then
                                    return false
                                end

                                if arg2 then
                                    cFrame2 = cFrame2.CFrame * arg2
                                else
                                    cFrame2 = cFrame2.CFrame
                                end
                            end

                            if v25 and (arg.Name == "HumanoidRootPart" or arg.Name == "Torso") and tbl7.States["Anti Grab"] then
                                v22 = cFrame2
                            end

                            if arg.CFrame ~= cFrame2 then
                                arg.CFrame = cFrame2
                            end

                            if arg3 ~= false then
                                tbl12.ResetVelocity(arg)
                            end

                            return true
                        end

                        tbl12.PivotTo = function(arg, arg2, arg3, arg4)
                            if not arg or not arg:IsA("Model") or typeof(arg2) ~= "CFrame" then
                                return false
                            end
                            local n36 = arg2 * arg:GetPivot():Inverse()
                            arg3 = arg3 or arg:QueryDescendants("BasePart")
                            arg4 = arg4 or {}
                            table.clear(arg4)

                            for i, v24 in ipairs(arg3) do
                                local assemblyRootPart = v24:IsDescendantOf(arg) and v24.AssemblyRootPart

                                if assemblyRootPart and not v24.Anchored and not assemblyRootPart.Anchored then
                                    arg4[i] = n36 * v24.CFrame
                                end
                            end

                            for k, v24 in pairs(arg4) do
                                arg3[k].CFrame = v24
                            end

                            return true
                        end

                        tbl12.BPTeleport = function(arg, position)
                            local primaryPart

                            if arg:IsA("Model") then
                                primaryPart = arg.PrimaryPart
                            else
                                primaryPart = arg
                            end

                            if not primaryPart then
                                return
                            end
                            local bodyPosition = primaryPart:FindFirstChildOfClass("BodyPosition")

                            if bodyPosition then
                                bodyPosition:Destroy()
                            end

                            local bodyPosition2 = Instance.new("BodyPosition")
                            bodyPosition2.Position = position
                            bodyPosition2.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                            bodyPosition2.D = 250
                            bodyPosition2.Parent = primaryPart
                            tbl12.ResetVelocity(arg)

                            task.delay(1, function()
                                bodyPosition2:Destroy()
                            end)
                        end

                        tbl12.GetMagnitude = function(arg, arg2)
                            if not arg or not arg2 then
                                return
                            end
                            return (arg.Position - arg2.Position).Magnitude
                        end

                        tbl12.GetClosestPlayer = function(arg)
                            local huge = math.huge
                            local v24 = nil

                            for _, v25 in pairs(tbl7.PlayerList) do
                                local v26, v27 = tbl12.Char(v25)

                                if v27 then
                                    local magnitude = (v27.Position - arg.Position).Magnitude

                                    if magnitude < huge then
                                        huge = magnitude
                                        v24 = v25
                                    end
                                end
                            end

                            return v24, huge
                        end

                        tbl12.OwnedPlot = function(arg)
                            local plots = workspace:FindFirstChild("Plots")
                            if not plots then
                                return
                            end

                            for _, child in ipairs(plots:GetChildren()) do
                                local plotSign = child:FindFirstChild("PlotSign")
                                if not plotSign then
                                    continue
                                end
                                local thisPlotsOwners = plotSign:FindFirstChild("ThisPlotsOwners")
                                if not thisPlotsOwners then
                                    continue
                                end

                                for _, child2 in pairs(thisPlotsOwners:GetChildren()) do
                                    if child2.Value == arg.Name then
                                        return child
                                    end
                                end
                            end
                        end

                        tbl12.WhichPlot = function(arg)
                            local plots = workspace:FindFirstChild("Plots")
                            if not plots then
                                return
                            end

                            for _, child in pairs(plots:GetChildren()) do
                                local plotArea = child:FindFirstChild("PlotArea")
                                if not plotArea then
                                    continue
                                end
                                local partsInPart = workspace:GetPartsInPart(plotArea)

                                for _, v24 in pairs(partsInPart) do
                                    if getPlayerFromCharacter(v24.Parent) == arg then
                                        local inOwnedPlot2 = arg:FindFirstChild("InOwnedPlot")
                                        return child, inOwnedPlot2 and inOwnedPlot2.Value
                                    end
                                end
                            end
                        end

                        tbl12.CheckPlot = function(arg)
                            local tbl16 = {}
                            local plotArea = arg:FindFirstChild("PlotArea")
                            if not plotArea then
                                return
                            end

                            for _, v24 in pairs(workspace:GetPartsInPart(plotArea)) do
                                local playerFromCharacter = getPlayerFromCharacter(v24.Parent)

                                if playerFromCharacter and not tbl16[playerFromCharacter] and playerFromCharacter:FindFirstChild("InOwnedPlot") and playerFromCharacter.InOwnedPlot.Value == true then
                                    tbl16[playerFromCharacter] = true
                                end
                            end

                            if not next(tbl16) then
                                return nil
                            end
                            return true, tbl16
                        end

                        tbl12.BreakPlot = function(arg)
                            local inPlot2 = nil

                            if arg:IsA("Player") then
                                inPlot2 = arg:FindFirstChild("InPlot")
                                if not inPlot2 then
                                    return
                                end
                                arg = tbl12.WhichPlot(arg)
                                if not arg then
                                    return
                                end
                            end

                            if tbl7.BrokenPlots[arg.Name] then
                                return true
                            end
                            local plotArea = arg:FindFirstChild("PlotArea")
                            if not plotArea then
                                return
                            end
                            local NinjaShuriken = tbl12.SpawnToy("NinjaShuriken")
                            if not NinjaShuriken then
                                return
                            end
                            local stickyPart = NinjaShuriken and NinjaShuriken:WaitForChild("StickyPart", 0.4)
                            local stickyWeld = stickyPart and stickyPart:WaitForChild("StickyWeld", 0.4)
                            local cframe = CFrame.new(1099511627776, 1099511627776, 1099511627776)

                            if arg.Name == "Plot5" then
                                cframe = CFrame.new(2147483648, 2147483648, 2147483648)
                            end

                            if not stickyWeld or not tbl12.SNO(stickyPart) then
                                return
                            end
                            tbl11.StickyPartEvent:FireServer(stickyPart, plotArea, cframe)
                            local now3 = tick()

                            while true do
                                task.wait()
                                if not (stickyWeld.Part1 == plotArea and (not inPlot2 or not inPlot2.Value) or not stickyWeld.Parent or tick() - now3 > 0.8) then
                                    continue
                                end
                                break
                            end

                            if not stickyWeld.Parent or stickyWeld.Part1 ~= plotArea or inPlot2 and inPlot2.Value == true then
                                if NinjaShuriken then
                                    tbl12.DestroyToy(NinjaShuriken)
                                end

                                return false
                            end

                            tbl7.BrokenPlots[arg.Name] = NinjaShuriken

                            NinjaShuriken.Destroying:Once(function()
                                tbl7.BrokenPlots[arg.Name] = nil
                            end)

                            return NinjaShuriken
                        end

                        tbl12.DestroyPlot = function(arg)
                            local plotItems = workspace:FindFirstChild("PlotItems")
                            if not plotItems then
                                return
                            end
                            local v24 = plotItems:FindFirstChild(arg)
                            if not v24 or not next(v24:GetChildren()) then
                                return
                            end
                            local YouDecoy = tbl12.SpawnToy("YouDecoy")
                            if not YouDecoy then
                                return
                            end
                            YouDecoy.Name = "HouseBreakerRSC"
                            local humanoidRootPart = YouDecoy:WaitForChild("HumanoidRootPart", 0.4)
                            if not humanoidRootPart or not tbl12.SNO(humanoidRootPart) then
                                tbl12.DestroyToy(YouDecoy)
                                return false
                            end
                            tbl12.RNO(humanoidRootPart)
                            local bodyVelocity2 = Instance.new("BodyVelocity")
                            bodyVelocity2.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                            bodyVelocity2.Velocity = Vector3.zero
                            bodyVelocity2.Parent = humanoidRootPart
                            local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
                            bodyAngularVelocity.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                            bodyAngularVelocity.AngularVelocity = Vector3.new(500000, 500000, 500000)
                            bodyAngularVelocity.Parent = humanoidRootPart

                            for _, child in ipairs(v24:GetChildren()) do
                                if not (not child:IsA("Model") or not YouDecoy.Parent) then
                                    local primaryPart = child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")

                                    if primaryPart then
                                        local now3 = tick()

                                        repeat
                                            humanoidRootPart.CFrame = primaryPart.CFrame
                                            task.spawn(tbl12.RepositionLimbs, YouDecoy, true)
                                            RunService.Heartbeat:Wait()
                                        until tick() - now3 > 0.25
                                    end
                                end
                            end

                            bodyVelocity2:Destroy()
                            bodyAngularVelocity:Destroy()
                            tbl12.DestroyToy(YouDecoy)
                        end

                        tbl12.ClaimPlot = function(arg)
                            local plots = workspace:FindFirstChild("Plots")
                            if not plots then
                                return
                            end

                            if tbl12.OwnedPlot(localPlayer) then
                                return
                            end
                            local v24 = plots:FindFirstChild(arg)
                            if not v24 then
                                return
                            end

                            if tbl12.CheckPlot(v24) then
                                return
                            end
                            local plotSign = v24:FindFirstChild("PlotSign")
                            if not plotSign then
                                return
                            end
                            local sign = plotSign:FindFirstChild("Sign")
                            if not sign then
                                return
                            end
                            local plus = sign:FindFirstChild("Plus")
                            if not plus then
                                return
                            end
                            local plusGrabPart = plus:FindFirstChild("PlusGrabPart")
                            if not plusGrabPart then
                                return
                            end
                            tbl12.SNO(plusGrabPart)
                            return plusGrabPart:FindFirstChild("AnchoredPartGrab") and plusGrabPart.AnchoredPartGrab.Value == localPlayer.Name
                        end

                        tbl12.IsNetworkOwner = function(arg)
                            if not (arg and arg:IsA("BasePart")) then
                                return
                            end
                            local assemblyRootPart = arg.AssemblyRootPart or arg
                            return not assemblyRootPart.Anchored and assemblyRootPart.ReceiveAge == 0
                        end

                        tbl12.IsPartOwner = function(arg)
                            if not (arg and arg:IsA("BasePart")) then
                                return
                            end
                            local v24 = tbl7.PartOwnerCache[arg]
                            if v24 and v24.Parent then
                                return v24.Value == localPlayer.Name
                            end
                            local parent2 = arg.Parent
                            local head = arg.Name == "HumanoidRootPart" and parent2 and parent2:FindFirstChild("Head")
                            head = head and head:FindFirstChild("PartOwner")
                            if head and head.Value == localPlayer.Name then
                                tbl7.PartOwnerCache[arg] = head
                                return true
                            end
                            local partOwner = arg:FindFirstChild("PartOwner")
                            if partOwner and partOwner.Value == localPlayer.Name then
                                tbl7.PartOwnerCache[arg] = partOwner
                                return true
                            end
                            parent2 = parent2 and parent2:FindFirstChild("PartOwner", true)
                            if parent2 then
                                tbl7.PartOwnerCache[arg] = parent2
                                return parent2.Value == localPlayer.Name
                            end
                            return false
                        end

                        tbl12.IsProtectedPlayer = function(arg, arg2)
                            local flag12 = tbl7.AdminImmune[arg] == true

                            if not flag12 then
                                flag12 = arg2 == true and ((tbl8.WhitelistedBypass and tbl7.Whitelisted[arg] == true) or tbl7.ImmunePlayers[arg] == true)
                            end

                            return flag12
                        end

                        tbl12.EterniumTag = "MLN-7f3a91c2e5d8"

                        tbl12.RegisterScriptUser = function(player)
                            if typeof(player) == "Instance" and player:IsA("Player") and player ~= localPlayer then
                                tbl7.EterniumUsers[player] = os.clock()
                            end
                        end

                        tbl12.IsScriptUser = function(player)
                            local lastSeen = tbl7.EterniumUsers[player]

                            return lastSeen ~= nil and os.clock() - lastSeen < 90
                        end

                        do
                            local obj = setmetatable({}, { __mode = "k" })

                            tbl12.GetCustomVelocity = function(arg)
                                local now3 = os.clock()
                                local position = arg.Position
                                local v24 = obj[arg]
                                if not v24 then
                                    obj[arg] = { Position = position, Time = now3, Linear = Vector3.zero }
                                    return Vector3.zero
                                end
                                local n36 = now3 - v24.Time
                                if n36 < 0.001 then
                                    return v24.Linear
                                end
                                local n37 = (position - v24.Position) / n36

                                if n36 > 0.25 or n37.Magnitude > 300 then
                                    v24.Linear = Vector3.zero
                                else
                                    v24.Linear = v24.Linear:Lerp(n37, 1 - math.exp(-n36 * 40))

                                    if v24.Linear.Magnitude < 0.05 then
                                        v24.Linear = Vector3.zero
                                    end
                                end

                                v24.Position = position
                                v24.Time = now3
                                return v24.Linear
                            end
                        end
                    end

                    tbl12.PredictCFrame = function(arg, arg2)
                        local cFrame2 = arg2 or arg.CFrame
                        if not tbl8.PositionPrediction then
                            return cFrame2
                        end
                        local n36 = math.clamp(localPlayer:GetNetworkPing(), 0, 0.35)
                        return cFrame2 + tbl12.GetCustomVelocity(arg) * n36
                    end

                    tbl12.Grab = function(arg, arg2)
                        local v24, v25, v26 = tbl12.Char()
                        if not v25 or not v26 or v26.Health == 0 or not arg or not arg.Parent or not arg:IsA("BasePart") then
                            return
                        end
                        local n36 = (arg2 or v25.CFrame) * CFrame.new(0, 1.593, 0)
                        local cframe = tbl12.PredictCFrame(arg)

                        if not tbl8.DirectGrab then
                            cframe = CFrame.new(n36.Position, cframe.Position)
                        end

                        tbl11.SetNetworkOwner:FireServer(arg, cframe)
                    end

                    tbl12.SNO = function(arg, arg2, arg3)
                        local v24, v25, v26 = tbl12.Char()
                        local head = v24 and v24:FindFirstChild("Head")
                        local ragdolled = v26 and v26:FindFirstChild("Ragdolled")
                        if not (head and ragdolled and v25 and v26 and v26.Health > 0) then
                            return false
                        end

                        if not arg or not arg:IsA("BasePart") or not arg.Parent or tbl12.GetMagnitude(arg, workspace.SpawnLocation) > 10000000 then
                            return false
                        end

                        if tbl12.IsPartOwner(arg) then
                            return true
                        end

                        if tbl7.States.Owning or arg3 and not arg3() then
                            return false
                        end
                        local flag12 = false
                        local cframe = CFrame.new()
                        local cframe2 = CFrame.new()
                        local cframe3 = CFrame.new()
                        local connection = nil

                        if (v25.Position - arg.Position).Magnitude >= 31 then
                            flag12 = true
                        end

                        local flag13 = arg.Name == "HumanoidRootPart" or arg.Name == "Torso"
                        local v27 = nil

                        if flag13 then
                            local v28 = Players:FindFirstChild(arg.Parent.Name)
                            v27 = nil

                            if v28 then
                                local v29, v30, v31 = tbl12.Char(v28)
                                if not v31 or v31.Health == 0 then
                                    return false
                                end
                                local inPlot2 = v28:FindFirstChild("InPlot")
                                inPlot2 = inPlot2 and inPlot2.Value == true
                                v27 = nil

                                if inPlot2 then
                                    v27 = tbl12.BreakPlot(v28)
                                    if not v27 then
                                        return false
                                    end
                                end
                            end
                        end

                        tbl7.States.Owning = true

                        local function fn21()
                            cframe2 = v25.CFrame
                            cframe = head.CFrame
                            cframe3 = v25.CFrame

                            RunService:BindToRenderStep("RSCClient", Enum.RenderPriority.Camera.Value - 1, function()
                                v25.CFrame = cframe2
                                head.CFrame = cframe
                            end)

                            connection = RunService.Heartbeat:Connect(function()
                                cframe2 = v25.CFrame
                                cframe = head.CFrame
                                v25.CFrame = cframe3
                                head.CFrame = cframe3
                            end)
                        end

                        local function fn22()
                            RunService:UnbindFromRenderStep("RSCClient")

                            if connection then
                                connection:Disconnect()
                                connection = nil
                            end

                            head.CFrame = cframe
                            v25.CFrame = cframe2
                        end

                        local ok, result = pcall(function()
                            if flag12 then
                                fn21()
                            end

                            arg2 = arg2 or 0.65
                            local now3 = tick()

                            while not flag11 and arg.Parent and not tbl12.IsPartOwner(arg) and v26.Health ~= 0 and v25.Parent and (not arg3 or arg3()) and tick() - now3 < arg2 do
                                if flag12 then
                                    cframe3 = tbl12.PredictCFrame(arg) - Vector3.new(0, 22, 0)
                                end

                                RunService.Heartbeat:Wait()
                                local grab = tbl12.Grab
                                local v28

                                if flag12 then
                                    v28 = cframe3
                                else
                                    v28 = nil
                                end

                                grab(arg, v28)
                            end
                        end)

                        if flag12 then
                            pcall(fn22)
                        end

                        if v27 then
                            task.delay(1, tbl12.DestroyToy, v27)
                        end

                        tbl7.States.Owning = false
                        if not ok then
                            return nil
                        end
                        return tbl12.IsPartOwner(arg)
                    end

                    tbl12.RNO = function(arg)
                        tbl11.DestroyGrabLine:FireServer(arg)
                    end

                    tbl12.DisableEndGrabEarly = function()
                        local grabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
                        if not grabEvents then
                            return
                        end
                        local endGrabEarly = grabEvents:FindFirstChild("EndGrabEarly")
                        if endGrabEarly == remoteEvent then
                            return endGrabEarly
                        end

                        if endGrabEarly then
                            endGrabEarly:Destroy()
                        end

                        remoteEvent = Instance.new("RemoteEvent")
                        remoteEvent.Name = "EndGrabEarly"
                        remoteEvent.Parent = grabEvents
                        return remoteEvent
                    end

                    do
                        local function fn21(arg)
                            return #tostring(arg) / 1000000
                        end

                        tbl12.FormatPlayer = function(arg, arg2, arg3)
                            local v24

                            if type(arg) ~= "string" then
                                v24 = arg
                            else
                                v24 = Players:FindFirstChild(arg)
                            end

                            if v24 == nil then
                                return "???"
                            end

                            if v24 == localPlayer and arg3 then
                                return "You"
                            end
                            local str6 = "%*%* (@%*)"
                            local format = str6.format
                            local displayName = v24.DisplayName
                            local str7

                            if arg2 then
                                str7 = "\n"
                            else
                                str7 = ""
                            end

                            return (format(str6, displayName, str7, v24.Name))
                        end

                        tbl12.PacketHandler = function(arg, arg2, arg3)
                            if arg == localPlayer or tbl12.IsScriptUser(arg) then
                                return
                            end

                            if typeof(arg2) ~= "string" and typeof(arg2) ~= "number" then
                                return
                            end
                            local str6 = tostring(arg2)
                            if #str6 < 400 then
                                return
                            end
                            local tbl16 = tbl7.PacketData[arg]

                            if not tbl16 then
                                tbl16 = {}
                                tbl7.PacketData[arg] = tbl16
                            end

                            local now3 = tick()
                            local lastSize = #str6
                            local preview = string.sub(str6, 1, 15)
                            local v24 = tbl12.FormatPlayer(arg)
                            local str7 = string.format("%.2f", fn21(str6))
                            local str8

                            if arg3 == "CGL" then
                                str8 = "Silent"
                            else
                                str8 = "Normal"
                            end

                            local method = str8

                            if not tbl16.IsLagging then
                                tbl16.IsLagging = true
                                tbl16.SizeChanged = false
                                fn18("Player: " .. v24 .. "\n" .. "Status: Started packet lagging\n" .. "Method: " .. method .. "\n" .. "Packet Size: " .. str7 .. " MB\n" .. "Preview: " .. preview, "Packet Lag Detected", nil, 7)
                            end

                            if tbl16.LastSize then
                                local n36 = math.abs(lastSize - tbl16.LastSize)

                                if n36 >= 25000 and not tbl16.SizeChanged then
                                    tbl16.SizeChanged = true
                                    fn18("Player: " .. v24 .. "\n" .. "Status: Packet size changed\n" .. "Method: " .. method .. "\n" .. "New Packet Size: " .. str7 .. " MB\n" .. "Difference: " .. math.floor(n36 / 1024) .. " KB\n" .. "Preview: " .. preview, "Packet Size Changed", nil, 6)
                                end
                            end

                            tbl16.LastTime = now3
                            tbl16.LastSize = lastSize

                            if tbl16.LagCheck then
                                task.cancel(tbl16.LagCheck)
                            end

                            tbl16.LagCheck = task.delay(8, function()
                                if not tbl7.PacketData[arg] then
                                    return
                                end
                                local lastTime = tbl16.LastTime

                                if tick() - lastTime >= 8 then
                                    tbl16.IsLagging = false
                                    tbl16.SizeChanged = false
                                    tbl16.LagCheck = nil
                                    tbl16.LastSize = nil
                                    fn18("Player: " .. v24 .. "\n" .. "Status: Stopped packet lagging\n" .. "Method: " .. method, "Packet Lag Ended")
                                end
                            end)
                        end
                    end

                    tbl12.LineLagHandler = function(arg, lastPart, arg2)
                        if typeof(lastPart) ~= "Instance" or typeof(arg2) ~= "CFrame" or arg == localPlayer or tbl12.IsScriptUser(arg) then
                            return
                        end
                        local tbl16 = tbl7.LineData[arg]

                        if not tbl16 then
                            tbl16 = {
                                Count = 0,
                                FirstTime = 0,
                                LastPart = nil,
                                PartSwitches = 0,
                                IsLagging = false,
                                LastTime = 0,
                                Initialized = false,
                                NotificationCooldown = 0,
                            }

                            tbl7.LineData[arg] = tbl16
                        end

                        local n36 = 2
                        local n37 = 3
                        local now3 = tick()
                        local v24 = tbl12.FormatPlayer(arg)

                        if not tbl16.Initialized then
                            tbl16.FirstTime = now3
                            tbl16.Initialized = true
                            return
                        end

                        if now3 - tbl16.FirstTime < 1 then
                            return
                        end
                        local position = arg2.Position
                        local n38 = math.abs(position.X) + math.abs(position.Y) + math.abs(position.Z)
                        local flag12 = lastPart and lastPart:IsA("BasePart") and lastPart.CanQuery == false

                        if tbl16.LastPart and tbl16.LastPart ~= lastPart then
                            tbl16.PartSwitches = tbl16.PartSwitches + 1
                        end

                        tbl16.LastPart = lastPart

                        if now3 - tbl16.FirstTime > 2 then
                            tbl16.FirstTime = now3
                            tbl16.Count = 0
                            tbl16.PartSwitches = 0
                        end

                        tbl16.Count = tbl16.Count + 1
                        tbl16.LastTime = now3

                        if tbl16.Count >= 20 and (n38 > 10000 or tbl16.PartSwitches >= 10 or flag12) and not tbl16.IsLagging and now3 - tbl16.NotificationCooldown >= n37 then
                            tbl16.IsLagging = true
                            tbl16.NotificationCooldown = now3
                            fn18("Player: " .. v24 .. "\nStatus: Line lag started", "Line Lag Detected")
                        end

                        if tbl16.LagCheck then
                            task.cancel(tbl16.LagCheck)
                            tbl16.LagCheck = nil
                        end

                        if tbl16.IsLagging then
                            tbl16.LagCheck = task.delay(2, function()
                                if not tbl7.LineData[arg] then
                                    return
                                end

                                if not tbl16.IsLagging then
                                    return
                                end

                                if tick() - (tbl16.LastTime or 0) >= n36 then
                                    tbl16.IsLagging = false
                                    tbl16.Count = 0
                                    tbl16.PartSwitches = 0
