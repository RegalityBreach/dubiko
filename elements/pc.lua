local loader = require("modules/loader")
local layout = require("modules/layout/layout")
local element = require("elements/element")
local wintoes = require("modules/os/wintoes")

local pc = {}
pc.model = {
    name = "Dubiko PC"
}
pc.window = "pcDevice"
pc.__index = pc
setmetatable(pc, {__index = element})

function pc.new(data)
    local self = element.new(pc, data, {
        sprite = loader.sprites.elements.pc,
        name = "PC"..layout:nOf(pc.model.name)
    })

    self.os = wintoes.new()
    self:label("model", self.model.name)
    self:label("name", self.name)

    return self
end

return pc