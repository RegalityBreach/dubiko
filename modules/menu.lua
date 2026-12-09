local assets = require("modules/assets")
local mouse = require("modules/input/mouse")

local menu = {}
menu.loaded = false
menu.objects = {}
menu.resolution = { x = 700, y = 300 }

function menu:load()
	if self.loaded then
		warn("Already loaded!")
		return
	end

	self.objects.mainLabel = love.graphics.newText(assets:requestFont("mono", 50), "Packet Tracer")
	self.objects.startLabel = love.graphics.newText(assets:requestFont("mono", 30), "Start")
	self.objects.logo = assets.sprites.icons.sebastian_prompt
	self.startHovered = false
	self.startLastClick = false

	self.loaded = true
end

function menu:draw()
	love.graphics.setColor(0.95, 0.95, 0.95, 1)
	love.graphics.rectangle("fill", 15, 15, 425, 270)
	love.graphics.rectangle("fill", 450, 15, 235, 270)
	love.graphics.setColor(0, 0, 0, 1)
	love.graphics.rectangle("fill", 25, 25, 405, 55)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(self.objects.mainLabel, 30, 15)
	love.graphics.setColor(
		self.startHovered and 0.25 or 0,
		self.startHovered and 0.25 or 0,
		self.startHovered and 0.55 or 0,
		1
	)
	love.graphics.draw(
		self.objects.startLabel,
		450 + (235 - self.objects.startLabel:getWidth()) / 2,
		115 + (270 - self.objects.startLabel:getHeight()) / 2
	)
	love.graphics.setColor(1, 1, 1, 1)
end

function menu:update(dt, screen, onStart)
	local position = mouse:gamePosition(screen)
	self.startHovered = position.x >= 450 and position.x <= 685 and position.y >= 15 and position.y <= 285

	if not love.mouse.isDown(1) then
		self.startLastClick = false
	elseif self.startHovered and not self.startLastClick then
		self.startLastClick = true
		if onStart then
			onStart()
		end
	end
end

return menu
