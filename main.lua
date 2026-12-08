local loader = require("modules/loader")
local themer = require("modules/themer")
local layout = require("modules/layout/layout")
local windowLayout = require("modules/layout/windowLayout")
local mouse = require("modules/mouse")
local elements = require("elements/elements")
local drawCache = require("modules/drawCache")
local windowList = require("windows/list")

loader.draw = function()
	mouse:draw()
	layout:draw()
end

love.window.setFullscreen(true)

loader:load()
layout:addElement(elements.pc.new({ position = { x = 100, y = 100 } }))
layout:addElement(elements.pc.new({ position = { x = 300, y = 100 } }))
mouse:init()
themer:apply("default")
windowList:loadWindows()
windowLayout:add(windowList:get("hotbar").new({}))
