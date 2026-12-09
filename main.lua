local loader = require("modules/loader")
local themer = require("modules/themer")
local windowLayout = require("modules/layout/windowLayout")
local windowList = require("windows/list")

loader:load()
themer:apply("default")
windowLayout:add(windowList:get("hotbar").new({}))
loader:switchTo("menu")
