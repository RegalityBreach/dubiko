local mouse = require("modules/input/mouse")
local essentials = require("modules/essentials")
local inputter = require("modules/input/inputter")
local windowLayout = require("modules/layout/windowLayout")
local windowList = require("windows/list")

local layout = {}
layout.enabled = false
layout.scope = {
	selected = 0,
	hover = 0,
	drag = false,
	offset = { x = 0, y = 0 },
	objects = {},
}

function layout:inputs()
	inputter:keyPressed({ "return", "backspace" }, function(key)
		if windowLayout.scope.hover ~= 0 then
			return
		end

		local currentElement = self.scope.objects[self.scope.hover]
		local os = currentElement and currentElement.os

		if os then
			os:input(key)
		end
	end)
end

function layout:update(dt, screen)
	local scope = self.scope
	local mousePosition = mouse:gamePosition(screen)
	local mouseDown = love.mouse.isDown(1)

	scope.hover = 0
	essentials:collectGarbage(scope)

	-- Element processing
	local elements = scope.objects

	if windowLayout.scope.drag then
		elements = {}
	end

	for index, element in ipairs(elements) do
		if element.os and element.os.update then
			element.os:update()
		end

		if not element.enabled or not element.within then
			continue
		end

		local isHovered = element:within(mousePosition)

		-- Hover detection
		if isHovered and not scope.drag then
			scope.hover = index
		end

		-- Selection
		if not isHovered then
			-- if clicked outside the element, abort the selection (only if drag is off, because sometimes the element lags behind the mouse and this would be triggered)
			if mouseDown and not scope.drag and scope.selected == index then
				scope.selected = 0
			end

			if not scope.drag then
				continue
			end
		end

		-- if the mouse is not down, its safe to turn off drag (and reset the initial value)
		if not mouseDown then
			scope.drag = false

			if element.tweenRenderScale then
				element:tweenRenderScale(nil, element.ogRenderScale, 0.1)
			end

			continue
		end

		-- stop the logic below if the element isnt being dragged
		if scope.selected ~= index then
			-- if no drag, select the selected element
			if not scope.drag then
				scope.selected = index
			end

			continue
		end

		-- Drag initialization
		if not scope.drag then
			scope.drag = true
			scope.offset.x = element.position.x - mousePosition.x
			scope.offset.y = element.position.y - mousePosition.y
		end

		-- Double-click window creation
		if mouse.clickType == "double" and element.window then
			local windowClass = windowList:get(element.window)

			if windowClass then
				local alreadyOpen = false

				for _, window in ipairs(windowLayout.scope.objects) do
					if window.element ~= element then
						continue
					end

					alreadyOpen = true
					break
				end

				if not alreadyOpen then
					local window = windowClass.new({})
					window.ignoreDragUntilRelease = true

					windowLayout:add(window)
					window:connectElement(element)
				end

				mouse.clickType = "regular"
			end
		end

		if element.tweenRenderScale then
			element:tweenRenderScale(nil, element.ogRenderScale * 1.1, 0.1)
		end

		-- Drag movement
		local targetPosition = {
			x = mousePosition.x + scope.offset.x,
			y = mousePosition.y + scope.offset.y,
		}

		if not scope.drag or windowLayout:blocksElement(element, targetPosition) then
			continue
		end

		element:move(targetPosition)
	end

	-- Window updates
	windowLayout:update(dt, mousePosition, mouseDown, scope)

	-- Mouse status
	if mouse.status ~= "placing" then
		mouse.status = "idle"

		if scope.drag or windowLayout.scope.drag then
			mouse.status = "drag"
			return
		end
	end

	-- Element updates
	for _, element in ipairs(scope.objects) do
		if not element.update then
			continue
		end

		element:update(dt)
	end
end

function layout:addElement(element)
	table.insert(self.scope.objects, element)
end

function layout:nOf(model)
	local count = 0

	for _, element in ipairs(self.scope.objects) do
		if not element.model or element.model.name ~= model then
			continue
		end

		count = count + 1
	end

	return count
end

function layout:draw()
	local scope = self.scope

	for index, element in ipairs(scope.objects) do
		local isHovered = scope.hover == index
		local isSelected = scope.selected == index
		local zindex = 0

		if isSelected and scope.drag then
			zindex = 1
		end

		if element.draw then
			element:draw(isHovered, isSelected, zindex)
		end
	end

	windowLayout:draw()
end

return layout
