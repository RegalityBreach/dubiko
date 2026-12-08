
local object = require("windows/objects/object")

local label = setmetatable({}, {__index = object})
label.__index = label

function label.new(data)
    local self = object.new(data)

    setmetatable(self, label)

    self.text = data.text or ""
    self.font = data.font or love.graphics.getFont()
    self.color = data.color or {1, 1, 1, 1}
    self.offset = data.offset or {x = 0, y = 0}

    self.textInstance = love.graphics.newText(self.font, self.text)

    return self
end

function label:draw()
    if not self.center then return end

    local x = self.center.x + self.position.x + self.offset.x
    local y = self.center.y + self.position.y + self.offset.y

    love.graphics.setColor(self.color)

    love.graphics.draw(
        self.textInstance,
        x - self.textInstance:getWidth() / 2,
        y - self.textInstance:getHeight() / 2
    )

    love.graphics.setColor(1, 1, 1, 1)
end

function label:setText(text)
    self.text = text
    self.textInstance:set(text)
end

function label:setColor(color)
    self.color = color
end

return label
