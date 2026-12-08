local window = require("windows/window")
local loader = require("modules/loader")
local mouse = require("modules/mouse")
local layout = require("modules/layout")
local timer = require("modules/timer")

local button = require("windows/objects/button")
local label = require("windows/objects/label")
local innerCanvas = require("windows/objects/innerCanvas")

local elements = {}
elements.__index = elements
setmetatable(elements, {__index = window})

function elements.new(data)
    data.noTitle = true
    data.movable = false

    local self = window.new(elements, data, {
        window = {
            scale = {x=1920,y=300},
            fill = {1,1,1,1},
            innerScaleDifference = {x=10,y=10}
        },
    })

    self.innerCanvas = innerCanvas.new{
        x = self.innerRectangle[2].x - self.innerRectangle[1].x,
        y = self.innerRectangle[2].y - self.innerRectangle[1].y
    }
    self.innerCanvas:setPage("main")
    self.drawMatch = "main"

    self:addObject(label.new{
        position = {x=58, y=20},
        text = "Elements",
        font = loader.fonts.mono_18,
        parent = self,
        anchor = "topleft",
        color = {0, 0, 0, 1},
        drawAlways = true
    }, "main_categoryButtons_title")
    self:addObject(button.template("square_small", {
        position = {x=50,y=75},
        label = {
            font = loader.fonts.mono_12,
            text = "Devices"
        },
        icon = {icon = loader.sprites.elements.pc},
        parent = self,
        anchor = "topleft",
        click = function()
            self.innerCanvas:setPage("pcs")
            self.drawMatch = "pcs"
        end,
        drawAlways = true
    }), "main_categoryButton_pc")

    -- the objects
    self:addObject(label.new{
        position = {x=458, y=20},
        text = "PCs",
        font = loader.fonts.mono_18,
        parent = self,
        anchor = "topleft",
        color = {0, 0, 0, 1},
    }, "pcs_title1")
    self:addObject(button.template("square_small", {
        position = {x=470,y=75},
        label = {
            font = loader.fonts.mono_12,
            text = "Dubiko PC"
        },
        icon = {icon = loader.sprites.elements.pc},
        parent = self,
        anchor = "topleft",
        click = function()
            loader:startPlace("pc", loader.sprites.elements.pc)
        end,
    }), "pcs_1")

    return self
end

function elements:drawInner()
    love.graphics.setColor(0.95,0.95,0.95,1)
    love.graphics.rectangle("fill", 5, 5, 400, 280)
    love.graphics.rectangle("fill", 420, 5, 500, 280)
    love.graphics.setColor(1,1,1,1)
end

return elements