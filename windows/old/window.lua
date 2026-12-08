local loader = require("modules/loader")
local themer = require("modules/themer")
local drawCache = require("modules/drawCache")
local mouse = require("modules/mouse")
local timer = require("modules/timer")

local button = require("windows/objects/button")

local window = {}

function window.new(class, data, defaults)
    data = data or {}
    defaults = defaults or {}

    local self = setmetatable({}, class)

    self.window = data.window or defaults.window or {scale={x=500,y=500}}
    self.window.innerScaleDifference = self.window.innerScaleDifference or {x=30,y=30}
    self.position = data.position or {
        x = loader.screen:sizex() / 2,
        y = loader.screen:sizey() / 2
    }
    self.noTitle = data.noTitle
    if self.noTitle == nil then self.noTitle = false end
    self.zindex = 2
    self.enabled = true
    self.movable = data.movable
    if self.movable == nil then self.movable = true end
    self.titleLabel = love.graphics.newText(loader.fonts.mono_22, data.text)
    self:setTitle(defaults.icon, data.text or "")
    self.canvas = love.graphics.newCanvas(self.window.scale.x, self.window.scale.y)
    self.scale = 1
    self.opacity = 1

    self:updateBox()
    self.objects = {}
    if not self.noTitle then self:addObject(button.new{
        icon = {
            icon = loader.sprites.icons.close,
        },
        interactable = true,
        position = {x=-25, y = 20},
        scale = {x=30, y=30},
        click = function(button)
            button.interactable = false

            self:tweenScale(1, 0.9, 0.1, true)
            self:tweenOpacity(1, 0, 0.1)
        end,
        parent = self,
        anchor = "topright",
        drawAlways = true,
        color = themer.current.windowTitle.closeButton.background,
    }, "close") end

    return self
end

function window:setTitle(icon, text)
    if self.noTitle then return end

    self.icon = icon
    self.titleLabel:set(text)
end

function window:updateBox()
    self.rectangle = {
        {
            x = self.position.x - self.window.scale.x / 2,
            y = self.position.y - self.window.scale.y / 2
        },
        {
            x = self.position.x + self.window.scale.x / 2,
            y = self.position.y + self.window.scale.y / 2
        }
    }
    if self.noTitle then
        self.innerRectangle = {
            {
                x = self.rectangle[1].x + self.window.innerScaleDifference.x/2,
                y = self.rectangle[1].y + self.window.innerScaleDifference.y/2,
            },
            {
                x = self.rectangle[2].x - self.window.innerScaleDifference.x/2,
                y = self.rectangle[2].y - self.window.innerScaleDifference.y/2,
            }
        }
    else
        self.innerRectangle = {
            {
                x = self.rectangle[1].x + self.window.innerScaleDifference.x/2,
                y = self.rectangle[1].y + self.window.innerScaleDifference.y/2 + 25,
            },
            {
                x = self.rectangle[2].x - self.window.innerScaleDifference.x/2,
                y = self.rectangle[2].y - self.window.innerScaleDifference.y/2,
            }
        }
    end
    self.title = {
        self.rectangle[1],
        {
            x = self.rectangle[2].x,
            y = self.rectangle[1].y + 30
        }
    }
end

function window:addObject(object, name)
    self.objects[name] = object
end

function window:withinTitle(position)
    local topLeft = self.title[1]
    local bottomRight = self.title[2]

    return position.x >= topLeft.x
        and position.x <= bottomRight.x
        and position.y >= topLeft.y
        and position.y <= bottomRight.y
end


function window:within(position)
    local topLeft = self.rectangle[1]
    local bottomRight = self.rectangle[2]

    return position.x >= topLeft.x
        and position.x <= bottomRight.x
        and position.y >= topLeft.y
        and position.y <= bottomRight.y
end

function window:move(position)
    self.position = position
    self:updateBox()

    for _, object in pairs(self.objects) do
        if object.updateBox then object:updateBox() end
    end
end

function window:update(dt)
    if not self.enabled then return end

    for _, object in pairs(self.objects) do
        if object.update then object:update() end
    end

    if self.afterUpdate then self:afterUpdate(dt) end
end

function window:drawTitle(rectangle)
    local closeBox = self.closeBox
    local closeButton = self.objects.close

    -- title text
    love.graphics.setColor(themer.current.windowTitle.textColor)
    love.graphics.draw(self.titleLabel, rectangle[1].x + 40, rectangle[1].y + 5)
    love.graphics.setColor(1,1,1,1)
    -- icon
    if self.icon then love.graphics.draw(self.icon, rectangle[1].x + 5, rectangle[1].y + 5, 0, 30/self.icon:getWidth(), 30/self.icon:getHeight()) end
end

function window:drawObjects()
    for i, object in pairs(self.objects) do
        if self.drawMatch and not object.drawAlways then
            if i:find(self.drawMatch) == 1 then
                if object.draw then object:draw() end
            end
        else
            if object.draw then object:draw() end
        end
    end
end

function window:destroy()
    self._garbage = true
end

function window:tweenScale(from, to, time, destroyOnDone)
    from = from or self.scale

    if time <= 0 then
        self.scale = to
        return
    end

    timer.task(time, function()
        self.scale = to
        if destroyOnDone then self:destroy() end
    end, function(progress)
        local amount = math.min(progress / time, 1)
        self.scale = from + (to - from) * amount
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

function window:draw(hover, selected)
    local rectangle = self.rectangle
    local innerRectangle = self.innerRectangle
    local previousCanvas = love.graphics.getCanvas()

    if self.innerCanvas then
        love.graphics.push("all")
        love.graphics.setCanvas(self.innerCanvas.canvas)
        love.graphics.origin()
        love.graphics.clear(0, 0, 0, 0)
        love.graphics.setColor(1, 1, 1, 1)

        if self.drawInner then self:drawInner() end

        love.graphics.pop()
        love.graphics.setCanvas(previousCanvas)
    end

    love.graphics.push("all")
    love.graphics.setCanvas(self.canvas)
    love.graphics.origin()
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.translate(-rectangle[1].x, -rectangle[1].y)

    -- outer rectangle
    if selected then
        love.graphics.setColor(themer.current.windowRectangle.focused)
    else
        love.graphics.setColor(themer.current.windowRectangle.unfocused)
    end
    love.graphics.rectangle("fill", rectangle[1].x, rectangle[1].y, rectangle[2].x - rectangle[1].x, rectangle[2].y - rectangle[1].y)

    -- inner rectangle
    love.graphics.setColor(self.window.fill or {1,1,1,1})
    love.graphics.rectangle("fill", innerRectangle[1].x, innerRectangle[1].y, innerRectangle[2].x - innerRectangle[1].x, innerRectangle[2].y - innerRectangle[1].y)

    -- title
    if not self.noTitle then self:drawTitle(rectangle) end

    if self.innerCanvas then
        love.graphics.setColor(1,1,1,1)
        love.graphics.draw(self.innerCanvas.canvas, innerRectangle[1].x, innerRectangle[1].y)
    end

    self:drawObjects()

    love.graphics.pop()
    love.graphics.setCanvas(previousCanvas)

    local canvas = self.canvas
    drawCache:add(self.zindex, function()
        love.graphics.setColor(1, 1, 1, self.opacity or 1)
        love.graphics.draw(canvas, self.position.x - self.window.scale.x/2*self.scale, self.position.y - self.window.scale.y/2*self.scale, 0, self.scale, self.scale)
        love.graphics.setColor(1,1,1,1)
    end)
end

return window