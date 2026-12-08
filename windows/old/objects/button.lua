local object = require("windows/objects/object")
local mouse = require("modules/mouse")
local loader = require("modules/loader")
local themer = require("modules/themer")
local essentials = require("modules/essentials")

local button = setmetatable({}, {__index = object})
button.__index = button

local templates = {
    square = {
        scale = {x = 150, y = 150},
        label = {
            offset = {x = 0, y = 60},
            color = {0, 0, 0, 1}
        },
        icon = {
            center = true,
            offset = {x = 0, y = -10},
            iconPixelScale = {x = 120, y = 120}
        },
        color = {
            default = {0.95, 0.95, 0.95, 1},
            hover = {0.8, 0.8, 0.8, 1}
        },
    },
    square_small = {
        scale = {x = 75, y = 75},
        label = {
            offset = {x = 0, y = 27},
            color = {0, 0, 0, 1}
        },
        icon = {
            center = true,
            offset = {x = 0, y = -5},
            iconPixelScale = {x = 60, y = 60}
        },
        color = {
            default = {0.95, 0.95, 0.95, 1},
            hover = {0.8, 0.8, 0.8, 1}
        },
    },
    regular = {
        scale = {x = 150, y = 50},
        label = {
            offset = {x = 0, y = 0},
            color = {0, 0, 0, 1}
        },
        color = {
            default = {0.95, 0.95, 0.95, 1},
            hover = {0.8, 0.8, 0.8, 1}
        },
    }
}

function button.template(name, values)
    local template = templates[name]

    if not template then
        return nil
    end

    template = essentials:deepclone(template)

    local function apply(target, overrides)
        for k, v in pairs(overrides) do
            if type(v) == "table" and type(target[k]) == "table" then
                apply(target[k], v)
            else
                target[k] = v
            end
        end
    end

    if values then
        apply(template, values)
    end

    return button.new(template)
end

function button.new(data)
    local self = object.new(data)

    setmetatable(self, button)

    data.icon = data.icon or {}
    self.icon = {
        icon = data.icon.icon,
        iconPixelScale = data.icon.iconPixelScale or {x=30, y=30},
        center = data.icon.center,
        offset = data.icon.offset
    }
    if data.label and data.label.text then
        self.labelInstance = love.graphics.newText(data.label.font, data.label.text)
        self.label = data.label
    end
    self.color = data.color or {default={1,1,1,1}}
    self.color.current = self.color.default or {1,1,1,1}
    self.click = data.click

    return self
end

function button:hover()
    if not self.color.hover then return end
    self.color.current = self.color.hover
end

function button:endHover()
    self.color.current = self.color.default
end

function button:draw()
    local box = self.box
    local icon = self.icon.icon
    local label = self.label
    local iconPixelScale = self.icon.iconPixelScale
    local x, y = self.center.x + self.position.x, self.center.y + self.position.y

    love.graphics.setColor(self.color.current)

    love.graphics.rectangle(
        "fill",
        box[1].x,
        box[1].y,
        box[2].x - box[1].x,
        box[2].y - box[1].y
    )

    love.graphics.setColor(1, 1, 1, 1)

    if icon then
        local position = {
            x=box[1].x,
            y=box[1].y
        }
        local scale = {
            x = iconPixelScale.x / icon:getWidth(),
            y = iconPixelScale.y / icon:getHeight()
        }

        if self.icon.center then
            position = {
                x = x - icon:getWidth()*scale.x/2,
                y = y - icon:getHeight()*scale.y/2
            }
        end

        if self.icon.offset then
            position.x = position.x + self.icon.offset.x
            position.y = position.y + self.icon.offset.y
        end

        love.graphics.draw(
            icon,
            position.x,
            position.y,
            0,
            scale.x,
            scale.y
        )
    end

    if label then
        local offset = label.offset or {x=0,y=0}

        love.graphics.setColor(label.color or {1,1,1,1})
        love.graphics.draw(self.labelInstance, x + offset.x - self.labelInstance:getWidth()/2, y + offset.y - self.labelInstance:getHeight()/2)
        love.graphics.setColor(1,1,1,1)
    end
end

return button
