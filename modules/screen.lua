local screen = {}
local drawCache = require("modules/drawCache")
screen.__index = screen

function screen.new(vW, vH)
    local self = setmetatable({}, screen)

    self.vW = vW
    self.vH = vH
    self.object = love.graphics.newCanvas(vW, vH)
    self.zoomFactor = 1

    self.data = {scale={x=self.vW,y=self.vH}}

    return self
end

function screen:filter(filter)
    self.object:setFilter(filter, filter)
end

function screen:set()
    love.graphics.setCanvas(self.object)
end

function screen:unset()
    love.graphics.setCanvas()
end

function screen:draw(extraOffset, scaleMultiplier)
    scaleMultiplier = scaleMultiplier or 1
    local windowWidth, windowHeight = love.graphics.getDimensions()
    local fitScale = math.min(windowWidth / self.vW, windowHeight / self.vH)
    local canvasScale = fitScale * self.zoomFactor * scaleMultiplier

    extraOffset = extraOffset or {x=0,y=0}

    -- Fit the canvas to the window while preserving its aspect ratio.
    local offsetX = math.floor((windowWidth - (self.vW * canvasScale)) / 2) + extraOffset.x
    local offsetY = math.floor((windowHeight - (self.vH * canvasScale)) / 2) + extraOffset.y

    local canvas = self.object
    drawCache:add(0, function()
        love.graphics.draw(canvas, offsetX, offsetY, 0, canvasScale, canvasScale)
    end)
end

function screen:toGame(position, extraOffset, scaleMultiplier)
    scaleMultiplier = scaleMultiplier or 1
    extraOffset = extraOffset or {x=0,y=0}

    local windowWidth, windowHeight = love.graphics.getDimensions()
    local fitScale = math.min(windowWidth / self.vW, windowHeight / self.vH)
    local canvasScale = fitScale * self.zoomFactor * scaleMultiplier
    local offsetX = math.floor((windowWidth - (self.vW * canvasScale)) / 2) + extraOffset.x
    local offsetY = math.floor((windowHeight - (self.vH * canvasScale)) / 2) + extraOffset.y

    return {
        x = (position.x - offsetX) / canvasScale,
        y = (position.y - offsetY) / canvasScale
    }
end

function screen:sizex(func)
    local x = self.vW

    if func then
        return func(x)
    end

    return x
end

function screen:sizey(func)
    local y = self.vH

    if func then
        return func(y)
    end

    return y
end

return screen