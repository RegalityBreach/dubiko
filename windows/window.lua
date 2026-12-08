local themer = require("modules/themer")
local loader = require("modules/loader")
local mouse = require("modules/mouse")
local timer = require("modules/timer")
local button = require("windows/objects/button")

local window = {}
window.__index = window

function window.new(properties, class)
    local self = setmetatable({}, class or window)
    self.extents = {}
    self.objects = {}
    self.renderScale = 0.9
    self.opacity = 0

    -- zindex
    self.zindex = properties.zindex or 2

    -- positioning
    self.noTitle = properties.noTitle == true
    self.padding = properties.padding or (self.noTitle and 10 or 30)
    self.titleMargin = properties.titleMargin or 5
    self:setBodyDimensions{
        scale = properties.scale or {x=700,y=500},
        position = properties.position or {
            x=loader.screen:sizex()/2,
            y=loader.screen:sizey()/2
        } -- default position (center of screen)
    }
    self:setContentDimensions{
        scale = self.scale,
        position = self.position,
        padding = self.padding,
        titleScaleY = self.noTitle and 0 or 25,
    }

    -- styling
    self:applyStyle(properties.style or "regular")
    
    -- title
    self.titleLabel = love.graphics.newText(loader.fonts.mono_22, "")
    self:setTitle(properties.icon, properties.title or "")

    -- the canvases
    self.canvas = love.graphics.newCanvas(self.scale.x, self.scale.y)
    self.content = love.graphics.newCanvas(self.contentScale.x, self.contentScale.y)

    if not self.noTitle then
        self:addObject(button.new{
            icon = {
                icon = loader.sprites.icons.close,
                iconPixelScale = {x = 30, y = 30},
                center = true
            },
            position = {x = self.scale.x - 20, y = 20},
            scale = {x = 30, y = 30},
            color = themer.current.windowTitle.closeButton.background,
            click = function()
                self:tweenScale(1, 0.9, 0.1, true)
                self:tweenOpacity(1, 0, 0.1)
            end
        }, "_close")
    end

    -- enable it
    self.enabled = properties.enabled
    self.movable = properties.movable

    if self.enabled == nil then self.enabled = true end
    if self.movable == nil then self.movable = true end

    self:tweenScale(nil, 1, 0.1)
    self:tweenOpacity(nil, 1, 0.1)

    return self
end

function window:applyStyle(style)
    self.style = themer.current.windows[style]
end

function window:setTitle(icon, text)
    self.icon = icon
    self.titleLabel:set(text or self.titleLabel:get())
end

function window:connectElement(element)
    self.element = element
end

function window:addObject(object, name)
    object.parent = object.parent or self

    if name then
        self.objects[name] = object
    else
        table.insert(self.objects, object)
    end
end

function window:withinTitle(position)
    local bodyTopLeft = self.extents.body[1]
    local titleTopLeft = self.extents.title[1]
    local titleBottomRight = self.extents.title[2]
    local localX = position.x - bodyTopLeft.x
    local localY = position.y - bodyTopLeft.y

    return localX >= titleTopLeft.x
        and localX <= titleBottomRight.x
        and localY >= titleTopLeft.y
        and localY <= titleBottomRight.y
end

function window:within(position)
    local topLeft = self.extents.body[1]
    local bottomRight = self.extents.body[2]

    return position.x >= topLeft.x
        and position.x <= bottomRight.x
        and position.y >= topLeft.y
        and position.y <= bottomRight.y
end

function window:setBodyDimensions(data)
    self.scale = data.scale or self.scale
    self.position = data.position or self.position

    local position = self.position
    local halfScale = {x=self.scale.x/2,y=self.scale.y/2}

    body = {
        [1] = {
            x=position.x - halfScale.x,
            y=position.y - halfScale.y
        },
        [2] = {
            x=position.x + halfScale.x,
            y=position.y + halfScale.y
        }
    }

    self.extents.body = body
end

function window:setContentDimensions(data)
    local scale = data.scale or self.scale
    local padding = data.padding or self.padding
    local titleScaleY = data.titleScaleY or self.titleScaleY or 0

    local contentScale = {
        x=scale.x-padding,
        y=scale.y-padding-titleScaleY
    }
    local halfContentScale = {
        x=contentScale.x/2,
        y=contentScale.y/2
    }

    local position = data.position or self.position
    local contentPosition = {
        x=position.x,
        y=position.y+titleScaleY/2
    }

    content = {
        [1] = {
            x=contentPosition.x - halfContentScale.x,
            y=contentPosition.y - halfContentScale.y
        },
        [2] = {
            x=contentPosition.x + halfContentScale.x,
            y=contentPosition.y + halfContentScale.y
        },
    }
    title = {
        [1] = {x=0,y=0},
        [2] = {
            x = self.scale.x,
            y = titleScaleY + padding/2
        }
    }

    self.extents.content = content
    self.extents.title = title
    self.contentScale = contentScale
    self.contentPosition = contentPosition
    self.titleScaleY = titleScaleY
end

function window:move(position)
    self.position = position
    self:setBodyDimensions{}
    self:setContentDimensions{}
end

function window:destroy()
    self._garbage = true
end

function window:tweenScale(from, to, time, destroyOnDone)
    from = from or self.renderScale

    if time <= 0 then
        self.renderScale = to
        return
    end

    timer.task(time, function()
        self.renderScale = to
        if destroyOnDone then self:destroy() end
    end, function(progress)
        local amount = math.min(progress / time, 1)
        self.renderScale = from + (to - from) * amount
    end)
end

function window:tweenOpacity(from, to, time, destroyOnDone)
    from = from or self.opacity

    if time <= 0 then
        self.opacity = to
        return
    end

    timer.task(time, function()
        self.opacity = to
        if destroyOnDone then self:destroy() end
    end, function(progress)
        local amount = math.min(progress / time, 1)
        self.opacity = from + (to - from) * amount
    end)
end

function window:update(dt)
    if not self.enabled then return end

    local mousePosition = mouse:gamePosition(loader.screen)
    local bodyTopLeft = self.extents.body[1]
    local contentTopLeft = self.extents.content[1]

    for name, object in pairs(self.objects) do
        if object.visible ~= false and object.update then
            local origin = type(name) == "string" and name:sub(1, 1) == "_"
                and bodyTopLeft or contentTopLeft
            object:update(dt, {
                x = mousePosition.x - origin.x,
                y = mousePosition.y - origin.y
            })
        end
    end
end

function window:draw(selected)
    local previousCanvas = love.graphics.getCanvas()

    local position = self.position
    local scale = self.scale
    local contentScale = self.contentScale
    local renderScale = self.renderScale
    local halfScale = {x = scale.x / 2, y = scale.y / 2}
    local bodyTopLeft = self.extents.body[1]
    local contentTopLeft = self.extents.content[1]
    local contentOffset = {
        x = contentTopLeft.x - bodyTopLeft.x,
        y = contentTopLeft.y - bodyTopLeft.y
    }

    -- Render the content canvas.
    love.graphics.push("all")
    love.graphics.setCanvas(self.content)
    love.graphics.origin()

    love.graphics.setColor(self.contentColor or self.style.content)
    love.graphics.rectangle("fill", 0, 0, contentScale.x, contentScale.y)
    love.graphics.setColor(1, 1, 1, 1)

    if self.drawContent then self:drawContent() end

    for name, object in pairs(self.objects) do
        local isPrivate = type(name) == "string" and name:sub(1, 1) == "_"
        if not isPrivate and object.visible ~= false and object.draw then
            object:draw()
        end
    end

    -- Reset canvas
    love.graphics.pop()
    love.graphics.setCanvas(previousCanvas)

    -- Composite content and title onto the outer canvas.
    love.graphics.push("all")
    love.graphics.setCanvas(self.canvas)
    love.graphics.origin()

    local rectangleColor = self.style.body.selected
    if not selected then rectangleColor = self.style.body.unselected end
    love.graphics.setColor(rectangleColor)
    love.graphics.rectangle("fill", 0, 0, scale.x, scale.y)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(self.content, contentOffset.x, contentOffset.y)

    if self.style.border then
        love.graphics.setColor(self.style.border)
        love.graphics.setLineWidth(1)
        love.graphics.rectangle("line", 0.5, 0.5, scale.x - 1, scale.y - 1)
    end

    if not self.noTitle then
        love.graphics.setColor(themer.current.windowTitle.textColor)
        love.graphics.draw(self.titleLabel, 35 + self.titleMargin, self.titleMargin)
        if self.icon then
            love.graphics.draw(
                self.icon,
                self.titleMargin,
                self.titleMargin,
                0,
                self.padding / self.icon:getWidth(),
                self.padding / self.icon:getHeight()
            )
        end
        love.graphics.setColor(1, 1, 1, 1)
        self.objects._close:draw()
    end

    love.graphics.pop()
    love.graphics.setCanvas(previousCanvas)

    -- Draw the completed window with its animation state.
    love.graphics.setColor(1, 1, 1, self.opacity)
    love.graphics.draw(
        self.canvas,
        position.x - halfScale.x * renderScale,
        position.y - halfScale.y * renderScale,
        0,
        renderScale,
        renderScale
    )
    love.graphics.setColor(1, 1, 1, 1)
end

return window