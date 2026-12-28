local HttpService = game:GetService("HttpService")
local SaveManager = {}
function SaveManager:SetLibrary(library)
    self.Library = library
end
function SaveManager:SetFolder(folder)
    self.Folder = folder
end
function SaveManager:SetIgnoreIndexes(indexes)
    self.IgnoreIndexes = indexes
end
function SaveManager:IgnoreThemeSettings()
    return true
end
function SaveManager:BuildConfigSection()
    return true
end
function SaveManager:LoadAutoloadConfig()
    return true
end
function SaveManager:SaveJSON(data)
    local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data or {})
    if ok then return encoded, true end
    return "{}", false, encoded
end
function SaveManager:LoadJSON(data)
    local ok, decoded = pcall(HttpService.JSONDecode, HttpService, data or "{}")
    if ok then return true, decoded end
    return false, decoded
end
return SaveManager
