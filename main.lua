local loader = require("modules/loader")
local themer = require("modules/themer")
local windowLayout = require("modules/layout/windowLayout")
local windowList = require("windows/list")

loader:switchTo("menu")
windowLayout:add(windowList:get("hotbar").new({}))
