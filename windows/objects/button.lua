local object = require("windows/objects/object")
local mouse = require("modules/input/mouse")
local assets = require("modules/assets")
local essentials = require("modules/essentials")
local themer = require("modules/themer")

local button = {}
button.__index = button
setmetatable(button, { __index = object })

local templates = {
	square = {
		scale = { x = 150, y = 150 },
		label = {
			offset = { x = 0, y = 60 },
			color = { 0, 0, 0, 1 },
		},
		icon = {
			center = true,
			offset = { x = 0, y = -10 },
			iconPixelScale = { x = 120, y = 120 },
		},
	},
	square_small = {
		scale = { x = 75, y = 75 },
		label = {
			offset = { x = 0, y = 27 },
			color = { 0, 0, 0, 1 },
		},
		icon = {
			center = true,
			offset = { x = 0, y = -5 },
			iconPixelScale = { x = 60, y = 60 },
		},
	},
	regular = {
		scale = { x = 150, y = 50 },
		label = {
			offset = { x = 0, y = 0 },
			color = { 0, 0, 0, 1 },
		},
	},
}

function button.template(name, values)
	local template = templates[name]
	if not template then
		return nil
	end

	template = essentials:deepclone(template)
	template.color = essentials:deepclone(themer.current.buttons)

	local function applyOverrides(target, overrides)
		for key, value in pairs(overrides) do
			if type(value) == "table" and type(target[key]) == "table" then
				applyOverrides(target[key], value)
			else
				target[key] = value
			end
		end
	end

	if values then
		applyOverrides(template, values)
	end

	return button.new(template)
end

function button.new(properties)
	properties = properties or {}
	local self = object.new(properties, button)

	self.interactable = properties.interactable ~= false

	-- icon
	local icon = properties.icon or {}
	self.icon = {
		image = icon.icon or icon.image,
		pixelScale = icon.iconPixelScale or icon.pixelScale or { x = 30, y = 30 },
		center = icon.center,
		offset = icon.offset or { x = 0, y = 0 },
	}

	-- label
	self.label = properties.label
	self.labelInstance = self.label
		and self.label.text
		and love.graphics.newText(self.label.font or assets:requestFont("mono", 16), self.label.text)
	self.labelOffset = self.label and self.label.offset or { x = 0, y = 0 }

	-- color
	local color = properties.color or {}
	self.color = {
		default = color.default or { 1, 1, 1, 1 },
		hover = color.hover,
		current = color.default or { 1, 1, 1, 1 },
	}

	-- Interaction
	self.click = properties.click
	self.lastHover = false
	self.lastClick = false

	return self
end

function button:hover()
	if self.color.hover then
		self.color.current = self.color.hover
	end
end

function button:endHover()
	self.color.current = self.color.default
end

function button:update(dt, position)
	if not self.interactable then
		if self.lastHover then
			self:endHover()
		end
		self.lastHover = false
		self.lastClick = false
		return
	end

	position = position or mouse:gamePosition(loader.screen)
	local hovered = self:within(position)

	if hovered ~= self.lastHover then
		if hovered then
			self:hover()
		else
			self:endHover()
		end
		self.lastHover = hovered
	end

	if not love.mouse.isDown(1) then
		self.lastClick = false
	elseif hovered and not self.lastClick and mouse.status ~= "drag" then
		self.lastClick = true
		if self.click then
			self:click()
		end
	end
end

function button:draw()
	local topLeft = self.extents.body[1]
	love.graphics.setColor(self.color.current)
	love.graphics.rectangle("fill", topLeft.x, topLeft.y, self.scale.x, self.scale.y)

	local icon = self.icon.image
	if icon then
		local pixelScale = self.icon.pixelScale
		local position = { x = topLeft.x, y = topLeft.y }
		if self.icon.center then
			position = {
				x = self.position.x - pixelScale.x / 2,
				y = self.position.y - pixelScale.y / 2,
			}
		end

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(
			icon,
			position.x + self.icon.offset.x,
			position.y + self.icon.offset.y,
			0,
			pixelScale.x / icon:getWidth(),
			pixelScale.y / icon:getHeight()
		)
	end

	if self.labelInstance then
		love.graphics.setColor(self.label.color or { 1, 1, 1, 1 })
		love.graphics.draw(
			self.labelInstance,
			self.position.x + self.labelOffset.x - self.labelInstance:getWidth() / 2,
			self.position.y + self.labelOffset.y - self.labelInstance:getHeight() / 2
		)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

return button
