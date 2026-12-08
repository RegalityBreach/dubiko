local screen = require("modules/screen")
local themer = require("modules/themer")
local layout = require("modules/layout/layout")
local windowLayout = require("modules/layout/windowLayout")
local timer = require("modules/timer")
local mouse = require("modules/mouse")
local drawCache = require("modules/drawCache")
local inputter = require("modules/inputter")
local windowList = require("windows/list")

local loader = {}

local function loadSprites(path)
    local sprites = {}
    local files = love.filesystem.getDirectoryItems(path)
    table.sort(files)

    for _, file in ipairs(files) do
        local filePath = path .. "/" .. file
        local fileInfo = love.filesystem.getInfo(filePath)

        if fileInfo.type == "directory" then
            sprites[file] = loadSprites(filePath)
        elseif file:match("%.png$") then
            local name = file:match("^(.*)%.png$")
            local image = love.graphics.newImage(filePath)
            image:setFilter("nearest")
            sprites[name] = image
        end
    end

    return sprites
end

function loader:loadSprites()
    self.sprites = loadSprites("assets/sprites")
end

function loader:loadFonts()
    self.fonts = {
        mono_12 = love.graphics.newFont("assets/fonts/NotoSansMono-Regular.ttf", 12),
        mono_16 = love.graphics.newFont("assets/fonts/NotoSansMono-Regular.ttf", 16),
        mono_18 = love.graphics.newFont("assets/fonts/NotoSansMono-Regular.ttf", 18),
        mono_20 = love.graphics.newFont("assets/fonts/NotoSansMono-Regular.ttf", 20),
        mono_22 = love.graphics.newFont("assets/fonts/NotoSansMono-Regular.ttf", 22)
    }
end

function loader:startPlace(element, icon)
    mouse.status = "placing"
    mouse.restricted = true
    mouse:setHologram{
        position = {x=0,y=0},
        pixelScale = {x=100,y=100},
        icon = icon
    }
    self.waitingElement = element
end

function loader:place(mousePosition)
    local element = self.waitingElement
    self.waitingElement = nil

    local elements = require("elements/elements")

    mouse:setHologram(nil)
    layout:addElement(
        elements[element].new{
            position = mousePosition
        }
    )
end

function loader:load()
    local currentScreen = screen.new(1920, 1080)
    self.screen = currentScreen

    self:loadSprites()
    self:loadFonts()

    function love.draw()
        currentScreen:set()
        love.graphics.clear(themer.current.background or {0, 0, 0, 1})
        -- == DRAWING SECTION ==

        if self.draw then self.draw() end

        -- == END ==
        drawCache:draw()
        currentScreen:unset()
        currentScreen:draw()
        drawCache:draw()
    end

    function love.update(dt)
        local mousePosition, mouseDown = mouse:gamePosition(self.screen), love.mouse.isDown(1)

        if mouse.status == "placing" and not mouse.restricted and mouseDown and self.waitingElement then
            self:place(mousePosition)
            return
        end

        layout:update(dt, currentScreen)
        timer.update(dt)
        mouse:update(dt, loader.screen)
    end

    function love.textinput(t)
        windowLayout:textinput(t)
    end

    windowLayout:inputs()

    love.keyboard.setKeyRepeat(true)

    themer:loadThemes()
    inputter:enable()
    windowList:loadWindows()
end

return loader