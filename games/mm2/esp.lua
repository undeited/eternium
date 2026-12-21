local function isCharacterInLobby(character)
    if not character then return false end
    local lobby = workspace:FindFirstChild("RegularLobby") or workspace:FindFirstChild("Lobby")
    if not lobby then return false end
    if character:IsDescendantOf(lobby) then return true end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local ok, cf, size = pcall(function()
        if lobby:IsA("BasePart") then
            return lobby.CFrame, lobby.Size
        end
        return lobby:GetBoundingBox()
    end)
    if not ok or not cf or not size then return false end
    local point = cf:PointToObjectSpace(root.Position)
    local half = size * 0.5
    local dx = math.max(math.abs(point.X) - half.X, 0)
    local dy = math.max(math.abs(point.Y) - half.Y, 0)
    local dz = math.max(math.abs(point.Z) - half.Z, 0)
    return Vector3.new(dx, dy, dz).Magnitude <= 90
end

local function isPlayerInLobby(player)
    return player ~= nil and isCharacterInLobby(player.Character)
end

local function isLocalPlayerInLobby()
    return isPlayerInLobby(LocalPlayer)
end

local function clearHL(p)
    if EterniumState.highlights[p] then EterniumState.highlights[p]:Destroy(); EterniumState.highlights[p] = nil end
    EterniumState.hitboxes = EterniumState.hitboxes or {}
    if EterniumState.hitboxes[p] then EterniumState.hitboxes[p]:Destroy(); EterniumState.hitboxes[p] = nil end
    if EterniumState.tags[p] then
        if EterniumState.tags[p].bb and EterniumState.tags[p].bb.Parent then EterniumState.tags[p].bb:Destroy() end
        if EterniumState.tags[p].box and EterniumState.tags[p].box.Parent then EterniumState.tags[p].box:Destroy() end
        EterniumState.tags[p] = nil
    end
end
local function clearAllHL()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then clearHL(p) end
    end
end

local function findGunDrop()
    for _, o in ipairs(workspace:GetChildren()) do
        if o:IsA("BasePart") and o.Name:lower():find("gundrop") then return o end
        if o:IsA("Model") then
            local f = o:FindFirstChild("GunDrop", true)
            if f and f:IsA("BasePart") then return f end
        end
    end
    return workspace:FindFirstChild("GunDrop", true)
end
local function applyGunESP()
    if isLocalPlayerInLobby() or not EterniumESPSettings.Gun then
        if EterniumState.gunHL and EterniumState.gunHL.Parent then EterniumState.gunHL:Destroy() end
        EterniumState.gunHL = nil
        if EterniumState.gunBB and EterniumState.gunBB.Parent then EterniumState.gunBB:Destroy() end
        EterniumState.gunBB = nil
        return
    end
    local g = findGunDrop()
    if not g then
        if EterniumState.gunHL and EterniumState.gunHL.Parent then EterniumState.gunHL:Destroy() end
        EterniumState.gunHL = nil
        if EterniumState.gunBB and EterniumState.gunBB.Parent then EterniumState.gunBB:Destroy() end
        EterniumState.gunBB = nil
        return
    end
    if not EterniumState.gunHL or not EterniumState.gunHL.Parent or EterniumState.gunHL.Parent ~= g then
        if EterniumState.gunHL then EterniumState.gunHL:Destroy() end
        local h = Instance.new("Highlight")
        h.FillColor = Color3.fromRGB(255, 200, 0)
        h.FillTransparency = 0.3
        h.OutlineTransparency = 1
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = g
        EterniumState.gunHL = h
    end
end

local function nameHas(obj, itemType)
    return obj and obj.Name:lower():find(itemType:lower(), 1, true) ~= nil
end
local function kindFromValue(value, isCandy)
    if value == nil then return nil end
    if isCandy then return "Candy" end
    local v = tostring(value):lower()
    if v:find("candy", 1, true) then return "Candy" end
    return "Coin"
end
local function itemKind(obj)
    if not obj then return nil end
    local candy = obj:GetAttribute("CandyID")
    local coin = obj:GetAttribute("CoinID")
    local item = obj:GetAttribute("ItemID")
    local value = candy or coin or item
    if value ~= nil then return kindFromValue(value, candy ~= nil) end
    local visual = obj:FindFirstChild("CoinVisual") or obj:FindFirstChild("CandyVisual")
    if visual then
        local c2 = visual:GetAttribute("CandyID")
        local c1 = visual:GetAttribute("CoinID")
        local v2 = c2 or c1
        if v2 ~= nil then return kindFromValue(v2, c2 ~= nil) end
    end
    if nameHas(obj, "candy") then return "Candy" end
    if nameHas(obj, "coin") then return "Coin" end
    local parent = obj.Parent
    if parent and (parent:IsA("Model") or parent:IsA("Folder")) then
        if nameHas(parent, "candy") then return "Candy" end
        if nameHas(parent, "coin") then return "Coin" end
    end
    return nil
end
local function isTargetItem(obj, itemType)
    if not obj or not itemType then return false end
    if not obj:IsA("BasePart") then return false end
    return itemKind(obj) == itemType
end
local function typeMatches(typ, farmType)
    if not typ then return true end
    if EterniumState.farm.coinId and typ == EterniumState.farm.coinId then return true end
    if typ == farmType then return true end
    local t = tostring(typ):lower()
    if farmType == "Candy" then return t:find("candy") ~= nil end
    if farmType == "Coin" then return t:find("candy") == nil end
    return true
end

function EterniumState.detectMapSignals()
    local cached = EterniumState.mapSignals
    if cached and tick() - (EterniumState.mapSignalsAt or 0) < 3 then return cached end
    local signals = { Knife = false, Gun = false, Coins = false }
    local c = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if hasTool(c, "knife") or hasTool(bp, "knife") then signals.Knife = true end
    for _, o in ipairs(workspace:GetDescendants()) do
        if not signals.Knife and (o:IsA("Tool") or o:IsA("Model") or o:IsA("BasePart")) and o.Name:lower():find("knife", 1, true) then
            signals.Knife = true
        end
        if not signals.Gun and (o:IsA("Tool") or o:IsA("Model") or o:IsA("BasePart")) and o.Name:lower():find("gun", 1, true) then
            signals.Gun = true
        end
        if not signals.Coins and isTargetItem(o, "Coin") and (o:FindFirstChild("TouchInterest") or o:FindFirstChild("TouchTransmitter")) then
            signals.Coins = true
        end
        if signals.Knife and signals.Gun and signals.Coins then break end
    end
    EterniumState.mapSignals = signals
    EterniumState.mapSignalsAt = tick()
    return signals
end

function EterniumState.findContainerFromCoins(itemType)
    local counts, best, bestCount = {}, nil, 0
    for _, o in ipairs(workspace:GetDescendants()) do
        if isTargetItem(o, itemType) and (o:FindFirstChild("TouchInterest") or o:FindFirstChild("TouchTransmitter")) then
            local p = o.Parent
            if p and p ~= workspace then
                local n = (counts[p] or 0) + 1
                counts[p] = n
                if n > bestCount then best, bestCount = p, n end
            end
        end
    end
    return best
end

local function findTargetContainer(itemType)
    if EterniumState.farm.container and EterniumState.farm.container.Parent then
        return EterniumState.farm.container
    end
    EterniumState.farm.container = nil
    local now = tick()
    if now - EterniumState.farm.containerCheck < 1 then return nil end
    EterniumState.farm.containerCheck = now
    local namesToCheck = { "CoinContainer", "CandyContainer", "ItemContainer", "CandyBagContainer" }
    for _, name in ipairs(namesToCheck) do
        local direct = workspace:FindFirstChild(name)
        if direct then
            EterniumState.farm.container = direct
            return direct
        end
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") or obj:IsA("Folder") then
            for _, name in ipairs(namesToCheck) do
                local c = obj:FindFirstChild(name)
                if c then
                    EterniumState.farm.container = c
                    return c
                end
            end
        end
    end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "CoinContainer" or obj.Name == "CandyContainer" or obj.Name == "ItemContainer" then
            EterniumState.farm.container = obj
            return obj
        end
    end
    local byCoins = EterniumState.findContainerFromCoins(itemType or "Coin")
    if byCoins then
        EterniumState.farm.container = byCoins
        return byCoins
    end
    if itemType == "Candy" then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name:lower():find("candy") then
                for _, child in ipairs(obj:GetChildren()) do
                    if child:IsA("BasePart") then
                        EterniumState.farm.container = obj
                        return obj
                    end
                end
            end
        end
    end
    if itemType == "Coin" then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name:lower():find("coin") then
                for _, child in ipairs(obj:GetChildren()) do
                    if child:IsA("BasePart") then
                        EterniumState.farm.container = obj
                        return obj
                    end
                end
            end
        end
    end
    return nil
end

local function isItemCollectible(item, itemType)
    if not item or not itemType then return false end
    if not isTargetItem(item, itemType) then return false end
    if not item.CanTouch then return false end
    if itemType == "Coin" and item.Transparency ~= 1 then return false end
    return item:FindFirstChild("TouchInterest") ~= nil or item:FindFirstChild("TouchTransmitter") ~= nil
end

local function coinDone(coin)
    return coin ~= nil and EterniumState.farm.done[coin] ~= nil
end
local function markCoinDone(coin)
    if coin then EterniumState.farm.done[coin] = true end
end
local function clearDone()
    EterniumState.farm.done = setmetatable({}, { __mode = "k" })
end
local function findNearestItem(container, itemType)
    if not container or not itemType then return nil, math.huge end
    local hrp = getRootPart()
    if not hrp then return nil, math.huge end
    local best, bd = nil, math.huge
    for _, item in ipairs(container:GetDescendants()) do
        if isItemCollectible(item, itemType) and not coinDone(item) then
            local d = (hrp.Position - item.Position).Magnitude
            if d < bd then bd = d; best = item end
        end
    end
    return best, bd
end

local function isTouchItem(item)
    return item and (item:FindFirstChild("TouchInterest") or item:FindFirstChild("TouchTransmitter")) ~= nil
end
local function countItems(container, itemType)
    if not container or not itemType then return 0, 0 end
    local total, collectible = 0, 0
    for _, item in ipairs(container:GetDescendants()) do
        if isTargetItem(item, itemType) and isTouchItem(item) then
            total = total + 1
            if isItemCollectible(item, itemType) then collectible = collectible + 1 end
        end
    end
    return total, collectible
end

local function clearItemHL(itemType)
    if not EterniumState.itemHLs[itemType] then return end
    for _, hl in ipairs(EterniumState.itemHLs[itemType]) do
        if hl.Parent then hl:Destroy() end
    end
    EterniumState.itemHLs[itemType] = {}
end

local function applyItemESP(itemType)
    local isEnabled = not isLocalPlayerInLobby() and itemType == "Coin" and EterniumESPSettings.Coin
    local color = EterniumESPSettings.CoinColor
    if not isEnabled then
        clearItemHL(itemType)
        return
    end
    for _, item in ipairs(workspace:GetDescendants()) do
        if isTargetItem(item, itemType) then
            local hl = item:FindFirstChild("ESP_HL")
            if not hl then
                hl = Instance.new("Highlight")
                hl.Name = "ESP_HL"
                hl.Adornee = item
                hl.FillTransparency = 0.3
                hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = item
                table.insert(EterniumState.itemHLs[itemType], hl)
            end
            hl.FillColor = color
            hl.OutlineColor = color
        end
    end
end

local function applyRoles(data)
    if type(data) ~= "table" then return end
    for name, info in pairs(data) do
        if type(info) == "table" and info.Role then
            EterniumState.roleCache[name] = { Role = info.Role, Dead = info.Dead or false, Source = "server" }
        end
    end
    refreshESP()
end
local function hookFade()
    if EterniumState.fadeConn then EterniumState.fadeConn:Disconnect(); EterniumState.fadeConn = nil end
    local ev = getFade()
    if not ev then return end
    EterniumState.fadeConn = ev.OnClientEvent:Connect(function(...)
        EterniumState.roleCache = {}
        EterniumState.murdererCache.plr = nil
        EterniumState.murdererCache.time = 0
        EterniumState.roundActive = true
        for _, arg in ipairs({ ... }) do
            if type(arg) == "table" then applyRoles(arg) end
        end
        refreshESP()
    end)
end
hookFade()
task.spawn(function()
    while not eterniumClosing do
        task.wait(3)
        if not EterniumState.fadeConn or not getFade() then hookFade() end
    end
end)

local function applyESP(plr)
    if plr == LocalPlayer then return end
    if isLocalPlayerInLobby() or isPlayerInLobby(plr) then clearHL(plr); return end
    local char = plr.Character
    if not char then clearHL(plr); return end
    if not EterniumState.roundActive then clearHL(plr); return end
    local cached = EterniumState.roleCache[plr.Name]
    if cached and cached.Dead then clearHL(plr); return end
    local role = getRole(plr)
    local col = ROLE_COLORS[role] or ROLE_COLORS.Innocent
    if EterniumESPSettings.PlayerESP and EterniumESPSettings.PlayerESPRoles[role] then
        local hl = EterniumState.highlights[plr]
        if not hl or not hl.Parent or hl.Parent ~= char then
            if hl then hl:Destroy() end
            hl = Instance.new("Highlight")
            hl.Name = "PlayerHighlight"
            hl.FillTransparency = 0.5
            hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = char
            EterniumState.highlights[plr] = hl
        end
        hl.FillColor = col
        hl.OutlineColor = col
    elseif EterniumState.highlights[plr] then
        EterniumState.highlights[plr]:Destroy()
        EterniumState.highlights[plr] = nil
    end
    EterniumState.hitboxes = EterniumState.hitboxes or {}
    if EterniumState.hitboxes[plr] then
        EterniumState.hitboxes[plr]:Destroy()
        EterniumState.hitboxes[plr] = nil
    end
    if EterniumESPSettings.NameESP and EterniumESPSettings.NameRoles[role] then
        local tag = EterniumState.tags[plr]
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if head and hrp then
            if not tag or not tag.bb or not tag.bb.Parent then
                if tag then
                    if tag.bb then tag.bb:Destroy() end
                    if tag.box then tag.box:Destroy() end
                end
                tag = {}
                local bb = Instance.new("BillboardGui")
                bb.Name = "NameESP"
                bb.AlwaysOnTop = true
                bb.Size = UDim2.new(0, 200, 0, 80)
                bb.StudsOffset = Vector3.new(0, 2, 0)
                bb.Parent = head
                local frame = Instance.new("Frame")
                frame.Name = "AvatarFrame"
                frame.BackgroundColor3 = Color3.new(1, 1, 1)
                frame.Size = UDim2.new(0, 40, 0, 40)
                frame.Position = UDim2.new(0.5, -20, 0, 0)
                frame.BorderSizePixel = 2
                frame.Parent = bb
                local fc = Instance.new("UICorner")
                fc.CornerRadius = UDim.new(1, 0)
                fc.Parent = frame
                local img = Instance.new("ImageLabel")
                img.Name = "Avatar"
                img.BackgroundTransparency = 1
                img.Size = UDim2.new(1, 0, 1, 0)
                img.Parent = frame
                local ic = Instance.new("UICorner")
                ic.CornerRadius = UDim.new(1, 0)
                ic.Parent = img
                local lbl = Instance.new("TextLabel")
                lbl.Name = "NameLabel"
                lbl.BackgroundTransparency = 1
                lbl.Size = UDim2.new(0, 200, 0, 20)
                lbl.Position = UDim2.new(0, 0, 0, 45)
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 14
                lbl.TextStrokeTransparency = 0
                lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
                lbl.Parent = bb
                tag.bb = bb
                tag.lbl = lbl
                tag.frame = frame
                tag.img = img
                tag.box = nil
                tag.thumb = false
                EterniumState.tags[plr] = tag
                task.spawn(function()
                    local ok, url = pcall(function()
                        return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
                    end)
                    if ok and url and tag.img then
                        tag.img.Image = url
                        tag.thumb = true
                    end
                end)
            end
            if tag.lbl then
                if EterniumESPSettings.DisplayName then
                    tag.lbl.Text = plr.DisplayName
                elseif EterniumESPSettings.Username then
                    tag.lbl.Text = plr.Name
                else
                    tag.lbl.Text = ""
                end
                tag.lbl.TextColor3 = col
            end
            if tag.frame then
                tag.frame.Visible = EterniumESPSettings.Avatar
                tag.frame.BorderColor3 = col
            end
            if EterniumESPSettings.Box2D then
                if not tag.box or not tag.box.Parent then
                    local box = Instance.new("BillboardGui")
                    box.Name = "Box2D"
                    box.AlwaysOnTop = true
                    box.Size = UDim2.new(4, 0, 5, 0)
                    box.Parent = hrp
                    local bf = Instance.new("Frame")
                    bf.Name = "BoxFrame"
                    bf.BackgroundTransparency = 1
                    bf.Size = UDim2.new(1, 0, 1, 0)
                    bf.BorderSizePixel = 2
                    bf.Parent = box
                    local bs = Instance.new("UIStroke")
                    bs.Name = "Stroke"
                    bs.Thickness = 2
                    bs.Parent = bf
                    tag.box = box
                end
                local bf = tag.box:FindFirstChild("BoxFrame")
                if bf then
                    local bs = bf:FindFirstChild("Stroke")
                    if bs then bs.Color = col end
                end
            elseif tag.box then
                tag.box:Destroy()
                tag.box = nil
            end
        end
    elseif EterniumState.tags[plr] then
        if EterniumState.tags[plr].bb then EterniumState.tags[plr].bb:Destroy() end
        if EterniumState.tags[plr].box then EterniumState.tags[plr].box:Destroy() end
        EterniumState.tags[plr] = nil
    end
end
local clearBeam
function refreshESP()
    if isLocalPlayerInLobby() then
        clearAllHL()
        applyGunESP()
        applyItemESP("Coin")
        clearBeam()
        for _, highlight in ipairs(EterniumState.trapHLs) do
            if highlight and highlight.Parent then highlight:Destroy() end
        end
        table.clear(EterniumState.trapHLs)
        return
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then applyESP(p) end
    end
    applyGunESP()
    applyItemESP("Coin")
end

task.spawn(function()
    local wasInLobby = false
    local playerLobbyStates = {}
    while not eterniumClosing do
        task.wait(0.25)
        local inLobby = isLocalPlayerInLobby()
        if inLobby ~= wasInLobby then
            wasInLobby = inLobby
            refreshESP()
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local targetInLobby = isPlayerInLobby(player)
                if playerLobbyStates[player] ~= targetInLobby then
                    playerLobbyStates[player] = targetInLobby
                    if targetInLobby then
                        clearHL(player)
                    else
                        applyESP(player)
                    end
                end
            end
        end
        for player in pairs(playerLobbyStates) do
            if player.Parent ~= Players then playerLobbyStates[player] = nil end
        end
    end
end)

local function resetRound()
    EterniumState.roundActive = false
    EterniumState.roleCache = {}
    EterniumState.murdererCache.plr = nil
    EterniumState.murdererCache.time = 0
    EterniumState.farm.collected = 0
    EterniumState.farm.total = 0
    EterniumState.farm.allDone = false
    EterniumState.farm.seen = false
    EterniumState.farm.coinId = nil
    EterniumState.farm.bagBusy = false
    EterniumState.farm.container = nil
    EterniumState.farm.containerCheck = 0
    clearDone()
    stopFarming()
    clearAllHL()
    refreshESP()
end

local function setupRoundListeners()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    if not rem then return end
    local gp = rem:FindFirstChild("Gameplay")
    if not gp then return end
    local roundEnd = gp:FindFirstChild("RoundEndFade")
    if roundEnd then
        table.insert(EterniumState.listenerConns, roundEnd.OnClientEvent:Connect(function()
            EterniumState.roundActive = false
            EterniumState.roleCache = {}
            EterniumState.murdererCache.plr = nil
            EterniumState.murdererCache.time = 0
            EterniumState.farm.collected = 0
            EterniumState.farm.total = 0
            EterniumState.farm.allDone = false
            EterniumState.farm.seen = false
            EterniumState.farm.coinId = nil
            EterniumState.farm.bagBusy = false
            EterniumState.farm.container = nil
            EterniumState.farm.containerCheck = 0
            clearDone()
            stopFarming()
            clearAllHL()
            refreshESP()
        end))
    end
    local roundStart = gp:FindFirstChild("RoundStart")
    if roundStart then
        table.insert(EterniumState.listenerConns, roundStart.OnClientEvent:Connect(function()
            EterniumState.roundActive = true
            EterniumState.farm.collected = 0
            EterniumState.farm.total = 0
            EterniumState.farm.allDone = false
            EterniumState.farm.seen = false
            EterniumState.farm.coinId = nil
            EterniumState.farm.bagBusy = false
            EterniumState.farm.container = nil
            EterniumState.farm.containerCheck = 0
            clearDone()
            task.wait(0.5)
            refreshESP()
        end))
    end
    local coinEvent = gp:FindFirstChild("CoinCollected")
    if coinEvent then
        table.insert(EterniumState.listenerConns, coinEvent.OnClientEvent:Connect(function(typ, collected, total)
            if EterniumFarmSettings.On and typeMatches(typ, EterniumFarmSettings.Type or "Coin") then
                EterniumState.farm.collected = tonumber(collected) or EterniumState.farm.collected
                EterniumState.farm.total = tonumber(total) or EterniumState.farm.total
                if EterniumState.farm.total > 0 and EterniumState.farm.collected >= EterniumState.farm.total and not EterniumState.farm.allDone then
                    EterniumState.farm.allDone = true
                    stopFarming()
                end
            end
        end))
    end
end

local function findMap()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:GetAttribute("MapID") then return obj end
    end
    if isLocalPlayerInLobby() then return nil end
    local now = tick()
    local fc = EterniumState.fallbackMap
    if fc and fc.obj and fc.obj.Parent and now - fc.at < 1 then return fc.obj end
    EterniumState.fallbackMap = { obj = nil, at = now }
    local signals = EterniumState.detectMapSignals()
    if not signals.Coins or not (signals.Knife or signals.Gun) then return nil end
    local best, bestCount = nil, 0
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") or obj:IsA("Folder") then
            local n = 0
            for _, d in ipairs(obj:GetDescendants()) do
                if isTargetItem(d, "Coin") then n = n + 1 end
            end
            if n > bestCount then best, bestCount = obj, n end
        end
    end
    EterniumState.fallbackMap = { obj = best, at = now }
    return best
end

task.spawn(function()
    local noMapTime = 0
    while not eterniumClosing do
        task.wait(0.5)
        local hasMap = findMap() ~= nil
        if not hasMap and not isLocalPlayerInLobby() then
            local signals = EterniumState.detectMapSignals()
            hasMap = signals.Coins and (signals.Knife or signals.Gun) and true or false
        end
        if hasMap then
            noMapTime = 0
            if not EterniumState.roundActive then
                for _, p in ipairs(Players:GetPlayers()) do
                    if scanRole(p) then
                        EterniumState.roundActive = true
                        break
                    end
                end
            end
        else
            noMapTime = noMapTime + 0.5
            if noMapTime >= 1 and EterniumState.roundActive then
                resetRound()
            end
        end
    end
end)

task.spawn(function()
    while not eterniumClosing do
        task.wait(1.5)
        if EterniumState.roundActive then
            local changed = false
            for _, p in ipairs(Players:GetPlayers()) do
                local cached = EterniumState.roleCache[p.Name]
                local scanned = scanRole(p)
                if scanned and (not cached or (not cached.Dead and cached.Role ~= scanned)) then
                    EterniumState.roleCache[p.Name] = { Role = scanned, Dead = false, Source = "tool" }
                    changed = true
                elseif not scanned and cached and cached.Source == "tool" then
                    EterniumState.roleCache[p.Name] = nil
                    changed = true
                end
            end
            if changed then refreshESP() end
        end
    end
end)

local function bindPlayerRoles(p)
    local function onToolChange(child, removed)
        task.wait(0.1)
        if not EterniumState.roundActive then return end
        local scanned = scanRole(p)
        local cached = EterniumState.roleCache[p.Name]
        if scanned and (not cached or (not cached.Dead and cached.Role ~= scanned)) then
            EterniumState.roleCache[p.Name] = { Role = scanned, Dead = false, Source = "tool" }
            refreshESP()
        elseif removed and child and child:IsA("Tool") then
            local name = child.Name:lower()
            local removedRole = name:find("knife", 1, true) and "Murderer"
                or name:find("gun", 1, true) and "Sheriff"
            if removedRole and cached and cached.Role == removedRole then
                EterniumState.roleCache[p.Name] = nil
                refreshESP()
            end
        end
    end
    local function bindChar(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            table.insert(EterniumState.listenerConns, hum.Died:Connect(function()
                EterniumState.roleCache[p.Name] = nil
                if EterniumState.murdererCache.plr == p then
                    EterniumState.murdererCache.plr = nil
                    EterniumState.murdererCache.time = 0
                end
                clearHL(p)
            end))
        end
        table.insert(EterniumState.listenerConns, char.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then onToolChange(child, false) end
        end))
        table.insert(EterniumState.listenerConns, char.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") then onToolChange(child, true) end
        end))
    end
    table.insert(EterniumState.listenerConns, p.CharacterAdded:Connect(bindChar))
    if p.Character then bindChar(p.Character) end
    local function bindBp(bp)
        table.insert(EterniumState.listenerConns, bp.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then onToolChange(child, false) end
        end))
        table.insert(EterniumState.listenerConns, bp.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") then onToolChange(child, true) end
        end))
    end
    local bp = p:FindFirstChildOfClass("Backpack")
    if bp then bindBp(bp) end
    table.insert(EterniumState.listenerConns, p.ChildAdded:Connect(function(child)
        if child:IsA("Backpack") then bindBp(child) end
    end))
end

clearBeam = function()
    for _, seg in ipairs(EterniumState.beamSegs) do
        if seg.beam then seg.beam:Destroy() end
        if seg.a then seg.a:Destroy() end
        if seg.b then seg.b:Destroy() end
        if seg.p0 then seg.p0:Destroy() end
        if seg.p1 then seg.p1:Destroy() end
    end
    EterniumState.beamSegs = {}
end
local function beamSeg()
    local p0 = Instance.new("Part")
    p0.Size = Vector3.new(0.1, 0.1, 0.1)
    p0.Transparency = 1
    p0.CanCollide = false
    p0.Anchored = true
    p0.Massless = true
    p0.Parent = workspace
    local p1 = Instance.new("Part")
    p1.Size = Vector3.new(0.1, 0.1, 0.1)
    p1.Transparency = 1
    p1.CanCollide = false
    p1.Anchored = true
    p1.Massless = true
    p1.Parent = workspace
    local a = Instance.new("Attachment")
    a.Parent = p0
    local b = Instance.new("Attachment")
    b.Parent = p1
    local beam = Instance.new("Beam")
    beam.Attachment0 = a
    beam.Attachment1 = b
    beam.FaceCamera = true
    beam.Width0 = 0.15
    beam.Width1 = 0.15
    beam.Transparency = NumberSequence.new(0.2)
    beam.LightEmission = 1
    beam.Parent = p0
    return { beam = beam, a = a, b = b, p0 = p0, p1 = p1 }
end
local function beamPath(from, to, tChar)
    local pts = { from }
    local cur = from
    for _ = 1, 14 do
        local diff = to - cur
        if diff.Magnitude < 1 then break end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local ignore = { workspace.CurrentCamera }
        if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
        params.FilterDescendantsInstances = ignore
        params.IgnoreWater = true
        local res = workspace:Raycast(cur, diff, params)
        if not res then table.insert(pts, to); break end
        if tChar and (res.Instance:IsDescendantOf(tChar) or res.Instance == tChar) then table.insert(pts, to); break end
        local hp = charFromPart(res.Instance)
        if hp and hp ~= LocalPlayer and getRole(hp) == "Murderer" then table.insert(pts, to); break end
        local hit = res.Position
        local nrm = res.Normal
        local trav = hit - cur
        if trav.Magnitude < 0.1 then table.insert(pts, to); break end
        local perp = nrm:Cross(Vector3.yAxis)
        if perp.Magnitude < 0.01 then perp = nrm:Cross(Vector3.xAxis) end
        perp = perp.Unit
        local sa = hit + perp * 3
        local sb = hit - perp * 3
        local pick = ((sa - to).Magnitude < (sb - to).Magnitude) and sa or sb
        pick = pick + trav.Unit * 0.5
        if (pick - cur).Magnitude < 0.5 then pick = cur + trav.Unit end
        table.insert(pts, pick)
        cur = pick
    end
    if (pts[#pts] - to).Magnitude > 1 then table.insert(pts, to) end
    return pts
end
local function updateBeam()
    if isLocalPlayerInLobby() or not EterniumESPSettings.Beam then
        if #EterniumState.beamSegs > 0 then clearBeam() end
        return
    end
    local my = getRootPart()
    local m = getMurderer()
    if not my or not m or not m.Character or isPlayerInLobby(m) then clearBeam(); return end
    local tp = targetPart(m.Character)
    if not tp then clearBeam(); return end
    local pts = beamPath(my.Position, tp.Position, m.Character)
    local need = #pts - 1
    if need < 1 then clearBeam(); return end
    while #EterniumState.beamSegs < need do table.insert(EterniumState.beamSegs, beamSeg()) end
    while #EterniumState.beamSegs > need do
        local seg = table.remove(EterniumState.beamSegs)
        seg.beam:Destroy(); seg.a:Destroy(); seg.b:Destroy(); seg.p0:Destroy(); seg.p1:Destroy()
    end
    local hit = pathHit(my.Position, tp.Position, m.Character)
    local col
    if hit == "clear" or hit == "target" then col = Color3.fromRGB(0, 255, 100)
    elseif hit == "innocent" then col = Color3.fromRGB(255, 130, 0)
    else col = Color3.fromRGB(255, 50, 50) end
    for i = 1, need do
        local seg = EterniumState.beamSegs[i]
        seg.p0.CFrame = CFrame.new(pts[i])
        seg.p1.CFrame = CFrame.new(pts[i + 1])
        seg.beam.Color = ColorSequence.new(col)
    end
end
local function beamLoop()
    if EterniumState.beamConn then return end
    EterniumState.beamConn = RunService.Heartbeat:Connect(function()
        local now = tick()
        if now - EterniumState.beamTick < 0.033 then return end
        EterniumState.beamTick = now
        updateBeam()
    end)
end
local function beamStop()
    if EterniumState.beamConn then EterniumState.beamConn:Disconnect(); EterniumState.beamConn = nil end
    clearBeam()
end
