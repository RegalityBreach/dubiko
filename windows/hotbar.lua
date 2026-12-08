local window = require("windows/window")
local loader = require("modules/loader")
local themer = require("modules/themer")
local button = require("windows/objects/button")
local label = require("windows/objects/label")

local hotbar = {}
hotbar.__index = hotbar
setmetatable(hotbar, { __index = window })

local function addLabel(self, name, text, x, page, drawAlways)
	local object = label.new({
		position = { x = x, y = 15 },
		text = text,
		font = loader.fonts.mono_18,
		color = { 0, 0, 0, 1 },
	})

	object.page = page
	object.drawAlways = drawAlways
	object.visible = drawAlways or page == self.page
	self:addObject(object, name)
end

local function addButton(self, name, text, icon, x, page, click, drawAlways)
	local object = button.new({
		position = { x = x, y = 70 },
		scale = { x = 75, y = 75 },
		label = {
			font = loader.fonts.mono_12,
			text = text,
			offset = { x = 0, y = 27 },
			color = { 0, 0, 0, 1 },
		},
		icon = {
			icon = icon,
			center = true,
			offset = { x = 0, y = -5 },
			iconPixelScale = { x = 60, y = 60 },
		},
		color = themer.current.buttons,
		click = click,
	})

	object.page = page
	object.drawAlways = drawAlways
	object.visible = drawAlways or page == self.page
	self:addObject(object, name)
end

function hotbar.new(properties)
	properties = properties or {}
	properties.noTitle = true
	properties.movable = false
	properties.scale = properties.scale or { x = 1920, y = 300 }
	properties.padding = properties.padding or 10
	properties.position = properties.position
		or {
			x = loader.screen:sizex() / 2,
			y = loader.screen:sizey() - properties.scale.y / 2,
		}

	local self = window.new(properties, hotbar)
	local regularStyle = themer.current.windows.regular
	self.style = {
		body = {
			selected = regularStyle.body.selected,
			unselected = regularStyle.body.unselected,
		},
		content = regularStyle.content,
		border = { 0.5, 0.5, 0.5, 1 },
	}
	self.page = "main"

	local catalog = {
		name = "Elements",
		categories = {
			{
				categoryName = "Devices",
				categoryIcon = loader.sprites.elements.pc,
				devices = {
					{
						deviceName = "Dubiko PC",
						deviceIcon = loader.sprites.elements.pc,
						device = "pc",
					},
				},
			},
			{
				categoryName = "Routers",
				categoryIcon = loader.sprites.elements.router,
				devices = {
					{
						deviceName = "SINCO...v1",
						deviceIcon = loader.sprites.elements.router,
						device = "router_sincorp_1",
					},
				},
			},
		},
	}

	addLabel(self, "main_title", catalog.name, 53, "main", true)

	for categoryIndex, category in ipairs(catalog.categories) do
		local categoryPage = "category_" .. categoryIndex
		local selectedCategoryPage = categoryPage

		-- Positions follow each item's order in the catalog.
		addButton(
			self,
			"category_button_" .. categoryIndex,
			category.categoryName,
			category.categoryIcon,
			45 + (categoryIndex - 1) * 90,
			"main",
			function()
				self:setPage(selectedCategoryPage)
			end,
			true
		)
		addLabel(self, "category_title_" .. categoryIndex, category.categoryName, 453, categoryPage)

		for deviceIndex, device in ipairs(category.devices) do
			-- Capture each device for its placement callback.
			local selectedDevice = device
			addButton(
				self,
				"device_button_" .. categoryIndex .. "_" .. deviceIndex,
				selectedDevice.deviceName,
				selectedDevice.deviceIcon,
				465 + (deviceIndex - 1) * 90,
				categoryPage,
				function()
					loader:startPlace(selectedDevice.device, selectedDevice.deviceIcon)
				end
			)
		end
	end

	return self
end

function hotbar:setPage(page)
	self.page = page or "main"

	for _, object in pairs(self.objects) do
		if object.page then
			object.visible = object.drawAlways or object.page == self.page
		end
	end
end

function hotbar:drawContent()
	love.graphics.setColor(0.95, 0.95, 0.95, 1)
	love.graphics.rectangle("fill", 5, 5, 400, 280)
	love.graphics.rectangle("fill", 420, 5, 500, 280)
	love.graphics.setColor(1, 1, 1, 1)
end

return hotbar
