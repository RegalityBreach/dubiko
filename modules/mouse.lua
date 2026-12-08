local drawCache = require("modules/drawCache")

local mouse = {}
mouse.status = "idle"
mouse.restricted = false

function mouse:gamePosition(screen)
    local mouseX, mouseY = love.mouse.getPosition()
    -- Share one game position and button state across all scopes.
    return screen:toGame({x=mouseX,y=mouseY})
end

function mouse:setHologram(hologram)
    self.hologram = hologram
end

function mouse:init()
    self.doubleClickWindow = 0.2
    self.clickType = "regular"

    function love.mousepressed(x, y, button)
        if button ~= 1 then return end

        local now = love.timer.getTime()

        if self.lastPressTime and now - self.lastPressTime <= self.doubleClickWindow then
            -- double click
            self.lastPressTime = nil
            self.clickType = "double"
        else
            self.lastPressTime = now
            self.clickType = "regular"
        end
    end
end

function mouse:draw()
    if self.hologram and not mouse.restricted then
        drawCache:add(4, function()
            local hologram = self.hologram
            if not hologram then return end

            local position = hologram.position
            local pixelScale = hologram.pixelScale
            local originalScale = {x=hologram.icon:getWidth(),y=hologram.icon:getHeight()}
            local scale = {x=pixelScale.x/originalScale.x, y=pixelScale.y/originalScale.y}

            love.graphics.setColor(1, 1, 1, 0.5)
            love.graphics.draw(hologram.icon, position.x - originalScale.x*scale.x/2, position.y - originalScale.y*scale.y/2, 0, scale.x, scale.y)
            love.graphics.setColor(1,1,1,1)
        end)
    end
end

function mouse:update(dt, screen)
    if self.hologram then
        local position = self:gamePosition(screen)

        self.hologram.position = position
    end
end

return mouse