local object = {}
object.__index = object

function object.new(properties, class)
	properties = properties or {}
	local self = setmetatable({}, class or object)

	self.extents = {}
	self:setDimensions({
		position = properties.position or { x = 0, y = 0 },
		scale = properties.scale or { x = 50, y = 50 },
	})

	return self
end

function object:setDimensions(data)
	self.position = data.position or self.position or { x = 0, y = 0 }
	self.scale = data.scale or self.scale or { x = 0, y = 0 }

	local halfWidth = self.scale.x / 2
	local halfHeight = self.scale.y / 2

	self.extents.body = {
		{ x = self.position.x - halfWidth, y = self.position.y - halfHeight },
		{ x = self.position.x + halfWidth, y = self.position.y + halfHeight },
	}
end

function object:within(position)
	local bounds = self.extents.body
	local topLeft, bottomRight = bounds[1], bounds[2]

	return position.x >= topLeft.x
		and position.x <= bottomRight.x
		and position.y >= topLeft.y
		and position.y <= bottomRight.y
end

function object:draw()
	local topLeft = self.extents.body[1]
	love.graphics.rectangle("fill", topLeft.x, topLeft.y, self.scale.x, self.scale.y)
end

return object
