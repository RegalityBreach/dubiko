local innerCanvas = {}
innerCanvas.__index = innerCanvas

function innerCanvas.new(scale)
    local self = setmetatable({}, innerCanvas)

    self.scale = scale or {x=0,y=0}

    self.canvas = love.graphics.newCanvas(
        self.scale.x,
        self.scale.y
    )

    self.page = ""

    return self
end

function innerCanvas:setPage(page)
    self.page = page
end

function innerCanvas:draw(pages)
    pages[self.page]()
end

return innerCanvas