local assets = require("modules/assets")

local menu = {}
menu.loaded = false
menu.objects = {}
menu.resolution = { x = 550, y = 300 }

function menu:load()
	if self.loaded then
		warn("Already loaded!")
		return
	end

	self.objects.mainLabel = love.graphics.newText(assets:requestFont("mono", 150), "Packet Tracer")
	self.objects.logo = assets.sprites.icons.sebastian_prompt

	self.loaded = true
end

function menu:draw()
	love.graphics.setColor(0, 0, 0, 1)
	love.graphics.draw(self.objects.mainLabel, 30, 15)
	love.graphics.setColor(1, 1, 1, 1)
end

return menu
