local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local getfenv = getfenv
local setthreadidentity = setthreadidentity
local setidentity = setidentity

local requiredFuncs = {
    "hookfunction", "getgc", "getgenv", "getrenv", "newcclosure",
    "getrawmetatable", "setreadonly", "checkcaller", "islclosure",
    "getnamecallmethod", "hookmetamethod", "getconnections", "firetouchinterest"
}

local canRun = true
for _, funcName in ipairs(requiredFuncs) do
    if typeof(getfenv()[funcName]) ~= "function" then
        canRun = false
        break
    end
end

if typeof(setthreadidentity) ~= "function" and typeof(setidentity) ~= "function" then
    canRun = false
end

if not canRun then return { Supported = false, Start = function() end, Stop = function() end } end

local hookfunction = hookfunction
local newcclosure = newcclosure
local getgc = getgc
local typeof = typeof
local rawget = rawget
local pcall = pcall
local task = task

pcall(function()
    if setthreadidentity then
        setthreadidentity(2)
    else
        setidentity(2)
    end
end)

local function silenceAdonisWarnings()
    for _, obj in pairs(getgc()) do
        if typeof(obj) == "function" then
            local ok, constants = pcall(debug.getconstants, obj)
            if ok and constants then
                for _, c in pairs(constants) do
                    if typeof(c) == "string" and (c:find(":: Adonis ::") or c:find("::Adonis::") or c:find("Kick is not a valid member")) then
                        pcall(hookfunction, obj, newcclosure(function() return nil end))
                        break
                    end
                end
            end
        end
    end
end

local function filterOutput(orig, ...)
    local args = {...}
    local first = args[1]
    if typeof(first) == "string" then
        if first:find(":: Adonis ::") or first:find("Adonis") then
            return
        end
        if first:find("not a valid member of Workspace") then
            return
        end
    end
    return orig(...)
end

local oldPrint = _G.print
_G["print"] = newcclosure(function(...) return filterOutput(oldPrint, ...) end)

local oldWarn = _G.warn
_G["warn"] = newcclosure(function(...) return filterOutput(oldWarn, ...) end)

local renv = getrenv()
if renv.print then
    local oldrenvPrint = renv.print
    renv["print"] = newcclosure(function(...) return filterOutput(oldrenvPrint, ...) end)
end
if renv.warn then
    local oldrenvWarn = renv.warn
    renv["warn"] = newcclosure(function(...) return filterOutput(oldrenvWarn, ...) end)
end

local hooked = {
    Detected = {},
    RemoteSend = {},
    RemoteFire = {}
}

local clientTable = nil

local function scanGCForAdonis()
    for a, b in getgc(true) do
        local obj = (typeof(b) == "table" and b) or (typeof(a) == "table" and a)
        if obj then
            local vars = rawget(obj, "Variables")
            local proc = rawget(obj, "Process")
            if vars and proc then
                clientTable = obj
                return true
            end
        end
    end
    return false
end

local function hookDetected(detFunc)
    if hooked.Detected[detFunc] then return end
    pcall(function()
        hookfunction(detFunc, newcclosure(function(...)
            return false
        end))
        hooked.Detected[detFunc] = true
    end)
end

local function hookRemote(remote)
    if not remote then return end
    if typeof(remote) ~= "table" and typeof(remote) ~= "userdata" then return end

    local send = rawget(remote, "Send")
    if typeof(send) == "function" and not hooked.RemoteSend[send] then
        pcall(function()
            local oldSend = send
            hookfunction(send, newcclosure(function(cmd, ...)
                if typeof(cmd) == "string" then
                    local lower = string.lower(cmd)
                    if lower:find("heartbeat") or lower:find("ping") or lower:find("pong") then
                        return oldSend(cmd, ...)
                    end
                    if lower == "detected" or lower == "kick" or lower == "ban" or lower == "crash" or lower == "anti" then
                        return nil
                    end
                end
                return oldSend(cmd, ...)
            end))
            hooked.RemoteSend[send] = true
        end)
    end

    local fire = rawget(remote, "Fire")
    if typeof(fire) == "function" and not hooked.RemoteFire[fire] then
        pcall(function()
            local oldFire = fire
            hookfunction(fire, newcclosure(function(...)
                local args = {...}
                for _, arg in ipairs(args) do
                    if typeof(arg) == "string" then
                        local lower = string.lower(arg)
                        if lower:find("heartbeat") or lower:find("ping") or lower:find("pong") then
                            return oldFire(...)
                        end
                        if lower == "detected" or lower == "kick" or lower == "ban" or lower == "crash" or lower == "anti" then
                            return nil
                        end
                    end
                end
                return oldFire(...)
            end))
            hooked.RemoteFire[fire] = true
        end)
    end
end

local function hookLocalKick()
    if not LocalPlayer then return end
    local oldKick = LocalPlayer.Kick
    if typeof(oldKick) ~= "function" then return end

    pcall(function()
        hookfunction(oldKick, newcclosure(function(self, msg, ...)
            if typeof(msg) == "string" then
                if msg == "test" then
                    error("Expected ':' not '.' calling member function Kick", 2)
                end
                if msg:find("Adonis") or msg:find("detector") or msg:find("Anti") or msg:find("Not Responding") then
                    return nil
                end
            end
            return oldKick(self, msg, ...)
        end))
    end)
end

local function safeProcessAdonis()
    if not clientTable then
        scanGCForAdonis()
    end

    if clientTable then
        local anti = rawget(clientTable, "Anti")
        if typeof(anti) == "table" then
            local det = rawget(anti, "Detected")
            if typeof(det) == "function" then
                hookDetected(det)
            end
        end

        local mainDet = rawget(clientTable, "Detected")
        if typeof(mainDet) == "function" then
            hookDetected(mainDet)
        end

        local remote = rawget(clientTable, "Remote")
        if typeof(remote) == "table" then
            hookRemote(remote)
        end
    end
end

local function scanReplicatedStorage()
    for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
        if typeof(v) == "userdata" or typeof(v) == "Instance" then
            pcall(function()
                if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") or v:IsA("UnreliableRemoteEvent") then
                    local name = string.lower(v.Name)
                    local parent = string.lower(v.Parent and v.Parent.Name or "")
                    if name:find("adonis") or name:find("anti") or name:find("detect") or parent:find("adonis") then
                        hookRemote(v)
                    end
                end
            end)
        end
    end
end

local running = false
local hooksInstalled = false

local function Start()
    if running then return end
    running = true
    if not hooksInstalled then
        hooksInstalled = true
        hookLocalKick()
        silenceAdonisWarnings()
    end

    task.spawn(function()
        if not running then return end
        safeProcessAdonis()
        scanReplicatedStorage()
    end)

    task.spawn(function()
        while running do
            task.wait(3)
            if not running then break end
            safeProcessAdonis()
            silenceAdonisWarnings()
        end
    end)

    task.spawn(function()
        while running do
            task.wait(5)
            if not running then break end
            scanReplicatedStorage()
        end
    end)

    pcall(function()
        if setthreadidentity then
            setthreadidentity(7)
        else
            setidentity(7)
        end
    end)
end

local function Stop()
    running = false
end

return { Supported = true, Start = Start, Stop = Stop }
