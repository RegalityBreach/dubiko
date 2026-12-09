local device = require("windows/device")
local loader = require("modules/loader")
local terminal = require("windows/objects/terminal")

local pcDevice = {}
pcDevice.__index = pcDevice
setmetatable(pcDevice, { __index = device })

function pcDevice.new(properties)
	properties = properties or {}
	properties.icon = loader.sprites.icons.sebastian_prompt
	local self = device.new(properties, pcDevice)
	local contentScale = self.contentScale

	self.deviceTitle = properties.title or "Device"

	-- create the main terminal
	self:addObject(
		terminal.new({
			position = { x = contentScale.x / 2, y = contentScale.y / 2 },
			scale = { x = contentScale.x, y = contentScale.y },
		}),
		"terminal"
	)

	-- add the tab buttons
	self:addStartButtons({
		{
			name = "pageTerminal",
			text = "Prompt",
			icon = loader.sprites.icons.sebastian_prompt,
			click = function()
				self:setPage("terminal")
			end,
		},
	})

	self:setPage("start")

	return self
end

function pcDevice:connectElement(element)
	self.element = element
	self.deviceTitle = element.name or self.deviceTitle
	self:setPage(self.page or "start")
end

function pcDevice:setPage(page)
	-- Let the device base toggle start/Back controls before switching terminal content.
	device.setPage(self, page == "terminal" and "terminal" or "start")
	local onTerminal = self.page == "terminal"

	self.objects.terminal.visible = onTerminal
	self.contentColor = onTerminal and { 0, 0, 0, 1 } or nil

	local title = self.deviceTitle
	if onTerminal then
		title = title .. " ~ Wintoes Command Prompt"
	end
	self:setTitle(self.icon, title)
end

return pcDevice
