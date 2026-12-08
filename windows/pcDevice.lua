local window = require("windows/window")
local loader = require("modules/loader")
local button = require("windows/objects/button")
local terminal = require("windows/objects/terminal")

local pcDevice = {}
pcDevice.__index = pcDevice
setmetatable(pcDevice, { __index = window })

function pcDevice.new(properties)
	properties = properties or {}
	properties.icon = loader.sprites.icons.sebastian_prompt
	local self = window.new(properties, pcDevice)
	local contentScale = self.contentScale
	local buttonColors = {
		default = { 0.95, 0.95, 0.95, 1 },
		hover = { 0.8, 0.8, 0.8, 1 },
	}
	local edgePadding = 10
	local startButtonScale = { x = 150, y = 150 }
	local backButtonScale = { x = 100, y = 40 }

	self.deviceTitle = properties.title or "Device"

	self:addObject(
		terminal.new({
			position = { x = contentScale.x / 2, y = contentScale.y / 2 },
			scale = { x = contentScale.x, y = contentScale.y },
		}),
		"terminal"
	)

	self:addObject(
		button.new({
			position = {
				x = edgePadding + startButtonScale.x / 2,
				y = edgePadding + startButtonScale.y / 2,
			},
			scale = startButtonScale,
			label = {
				font = loader.fonts.mono_22,
				text = "Prompt",
				offset = { x = 0, y = 60 },
				color = { 0, 0, 0, 1 },
			},
			icon = {
				icon = loader.sprites.icons.sebastian_prompt,
				center = true,
				offset = { x = 0, y = -10 },
				iconPixelScale = { x = 120, y = 120 },
			},
			color = buttonColors,
			click = function()
				self:setPage("terminal")
			end,
		}),
		"start_pageTerminal"
	)

	self:addObject(
		button.new({
			position = {
				x = contentScale.x - edgePadding - backButtonScale.x / 2,
				y = contentScale.y - edgePadding - backButtonScale.y / 2,
			},
			scale = backButtonScale,
			label = {
				font = loader.fonts.mono_20,
				text = "Back",
				color = { 0, 0, 0, 1 },
			},
			color = buttonColors,
			click = function()
				self:setPage("start")
			end,
		}),
		"back"
	)

	self:setPage("start")

	return self
end

function pcDevice:connectElement(element)
	self.element = element
	self.deviceTitle = element.name or self.deviceTitle
	self:setPage(self.page or "start")
end

function pcDevice:setPage(page)
	self.page = page == "terminal" and "terminal" or "start"
	local onTerminal = self.page == "terminal"

	self.objects.terminal.visible = onTerminal
	self.objects.start_pageTerminal.visible = not onTerminal
	self.objects.back.visible = onTerminal
	self.contentColor = onTerminal and { 0, 0, 0, 1 } or nil

	local title = self.deviceTitle
	if onTerminal then
		title = title .. " ~ Wintoes Command Prompt"
	end
	self:setTitle(self.icon, title)
end

return pcDevice
