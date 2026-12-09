local window = require("windows/window")
local loader = require("modules/loader")
local assets = require("modules/assets")
local themer = require("modules/themer")
local button = require("windows/objects/button")
local label = require("windows/objects/label")

local hotbar = {}
hotbar.__index = hotbar
setmetatable(hotbar, { __index = window })

hotbar.settings = {
	mainPage = "main",
	windowScale = { x = 1920, y = 300 },
	windowPadding = 10,
	buttonScale = { x = 75, y = 75 },
	buttonGap = { x = 15, y = 15 },
	buttonPadding = 10,
	labelY = 15,
	buttonY = 70,
	titleX = 53,
	contentStartX = 465,
	categoryButtonStartX = 45,
	contentPanels = {
		{ x = 5, y = 5, width = 400, height = 280 },
		{ x = 420, y = 5, width = 500, height = 280 },
	},
}

function hotbar:addLabel(name, text, x, page, drawAlways)
	local object = label.new({
		position = { x = x, y = hotbar.settings.labelY },
		text = text,
		font = assets:requestFont("mono", 18),
		color = { 0, 0, 0, 1 },
	})

	object.page = page
	object.drawAlways = drawAlways
	object.visible = drawAlways or page == self.page
	self:addObject(object, name)
end

function hotbar:addButtons(definitions, options)
	local settings = hotbar.settings
	options = options or {}
	local startX = options.startX or settings.categoryButtonStartX
	local availableWidth = self.contentScale.x - (startX - settings.buttonScale.x / 2) - settings.buttonPadding
	local columns = math.max(
		1,
		math.floor((availableWidth + settings.buttonGap.x) / (settings.buttonScale.x + settings.buttonGap.x))
	)

	-- Place buttons left-to-right, wrapping to a new row when the available width is filled.
	for index, definition in ipairs(definitions) do
		local itemIndex = index - 1
		local column = itemIndex % columns
		local row = math.floor(itemIndex / columns)
		local object = button.template("square_small", {
			position = {
				x = startX + column * (settings.buttonScale.x + settings.buttonGap.x),
				y = settings.buttonY + row * (settings.buttonScale.y + settings.buttonGap.y),
			},
			label = {
				font = assets:requestFont("mono", 12),
				text = definition.text,
			},
			icon = { icon = definition.icon },
			click = definition.click,
		})

		object.page = options.page
		object.drawAlways = options.drawAlways
		object.visible = object.drawAlways or object.page == self.page
		self:addObject(object, definition.name)
	end
end

function hotbar.new(properties)
	properties = properties or {}
	properties.noTitle = true
	properties.movable = false
	properties.style = properties.style or "embedded"

	properties.scale = properties.scale or hotbar.settings.windowScale
	properties.padding = properties.padding or hotbar.settings.windowPadding
	properties.position = properties.position
		or {
			x = loader.screen:sizex() / 2,
			y = loader.screen:sizey() - properties.scale.y / 2,
		}

	local self = window.new(properties, hotbar)
	self.page = hotbar.settings.mainPage

	local catalog = {
		name = "Elements",
		categories = {
			{
				categoryName = "Devices",
				categoryIcon = assets.sprites.elements.pc,
				devices = {
					{
						deviceName = "Dubiko PC",
						deviceIcon = assets.sprites.elements.pc,
						device = "pc",
					},
				},
			},
			{
				categoryName = "Routers",
				categoryIcon = assets.sprites.elements.router,
				devices = {
					{
						deviceName = "SINCO...v1",
						deviceIcon = assets.sprites.elements.router,
						device = "router_sincorp_1",
					},
				},
			},
		},
	}

	self:addLabel("main_title", catalog.name, hotbar.settings.titleX, self.page, true)
	local categoryButtons = {}

	for categoryIndex, category in ipairs(catalog.categories) do
		local categoryPage = "category_" .. categoryIndex
		local selectedCategoryPage = categoryPage
		table.insert(categoryButtons, {
			name = "category_button_" .. categoryIndex,
			text = category.categoryName,
			icon = category.categoryIcon,
			click = function()
				self:setPage(selectedCategoryPage)
			end,
		})
		self:addLabel(
			"category_title_" .. categoryIndex,
			category.categoryName,
			hotbar.settings.contentStartX,
			categoryPage
		)

		local deviceButtons = {}
		for deviceIndex, device in ipairs(category.devices) do
			local selectedDevice = device
			table.insert(deviceButtons, {
				name = "device_button_" .. categoryIndex .. "_" .. deviceIndex,
				text = selectedDevice.deviceName,
				icon = selectedDevice.deviceIcon,
				click = function()
					loader:startPlace(selectedDevice.device, selectedDevice.deviceIcon)
				end,
			})
		end

		self:addButtons(deviceButtons, { page = categoryPage, startX = hotbar.settings.contentStartX })
	end

	self:addButtons(categoryButtons, {
		page = self.page,
		drawAlways = true,
		startX = hotbar.settings.categoryButtonStartX,
	})

	return self
end

function hotbar:setPage(page)
	self.page = page or hotbar.settings.mainPage

	for _, object in pairs(self.objects) do
		if object.page then
			object.visible = object.drawAlways or object.page == self.page
		end
	end
end

function hotbar:drawContent()
	love.graphics.setColor(themer.current.buttons.default)
	for _, panel in ipairs(hotbar.settings.contentPanels) do
		love.graphics.rectangle("fill", panel.x, panel.y, panel.width, panel.height)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return hotbar
