local object = require("windows/objects/object")
local loader = require("modules/loader")

local terminal = {}
terminal.__index = terminal
setmetatable(terminal, {__index = object})

function terminal.new(properties)
    properties = properties or {}
    local self = object.new(properties, terminal)

    self.element = properties.element
    self.font = properties.font or loader.fonts.mono_18
    self.color = properties.color or {1, 1, 1, 1}
    self.terminalText = love.graphics.newText(self.font, "")

    return self
end

function terminal:setElement(element)
    self.element = element
end

function terminal:draw(element, maxHeight)
    element = element or self.element or (self.parent and self.parent.element)
    local os = element and element.os
    if not os or not os.getTerminalEntries then return end

    local entries = os:getTerminalEntries(element.name) or {}
    local lines = {}
    for index, entry in ipairs(entries) do
        lines[index] = entry
    end
    self.terminalText:set(table.concat(lines, "\n") .. (#lines > 0 and "\n" or ""))

    local topLeft = self.extents.body[1]
    local height = maxHeight or self.scale.y
    local y = topLeft.y
    if height > 0 and self.terminalText:getHeight() > height then
        y = topLeft.y + height - self.terminalText:getHeight()
    end

    love.graphics.setColor(self.color)
    love.graphics.draw(self.terminalText, topLeft.x, y)
    love.graphics.setColor(1, 1, 1, 1)
end

return terminal