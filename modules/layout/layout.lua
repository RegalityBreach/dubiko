local mouse = require("modules/mouse")
local essentials = require("modules/essentials")
local windowLayout = require("modules/layout/windowLayout")
local windowList = require("windows/list")

local layout = {}
layout.scope = {
	selected = 0,
	hover = 0,
	drag = false,
	initial = false,
	offset = { x = 0, y = 0 },
	objects = {},
}

function layout:update(dt, screen)
	local scope = self.scope
	local mousePosition = mouse:gamePosition(screen)
	local mouseDown = love.mouse.isDown(1)

	-- Hover is recalculated each frame.
	scope.hover = 0

	essentials:collectGarbage(scope)

	local elements = scope.objects
	if windowLayout.scope.drag then
		elements = {}
	end

	for index, element in ipairs(elements) do
		if element.os and element.os.update then
			element.os:update()
		end

		if element.within and element.enabled then
			local isHovered = element:within(mousePosition)

			-- Show hover only before dragging starts.
			if isHovered and not scope.drag then
				scope.hover = index
			end

			-- Update selection and drag state while over an element.
			if isHovered then
				if mouseDown then
					if scope.selected == index then
						if not scope.initial then
							scope.drag = true
							scope.initial = true
							scope.offset.x = element.position.x - mousePosition.x
							scope.offset.y = element.position.y - mousePosition.y

							if mouse.clickType == "double" and element.window then
								local windowClass = windowList:get(element.window)
								if windowClass then
									local alreadyOpen = false
									for _, openWindow in ipairs(windowLayout.scope.objects) do
										if openWindow.element == element then
											alreadyOpen = true
											break
										end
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
						end
					elseif not scope.drag then
						scope.selected = index
						scope.initial = true
					end
				else
					scope.drag = false
					scope.initial = false
					if element.tweenRenderScale then
						element:tweenRenderScale(nil, element.ogRenderScale, 0.1)
					end
				end
			elseif mouseDown and not scope.drag and scope.selected == index then
				scope.selected = 0
			end

			-- Move the selected element while dragging.
			if mouseDown and scope.selected == index and scope.drag and not scope.blocked then
				local position = {
					x = mousePosition.x + scope.offset.x,
					y = mousePosition.y + scope.offset.y,
				}
				element:move(position)
			end
		end
	end

	windowLayout:update(dt, mousePosition, mouseDown, scope)

	if mouse.status ~= "placing" then
		mouse.status = "idle"
		if scope.drag or windowLayout.scope.drag then
			mouse.status = "drag"
			return
		end
	end

	for _, element in ipairs(scope.objects) do
		if element.update then
			element:update(dt)
		end
	end
end

function layout:addElement(element)
	table.insert(self.scope.objects, element)
end

function layout:nOf(model)
	local n = 0

	for _, element in ipairs(self.scope.objects) do
		if element.model and element.model.name == model then
			n = n + 1
		end
	end

	return n
end

function layout:draw()
	local elements = self.scope

	for i, element in ipairs(elements.objects) do
		local zindex = 0
		local hover = elements.hover == i
		local selected = elements.selected == i
		local drag = elements.drag

		if selected and drag then
			zindex = 1
		end

		if element.draw then
			element:draw(hover, selected, zindex)
		end
	end

	windowLayout:draw()
end

return layout
