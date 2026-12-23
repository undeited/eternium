function stopFarming()
    if EterniumState.farm.holdConn then EterniumState.farm.holdConn:Disconnect(); EterniumState.farm.holdConn = nil end
    if EterniumState.farm.tween then pcall(function() EterniumState.farm.tween:Cancel() end); EterniumState.farm.tween = nil end
    farmStopNoclip()
    if not (EterniumState.farm.active or EterniumState.farm.laid) then return end
    EterniumState.farm.active = false
    farmRestoreParts()
    local hrp = getRootPart()
    if hrp and EterniumState.farm.laid then
        hrp.Velocity = Vector3.zero
        hrp.RotVelocity = Vector3.zero
        hrp.CFrame = hrp.CFrame * CFrame.Angles(math.rad(-90), 0, 0)
        hrp.CFrame = hrp.CFrame + Vector3.new(0, 2.5, 0)
    end
    EterniumState.farm.laid = false
    local hum = getLocalHumanoid()
    if hum then
        hum.PlatformStand = false
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
    end
    restoreNormalGravity()
end

local fireTouchInterest = EterniumExecutorCapabilities.Get("firetouchinterest")
local function canCollectFarmItem(farmType)
    if not EterniumExecutorCapabilities.IsAvailable("Touch Simulation") then return false end
    if not farmType or isLocalPlayerInLobby() then return false end
    if not EterniumFarmSettings.On or EterniumFarmSettings.Type ~= farmType then return false end
    if not EterniumState.roundActive or EterniumState.roundEndLocked or EterniumState.farm.allDone or LocalPlayer:GetAttribute("Alive") == false then return false end
    local hum = getLocalHumanoid()
    return hum ~= nil and hum.Health > 0
end

local function startFarming()
    if EterniumState.farm.active or not canCollectFarmItem(EterniumFarmSettings.Type) then return end
    local hrp = getRootPart()
    local hum = getLocalHumanoid()
    if not hrp or not hum then return end
    if LocalPlayer:GetAttribute("Alive") == false then return end
    addFarmGravity()
    EterniumState.farm.orig = {}
    local char = LocalPlayer.Character
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            EterniumState.farm.orig[part] = { CanCollide = part.CanCollide, Massless = part.Massless }
        end
    end
    hrp.CFrame = hrp.CFrame - Vector3.new(0, 2.5, 0)
    hrp.CFrame = hrp.CFrame * CFrame.Angles(math.rad(90), 0, 0)
    hum.PlatformStand = true
    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    EterniumState.farm.laid = true
    EterniumState.farm.active = true
end

local function farmTween(hrp, point, speed)
    if not hrp or not hrp.Parent or not canCollectFarmItem(EterniumFarmSettings.Type) then return false end
    if EterniumState.farm.tween then pcall(function() EterniumState.farm.tween:Cancel() end); EterniumState.farm.tween = nil end
    local pose = hrp:FindFirstChild("FarmPose")
    if pose then pose.Enabled = false end
    local target = CFrame.new(point) * CFrame.Angles(math.rad(90), 0, 0)
    local dist = (hrp.Position - point).Magnitude
    local duration = math.clamp(dist / speed, 0.12, 2.5)
    local tw = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = target })
    EterniumState.farm.tween = tw
    local finished = false
    local conn = tw.Completed:Connect(function() finished = true end)
    tw:Play()
    local startedAt = os.clock()
    while not finished and os.clock() - startedAt < duration + 1 and canCollectFarmItem(EterniumFarmSettings.Type) do
        RunService.Heartbeat:Wait()
    end
    conn:Disconnect()
    if EterniumState.farm.tween == tw then EterniumState.farm.tween = nil end
    if not finished then pcall(function() tw:Cancel() end) end
    if pose and pose.Parent then pose.Enabled = true end
    return finished and canCollectFarmItem(EterniumFarmSettings.Type)
end

local function farmContact(hrp, item, farmType)
    if not canCollectFarmItem(farmType) then return false end
    if not hrp or not item or not item.Parent then return false end
    if not isItemCollectible(item, farmType) then return false end
    if (hrp.Position - item.Position).Magnitude > 6 then return false end
    local touched = pcall(function()
        fireTouchInterest(hrp, item, 0)
    end)
    if not touched then return false end
    task.wait(0.12)
    pcall(function() fireTouchInterest(hrp, item, 1) end)
    return true
end

task.spawn(function()
    while not eterniumClosing do
        RunService.Heartbeat:Wait()
        pcall(function()
            local farmType = EterniumFarmSettings.Type
            local alive = LocalPlayer:GetAttribute("Alive") ~= false
            if alive then
                local h = getLocalHumanoid()
                if h and h.Health <= 0 then alive = false end
            end
            if canCollectFarmItem(farmType) and not EterniumState.farm.allDone and alive then
                local container = findTargetContainer(farmType)
                local item, dist = findNearestItem(container, farmType)
                if item and canCollectFarmItem(farmType) then
                    EterniumState.farm.seen = true
                    local vis = item:FindFirstChild("CoinVisual")
                    EterniumState.farm.coinId = item:GetAttribute("CoinID") or item:GetAttribute("CandyID")
                        or (vis and (vis:GetAttribute("CoinID") or vis:GetAttribute("CandyID")))
                        or EterniumState.farm.coinId
                    if not EterniumState.farm.active then startFarming() end
                    local hrp = getRootPart()
                    local hum = getLocalHumanoid()
                    if hrp and hum then
                        hrp.Velocity = Vector3.zero
                        hrp.RotVelocity = Vector3.zero
                        farmStartNoclip()
                        if EterniumState.farm.holdConn then EterniumState.farm.holdConn:Disconnect() end
                        EterniumState.farm.holdConn = RunService.Heartbeat:Connect(function()
                            if not hrp.Parent or not canCollectFarmItem(farmType) then return end
                            hrp.Velocity = Vector3.zero
                            hrp.RotVelocity = Vector3.zero
                            local g = hrp:FindFirstChild("FarmGravity")
                            if g and g:IsA("LinearVelocity") then g.VectorVelocity = Vector3.zero end
                            local h = getLocalHumanoid()
                            if h then h.PlatformStand = true end
                        end)
                        local coinPos = item.Position
                        if coinPos.Y < (workspace.FallenPartsDestroyHeight or -100) + 20 then
                            markCoinDone(item)
                        else
                            local travelY = coinPos.Y - FARM_DEPTH
                            farmTween(hrp, Vector3.new(coinPos.X, travelY, coinPos.Z), FARM_SPEED)
                            if not canCollectFarmItem(farmType) then
                                stopFarming()
                            else
                                farmContact(hrp, item, farmType)
                                task.wait(0.4)
                                if canCollectFarmItem(farmType) and item and item.Parent and isItemCollectible(item, farmType) then
                                    if farmContact(hrp, item, farmType) then task.wait(0.35) end
                                end
                                if canCollectFarmItem(farmType) and item and item.Parent and isItemCollectible(item, farmType) then
                                    local lx = hrp.CFrame.LookVector
                                    local alt = Vector3.new(coinPos.X + lx.X * 0.4, travelY - 0.5, coinPos.Z + lx.Z * 0.4)
                                    farmTween(hrp, alt, FARM_SPEED)
                                    farmContact(hrp, item, farmType)
                                    task.wait(0.25)
                                end
                                if canCollectFarmItem(farmType) then markCoinDone(item) end
                            end
                        end
                        task.wait(0.1)
                        if EterniumState.farm.holdConn then EterniumState.farm.holdConn:Disconnect(); EterniumState.farm.holdConn = nil end
                        if EterniumState.farm.tween then pcall(function() EterniumState.farm.tween:Cancel() end); EterniumState.farm.tween = nil end
                        if hrp.Parent then
                            hrp.Velocity = Vector3.zero
                            hrp.RotVelocity = Vector3.zero
                        end
                    end
                else
                    stopFarming()
                end
            else
                stopFarming()
            end
        end)
    end
end)

task.spawn(function()
    while not eterniumClosing do
        task.wait(0.5)
        if EterniumFarmSettings.On and not isLocalPlayerInLobby() and EterniumState.roundActive and not EterniumState.roundEndLocked and not EterniumState.farm.bagBusy and EterniumState.farm.allDone and LocalPlayer:GetAttribute("Alive") ~= false then
            EterniumState.farm.bagBusy = true
            stopFarming()
            local murderer = isLocalMurderer()
            local sheriff = isLocalSheriff()
            local shouldReset = (EterniumFarmSettings.ResetBag and not murderer and not (sheriff and EterniumFarmSettings.ShootBag))
                or (murderer and EterniumFarmSettings.ResetMurderer)
                or (sheriff and EterniumFarmSettings.ResetSheriff)
            if murderer and EterniumFarmSettings.KillAllBag then
                EterniumUI:Notify({ Title = "Bag Full", Content = "Killing all players...", Style = "Info", Duration = 2 })
                killAllAura()
            elseif sheriff and EterniumFarmSettings.ShootBag then
                local m = getMurderer()
                if m and m.Character then
                    local tp = targetPart(m.Character)
                    if tp then fireAt(tp, m, true) end
                end
            end
            if shouldReset then
                EterniumUI:Notify({ Title = "Bag Full", Content = "Resetting character...", Style = "Info", Duration = 2 })
                task.wait(0.4)
                if eterniumClosing then break end
                local oldChar = LocalPlayer.Character
                local hum = getLocalHumanoid()
                if hum then hum.Health = 0 end
                local started = tick()
                while not eterniumClosing and (tick() - started) < 10 do
                    task.wait(0.2)
                    local c = LocalPlayer.Character
                    local h = getLocalHumanoid()
                    if c and c ~= oldChar and h and h.Health > 0 then break end
                end
                task.wait(0.8)
                if eterniumClosing then break end
                EterniumState.farm.allDone = false
                EterniumState.farm.seen = false
                EterniumState.farm.coinId = nil
                EterniumState.farm.collected = 0
                EterniumState.farm.total = 0
                EterniumState.farm.container = nil
                EterniumState.farm.containerCheck = 0
            end
            if EterniumFarmSettings.HopBag and EterniumState.hopToServer then
                EterniumState.hopToServer()
            end
            EterniumState.farm.bagBusy = false
        end
    end
end)

setupRoundListeners()
