local window = require("windows/window")
local loader = require("modules/loader")

local button = require("windows/objects/button")
local terminal = require("windows/objects/terminal")
local innerCanvas = require("windows/objects/innerCanvas")

local pcInterface = {}
pcInterface.__index = pcInterface
setmetatable(pcInterface, {__index = window})

function pcInterface.new(data)
    data.text = data.elementName

    local self = window.new(pcInterface, data, {
        window = {
            scale = {x=1000,y=750},
            fill = {0,0,0,1},
        },
        icon = loader.sprites.icons.sebastian_prompt,
    })

    self.innerCanvas = innerCanvas.new{
        x = self.innerRectangle[2].x - self.innerRectangle[1].x,
        y = self.innerRectangle[2].y - self.innerRectangle[1].y
    }
    self.innerCanvas:setPage("start")

    self.drawMatch = "start"

    self:addObject(terminal.new{

    }, "terminal")
    self:addObject(button.template("square", {
        position = {x=100,y=125},
        label = {
            font = loader.fonts.mono_22,
            text = "Prompt"
        },
        icon = {icon = loader.sprites.icons.sebastian_prompt},
        parent = self,
        anchor = "topleft",
        click = function()
            self.objects.back.drawAlways = true
            self.innerCanvas:setPage("terminal")
            self.drawMatch = "terminal"
            self:setTitle(loader.sprites.icons.sebastian_prompt, data.elementName.." ~ Wintoes Command Prompt")
        end,
    }), "start_pageTerminal")
    self:addObject(button.template("regular", {
        position = {x=-100,y=-50},
        label = {
            font = loader.fonts.mono_20,
            text = "Back"
        },
        parent = self,
        anchor = "bottomright",
        click = function()
            self.objects.back.drawAlways = false
            self.innerCanvas:setPage("start")
            self.drawMatch = "start"
            self:setTitle(loader.sprites.icons.sebastian_prompt, data.elementName)
        end,
        drawAlways = false,
    }), "back")

    return self
end

function pcInterface:drawTerminal()
    self.window.fill = {0,0,0,1}
    self.objects.terminal:draw(self.element, self.innerCanvas.scale.y)
end

function pcInterface:drawStart()
    self.window.fill = {1,1,1,1}
end

function pcInterface:drawInner()
    self.innerCanvas:draw{
        terminal = function()
            self:drawTerminal()
        end,
        start = function()
            self:drawStart()
        end
    }
end

return pcInterface