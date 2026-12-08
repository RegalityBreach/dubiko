local drawCache = {}
drawCache.layers = {}

function drawCache:add(zindex, func)
    zindex = zindex or 0

    local layer = self.layers[zindex]

    if not layer then
        layer = {}
        self.layers[zindex] = layer
    end

    table.insert(layer, func)
end

function drawCache:draw()
    local indexes = {}
    for index in pairs(self.layers) do
        table.insert(indexes, index)
    end
    table.sort(indexes)

    for _, index in ipairs(indexes) do
        local layer = self.layers[index]
        for _, func in ipairs(layer) do
            func()
        end
    end

    self.layers = {}
end

return drawCache