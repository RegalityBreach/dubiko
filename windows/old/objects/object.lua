local mouse = require("modules/mouse")
local loader = require("modules/loader")

local object = {}
object.__index = object

function object.new(data)
    local self = setmetatable({}, object)

    self.position = data.position or {x=0, y=0}
    self.scale = data.scale or {x=0, y=0}

    self.parent = data.parent
    self.anchor = data.anchor
    self.interactable = data.interactable ~= false
    self.customUpdate = data.update
    self.objects = {}
    self.lastHover = false
    self.lastClick = false
    self.drawAlways = data.drawAlways

    self:updateBox()

    return self
end

function object:addObject(object, name)
    self.objects[name] = object
end


local anchors = {
    center      = {x =  0, y =  0},
    top         = {x =  0, y = -1},
    bottom      = {x =  0, y =  1},
    left        = {x = -1, y =  0},
    right       = {x =  1, y =  0},
    topleft     = {x = -1, y = -1},
    topright    = {x =  1, y = -1},
    bottomleft  = {x = -1, y =  1},
    bottomright = {x =  1, y =  1}
}

function object:updateBox()
    local center = {
        x = self.position.x,
        y = self.position.y
    }

    if self.parent then
        local parentPosition = self.parent.position
        local parentScale = self.parent.window.scale
        local anchor = anchors[self.anchor]

        if anchor then
            self.center = {
                x = parentPosition.x + parentScale.x / 2 * anchor.x,
                y = parentPosition.y + parentScale.y / 2 * anchor.y
            }
        end

        if self.center then
            center.x = self.center.x + center.x
            center.y = self.center.y + center.y
        end
    end

    self.box = {
        {
            x = center.x - self.scale.x / 2,
            y = center.y - self.scale.y / 2
        },
        {
            x = center.x + self.scale.x / 2,
            y = center.y + self.scale.y / 2
        }
    }
end


function object:within(position)
    local topLeft = self.box[1]
    local bottomRight = self.box[2]

    return position.x >= topLeft.x
        and position.x <= bottomRight.x
        and position.y >= topLeft.y
        and position.y <= bottomRight.y
end

function object:update(dt)
    if not self.interactable then return end

    if self.customUpdate then
        self:customUpdate(dt)
    end

    for _, object in pairs(self.objects) do
        if object.update then object:update() end
    end

    local mouseDown = love.mouse.isDown(1)

    if self:within(mouse:gamePosition(loader.screen)) then
        if self.hover and not self.lastHover then self:hover() end
        self.lastHover = true

        if mouseDown then
            if self.click and not self.lastClick and mouse.status ~= "drag" then
                self.lastClick = true
                self:click()
            end
        else
            self.lastClick = false
        end
    else
        if self.lastHover and self.endHover then self:endHover() end
        self.lastHover = false
        if not mouseDown then self.lastClick = false end
    end
end

function object:draw()
    -- Override in subclasses
end

return object
