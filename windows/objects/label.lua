local object = require("windows/objects/object")

local label = {}
label.__index = label
setmetatable(label, {__index = object})

function label.new(properties)
    properties = properties or {}
    local self = object.new(properties, label)

    self.text = properties.text or ""
    self.font = properties.font or love.graphics.getFont()
    self.color = properties.color or {1, 1, 1, 1}
    self.offset = properties.offset or {x = 0, y = 0}
    self.textInstance = love.graphics.newText(self.font, self.text)

    return self
end

function label:draw()
    local text = self.textInstance
    love.graphics.setColor(self.color)
    love.graphics.draw(
        text,
        self.position.x + self.offset.x - text:getWidth() / 2,
        self.position.y + self.offset.y - text:getHeight() / 2
    )
    love.graphics.setColor(1, 1, 1, 1)
end

function label:setText(text)
    self.text = text or ""
    self.textInstance:set(self.text)
end

function label:setColor(color)
    self.color = color
end

return label