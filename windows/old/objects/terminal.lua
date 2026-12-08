local loader = require("modules/loader")

local terminal = {}
terminal.__index = terminal

function terminal.new()
    local self = setmetatable({}, terminal)

    self.terminalText = love.graphics.newText(loader.fonts.mono_18, "")

    return self
end

function terminal:draw(element, maxy)
    local os = element and element.os

    if os then
        self.terminalText:set("")

        local text = ""
        local backlog = os:getTerminalEntries(element.name)

        if not backlog then backlog = {} end

        for _, entry in ipairs(backlog) do
            text = text..entry.."\n"
        end

        self.terminalText:set(text)
        
        if maxy and self.terminalText:getHeight() > maxy then
            love.graphics.draw(self.terminalText, 0, maxy - self.terminalText:getHeight())
        else
            love.graphics.draw(self.terminalText, 0, 0)
        end
    end
end

return terminal