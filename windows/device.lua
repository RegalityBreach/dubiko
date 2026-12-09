local window = require("windows/window")
local assets = require("modules/assets")
local button = require("windows/objects/button")

local device = {}
device.__index = device
setmetatable(device, { __index = window })

local startButtonSize = { x = 150, y = 150 }
local startButtonPadding = 10
local startButtonGap = 10
local backButtonSize = { x = 100, y = 40 }
local backButtonPadding = 10

function device.new(properties, class)
	-- Keep the concrete subclass as the instance type when creating a PC or another device.
	local self = window.new(properties, class or device)
	self.startButtonPrefix = "start_"
	self:addBackButton()
	return self
end

function device:addStartButtons(buttons)
	local columns = math.max(
		1,
		math.floor(
			(self.contentScale.x - 2 * startButtonPadding + startButtonGap) / (startButtonSize.x + startButtonGap)
		)
	)

	-- Fill each row left-to-right, wrapping to the next row when it reaches the content width.
	for index, definition in ipairs(buttons) do
		local itemIndex = index - 1
		local column = itemIndex % columns
		local row = math.floor(itemIndex / columns)
		-- Button positions are centers, so half the size keeps the requested padding at each edge.
		local position = {
			x = startButtonPadding + startButtonSize.x / 2 + column * (startButtonSize.x + startButtonGap),
			y = startButtonPadding + startButtonSize.y / 2 + row * (startButtonSize.y + startButtonGap),
		}
		local startButton = button.template("square", {
			position = position,
			label = {
				font = assets:requestFont("mono", 22),
				text = definition.text,
			},
			icon = { icon = definition.icon },
			click = definition.click,
		})

		self:addObject(startButton, self.startButtonPrefix .. definition.name)
	end
end

function device:addBackButton()
	self:addObject(
		button.template("regular", {
			-- Child positions are relative to the content; offset by half-size to anchor at bottom-right.
			position = {
				x = self.contentScale.x - backButtonPadding - backButtonSize.x / 2,
				y = self.contentScale.y - backButtonPadding - backButtonSize.y / 2,
			},
			scale = backButtonSize,
			label = {
				font = assets:requestFont("mono", 20),
				text = "Back",
			},
			click = function()
				self:setPage("start")
			end,
		}),
		"back"
	)
end

function device:setPage(page)
	self.page = page or "start"
	local onStartPage = self.page == "start"

	-- Start buttons share a name prefix; Back is visible on every non-start page.
	for name, object in pairs(self.objects) do
		if type(name) == "string" and name:sub(1, #self.startButtonPrefix) == self.startButtonPrefix then
			object.visible = onStartPage
		end
	end

	if self.objects.back then
		self.objects.back.visible = not onStartPage
	end
end

return device
