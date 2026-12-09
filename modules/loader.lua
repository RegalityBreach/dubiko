local screen = require("modules/render/screen")
local themer = require("modules/themer")
local layout = require("modules/layout/layout")
local windowLayout = require("modules/layout/windowLayout")
local timer = require("modules/timer")
local mouse = require("modules/input/mouse")
local drawCache = require("modules/render/drawCache")
local inputter = require("modules/input/inputter")
local assets = require("modules/assets")
local menu = require("modules/menu")
local windowList = require("windows/list")

local loader = {}
loader.loaded = false
loader.gameResolution = { x = 1920, y = 1080 }

function loader:startPlace(element, icon)
	mouse.status = "placing"
	mouse.restricted = true
	mouse:setHologram({
		position = { x = 0, y = 0 },
		pixelScale = { x = 100, y = 100 },
		icon = icon,
	})
	self.waitingElement = element
end

function loader:place(mousePosition)
	local element = self.waitingElement
	self.waitingElement = nil

	local elements = require("elements/elements")

	mouse:setHologram(nil)
	layout:addElement(elements[element].new({
		position = mousePosition,
	}))
end

function loader:switchTo(state)
	if state == "game" then
		self.screen:setResolution(self.gameResolution.x, self.gameResolution.y)
		layout.enabled = true
		self.draw = nil
		love.window.setMode(1920 / 2, 1080 / 2)
		love.window.setFullscreen(true)
	elseif state == "menu" then
		self.screen:setResolution(menu.resolution.x, menu.resolution.y)
		if not menu.loaded then
			menu:load()
		end

		love.window.setFullscreen(false)
		love.window.setMode(menu.resolution.x, menu.resolution.y)
	end

	self.state = state
end

function loader:load()
	if self.loaded then
		warn("Already loaded!")
		return
	end

	-- Create the shared 1920x1080 drawing surface used by the UI modules.
	local currentScreen = screen.new(self.gameResolution.x, self.gameResolution.y)
	self.screen = currentScreen

	-- Load shared fonts and sprites before modules construct UI objects.
	assets:load()

	-- Route LOVE's draw callback through the screen and cached renderer.
	function love.draw()
		currentScreen:set()
		love.graphics.clear(themer.current.background or { 0, 0, 0, 1 })
		-- == DRAWING SECTION ==

		if self.draw then
			self.draw()
		end

		if self.state == "menu" then
			menu:draw()
		end

		mouse:draw()
		if layout.enabled then
			layout:draw()
		end

		-- == END ==
		drawCache:draw()
		currentScreen:unset()
		currentScreen:draw()
		drawCache:draw()
	end

	-- Update placement, layouts, timers, and mouse state every frame.
	function love.update(dt)
		local mousePosition, mouseDown = mouse:gamePosition(self.screen), love.mouse.isDown(1)

		if mouse.status == "placing" and not mouse.restricted and mouseDown and self.waitingElement then
			self:place(mousePosition)
			return
		end

		if self.state == "menu" then
			menu:update(dt, currentScreen, function()
				self:switchTo("game")
			end)
		end

		if layout.enabled then
			layout:update(dt, currentScreen)
		end

		timer.update(dt)
		mouse:update(dt, loader.screen)
	end

	-- Forward typed text to whichever window currently has focus.
	function love.textinput(t)
		windowLayout:textinput(t)
	end

	-- Enable repeated key events for held keys in text inputs.
	love.keyboard.setKeyRepeat(true)
	-- Register focused-window text/key input and mouse click tracking.
	windowLayout:inputs()
	layout:inputs()
	inputter:keyPressed("f", function(_, isrepeat)
		if self.state ~= "game" or isrepeat then
			return
		end

		love.window.setFullscreen(not love.window.getFullscreen())
	end, "loader")
	mouse:init()
	-- Discover the window classes available to the application.
	windowList:loadWindows()
	-- Load theme definitions used by windows and buttons.
	themer:loadThemes()
	-- Connect registered key handlers to LOVE's keyboard callbacks.
	inputter:enable()
	-- Refresh the window registry after startup modules and themes are loaded.
	windowList:loadWindows()

	self.loaded = true
end

return loader
