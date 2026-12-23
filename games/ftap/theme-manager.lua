local ThemeManager = {}
function ThemeManager:SetLibrary(library)
    self.Library = library
end
function ThemeManager:Start()
    return true
end
return ThemeManager
