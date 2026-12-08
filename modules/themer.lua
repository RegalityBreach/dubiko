local themer = {}
themer.themes = {}

function themer:loadThemes()
    local themeFiles = love.filesystem.getDirectoryItems("themes")
    for _, file in ipairs(themeFiles) do
        if file:sub(-4) == ".lua" then
            local themeName = file:sub(1, -5)
            local themePath = "themes/" .. themeName
            local success, theme = pcall(require, themePath)
            if success and type(theme) == "table" then
                self.themes[themeName] = theme
            else
                print("Failed to load theme:", themeName)
            end
        end
    end
end

function themer:apply(themeName)
    local theme = self.themes[themeName]

    if theme then
        if theme.background then love.graphics.setBackgroundColor(theme.background) end
        themer.current = theme
    else
        print("Theme not found:", themeName)
    end
end

return themer