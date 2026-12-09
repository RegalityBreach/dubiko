local drawCache = require("modules/render/drawCache")
local mouse = require("modules/input/mouse")
local essentials = require("modules/essentials")
local inputter = require("modules/input/inputter")

local windowLayout = {}

local function countElementPointsWithinWindow(window, position, halfWidth, halfHeight)
	-- Sample the center and corners because window:within checks one point at a time.
	local points = {
		position,
		{ x = position.x - halfWidth, y = position.y - halfHeight },
		{ x = position.x + halfWidth, y = position.y - halfHeight },
		{ x = position.x - halfWidth, y = position.y + halfHeight },
		{ x = position.x + halfWidth, y = position.y + halfHeight },
	}
	local score = 0

	for _, point in ipairs(points) do
		if window:within(point) then
			score = score + 1
		end
	end

	return score
end

windowLayout.scope = {
	selected = 0,
	hover = 0,
	drag = false,
	initial = false,
	offset = { x = 0, y = 0 },
	objects = {},
}

function windowLayout:add(window)
	table.insert(self.scope.objects, window)
end

function windowLayout:blocksElement(element, position)
	local halfWidth = element.pixelScale.x / 2
	local halfHeight = element.pixelScale.y / 2

	for _, window in ipairs(self.scope.objects) do
		if not window.enabled or not window.within then
			continue
		end

		local currentScore = countElementPointsWithinWindow(window, element.position, halfWidth, halfHeight)
		local nextScore = countElementPointsWithinWindow(window, position, halfWidth, halfHeight)
		-- Block movement when more of the element enters the window.
		if nextScore > currentScore then
			return true
		end
	end

	return false
end

function windowLayout:textinput(text)
	local currentWindow = self.scope.objects[self.scope.hover]
	local element = currentWindow and currentWindow.element
	local os = element and element.os

	if os then
		os:input(text)
	end
end

function windowLayout:inputs()
	inputter:keyPressed({ "return", "backspace" }, function(key)
		local currentWindow = self.scope.objects[self.scope.hover]
		local element = currentWindow and currentWindow.element
		local os = element and element.os

		if os then
			os:input(key)
		end
	end)
end

function windowLayout:update(dt, mousePosition, mouseDown, elementScope)
	local scope = self.scope
	scope.hover = 0

	essentials:collectGarbage(scope)

	local restrictMouse = false

	for index, window in ipairs(scope.objects) do
		if window.ignoreDragUntilRelease and not mouseDown then
			window.ignoreDragUntilRelease = nil
		end

		if window.update then
			window:update(dt)
		end

		if window.within and window.withinTitle and window.enabled then
			local isHovered = window:withinTitle(mousePosition)
			local isFullyHovered = window:within(mousePosition)

			if isHovered and elementScope.drag then
				continue
			end

			-- if placing elements and colliding with the window, restrict the mouse
			if isFullyHovered and mouse.status == "placing" then
				restrictMouse = true
			end

			if window.objects and window.objects._close then
				isHovered = isHovered
					and not window.objects._close:within({
						x = mousePosition.x - window.extents.body[1].x,
						y = mousePosition.y - window.extents.body[1].y,
					})
			end

			if isFullyHovered and not scope.drag then
				scope.hover = index
			end

			if window.movable and mouseDown and not window.ignoreDragUntilRelease and not scope.drag and isHovered then
				if elementScope.drag and scope.drag then
					elementScope.drag = false
					elementScope.selected = 0
				end
				scope.selected = index
				scope.drag = true
				scope.offset.x = window.position.x - mousePosition.x
				scope.offset.y = window.position.y - mousePosition.y
				if window.tweenScale then
					window:tweenScale(nil, 1.01, 0.1)
				end
				for _, otherWindow in ipairs(scope.objects) do
					otherWindow.zindex = window == otherWindow and 3 or 2
				end
			end

			if mouseDown and scope.drag and scope.selected == index then
				window:move({
					x = mousePosition.x + scope.offset.x,
					y = mousePosition.y + scope.offset.y,
				})
			end
		end
	end

	mouse.restricted = restrictMouse

	if not elementScope.drag and not mouseDown then
		if scope.drag then
			local selectedWindow = scope.objects[scope.selected]
			if selectedWindow and selectedWindow.tweenScale then
				selectedWindow:tweenScale(nil, 1, 0.1)
			end
		end
		scope.drag = false
	end
end

function windowLayout:draw()
	for i, window in ipairs(self.scope.objects) do
		drawCache:add(window.zindex, function()
			window:draw(self.scope.selected == i)
		end)
	end
end

return windowLayout
