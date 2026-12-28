return function(Hub, EterniumUI)
    Hub.Closed = false
    Hub.Connections = {}
    Hub.ConnectionSet = setmetatable({}, { __mode = "k" })
    Hub.TrackedInstances = {}
    Hub.CloseHandlers = {}

    local function disconnect(connection)
        pcall(function() connection:Disconnect() end)
    end
    local function destroy(instance)
        pcall(function() instance:Destroy() end)
    end
    function Hub.IsClosed()
        return Hub.Closed == true
    end
    function Hub.Track(object)
        if object == nil then return object end
        local kind = typeof(object)
        if kind == "RBXScriptConnection" then
            if Hub.Closed then disconnect(object); return object end
            if not Hub.ConnectionSet[object] then
                Hub.ConnectionSet[object] = true
                table.insert(Hub.Connections, object)
            end
        elseif kind == "Instance" then
            if Hub.Closed then destroy(object); return object end
            Hub.TrackedInstances[object] = true
        end
        return object
    end
    function Hub.Untrack(object)
        if object == nil then return false end
        local kind = typeof(object)
        if kind == "RBXScriptConnection" and Hub.ConnectionSet[object] then
            Hub.ConnectionSet[object] = nil
            for index = #Hub.Connections, 1, -1 do
                if Hub.Connections[index] == object then table.remove(Hub.Connections, index); break end
            end
            return true
        end
        if kind == "Instance" and Hub.TrackedInstances[object] then
            Hub.TrackedInstances[object] = nil
            return true
        end
        return false
    end
    function Hub.OnClose(callback)
        if type(callback) ~= "function" then return false end
        if Hub.Closed then pcall(callback); return false end
        table.insert(Hub.CloseHandlers, callback)
        return true
    end
    function Hub.Close(reason)
        if Hub.Closed then return end
        Hub.Closed = true
        _G.ETERNIUM_WINDOW_VISIBLE = false
        if type(Hub.SaveSettings) == "function" then pcall(Hub.SaveSettings, true) end
        if not Hub._DisableAllRunning then
            Hub._DisableAllRunning = true
            if type(Hub.DisableAll) == "function" then pcall(Hub.DisableAll) end
            Hub._DisableAllRunning = false
        end
        for index = #Hub.CloseHandlers, 1, -1 do pcall(Hub.CloseHandlers[index]) end
        Hub.CloseHandlers = {}
        for _, connection in ipairs(Hub.Connections) do disconnect(connection) end
        Hub.Connections = {}
        Hub.ConnectionSet = setmetatable({}, { __mode = "k" })
        for instance in pairs(Hub.TrackedInstances) do destroy(instance) end
        Hub.TrackedInstances = {}
        pcall(function()
            local player = game:GetService("Players").LocalPlayer
            local humanoid = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid.PlatformStand = false end
        end)
        if EterniumUI then pcall(EterniumUI.Destroy, EterniumUI) end
        Hub.Window = nil
    end
    Hub.DisableAll = function()
        if Hub._DisableAllRunning then return end
        Hub._DisableAllRunning = true
        Hub.Close("manual")
        Hub._DisableAllRunning = false
    end
    function Hub.HookWindow(window)
        if Hub.Closed or not window or not window.Frame then return end
        local frame = window.Frame
        Hub.Track(frame.Destroying:Connect(function()
            if not Hub.Closed then Hub.Close("window") end
        end))
    end
    return Hub
end
