local loader = require("modules/loader")
local layout = require("modules/layout/layout")
local element = require("elements/element")

local router = {}
router.model = {
    name = "SINCORP Router v1"
}
router.__index = router
setmetatable(router, {__index = element})

function router.new(data)
    local self = element.new(router, data, {
        sprite = loader.sprites.elements.router,
        name = "Router"..layout:nOf(router.model.name)
    })

    self:label("model", self.model.name)
    self:label("name", self.name)

    return self
end

return router