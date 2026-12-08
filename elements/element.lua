local loader = require("modules/loader")
local timer = require("modules/timer")
local drawCache = require("modules/drawCache")

local element = {}
element.__index = element

function element.new(class, data, defaults)
    data = data or {}
    defaults = defaults or {}

    local self = setmetatable({}, class)

    self.sprite = data.sprite or defaults.sprite
    self.position = data.position or {
        x = loader.screen:sizex() / 2,
        y = loader.screen:sizey() / 2
    }
    self:setRenderScale(data.renderScale or 100)
    self.ogRenderScale = data.renderScale or 100
    self.name = data.name or defaults.name
    self.enabled = true
    self.labels = {}

    return self
end

function element:setRenderScale(renderScale)
    self.renderScale = renderScale
    self:updateScale()
end

function element:updateScale()
    self.scale = {
        x = self.renderScale / self.sprite:getWidth(),
        y = self.renderScale / self.sprite:getHeight()
    }
    self.pixelScale = {
        x = self.sprite:getWidth() * self.scale.x,
        y = self.sprite:getHeight() * self.scale.y
    }
    self.box = {
        {
            x = self.position.x - self.pixelScale.x / 2,
            y = self.position.y - self.pixelScale.y / 2
        },
        {
            x = self.position.x + self.pixelScale.x / 2,
            y = self.position.y + self.pixelScale.y / 2
        },
    }
end

function element:tweenRenderScale(from, to, time)
    from = from or self.renderScale

    if time <= 0 then
        self:setRenderScale(to)
        return
    end

    timer.task(time, function()
        self:setRenderScale(to)
    end, function(progress)
        local amount = math.min(progress / time, 1)
        self:setRenderScale(from + (to - from) * amount)
    end)
end

function element:within(position)
    local topLeft = self.box[1]
    local bottomRight = self.box[2]

    return position.x >= topLeft.x
        and position.x <= bottomRight.x
        and position.y >= topLeft.y
        and position.y <= bottomRight.y
end

function element:move(position)
    self.position = position
    self:updateScale()
end

function element:label(name, text)
    local label = love.graphics.newText(loader.fonts.mono_16, text)
    table.insert(self.labels, {
        instance = label,
        name = name
    })
end

function element:drawLabel(zindex)
    zindex = zindex or 1
    local padding = 3
    local gap = 1
    local y = self.position.y + self.pixelScale.y / 2

    for _, value in ipairs(self.labels) do
        local label = value.instance
        local width = label:getWidth()
        local height = label:getHeight()
        local x = self.position.x - width / 2
        local labelY = y + padding

        drawCache:add(zindex, function()
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.rectangle("fill", x - padding, y, width + padding * 2, height + padding * 2)
        end)
        drawCache:add(zindex, function()
            love.graphics.setColor(0, 0, 0, 1)
            love.graphics.draw(label, x, labelY)
        end)

        y = y + height + padding * 2 + gap
    end
end

function element:draw(hover, selected, zindex)
    zindex = zindex or 1
    local position = self.position or {x = 0, y = 0}
    local offset = {
        x = position.x - self.pixelScale.x / 2,
        y = position.y - self.pixelScale.y / 2
    }

    if selected then
        local box = self.box
        drawCache:add(zindex, function()
            love.graphics.setColor(0, 0.5, 1, 0.25)
            love.graphics.rectangle("fill", box[1].x, box[1].y, box[2].x - box[1].x, box[2].y - box[1].y)
        end)
    end

    local sprite = self.sprite
    local scale = self.scale
    drawCache:add(zindex, function()
        if hover or selected then
            love.graphics.setColor(0.8, 0.8, 1, 1)
        else
            love.graphics.setColor(1, 1, 1, 1)
        end
        love.graphics.draw(sprite, offset.x, offset.y, 0, scale.x, scale.y)
    end)

    self:drawLabel(zindex)
    drawCache:add(zindex, function()
        love.graphics.setColor(1, 1, 1, 1)
    end)
end

return element