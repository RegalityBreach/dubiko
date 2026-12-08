local inputter = {
    keyPressInputs = {},
    keyReleaseInputs = {}
}

function inputter:keyPressed(scancode, func, tag)
    if type(scancode) ~= "string" then
        for i, v in pairs(scancode) do
            self:keyPressed(v, func, tag)
        end
        return
    end

    if not self.keyPressInputs[scancode] then
        self.keyPressInputs[scancode] = {}
    end

    table.insert(self.keyPressInputs[scancode], {func, tag or "default"})
end

function inputter:keyReleased(scancode, func, tag)
    if type(scancode) ~= "string" then
        for i, v in pairs(scancode) do
            self:keyReleased(v, func, tag)
        end
        return
    end

    if not self.keyReleaseInputs[scancode] then
        self.keyReleaseInputs[scancode] = {}
    end

    table.insert(self.keyReleaseInputs[scancode], {func, tag or "default"})
end

function inputter:removePressByTag(tag)
    for scancode, v in pairs(self.keyPressInputs) do
        local iToRemove = {}

        for i, data in pairs(v) do
            if data[2] == tag then
                table.insert(iToRemove, i)
            end
        end

        for __, vv in pairs(iToRemove) do
            table.remove(v, vv)
        end
    end
end

function inputter:removeReleaseByTag(tag)
    for _, v in pairs(self.keyReleaseInputs) do
        local iToRemove = {}

        for i, data in pairs(v) do
            if data[2] == tag then
                table.insert(iToRemove, i)
            end
        end

        for i, v in pairs(iToRemove) do
            v[i] = nil
        end
    end
end

function inputter:enable()
    function love.keypressed(key, scancode, isrepeat)
        for i, v in pairs(inputter.keyPressInputs) do
            if i == scancode then
                for ii, vv in ipairs(v) do
                    vv[1](key, isrepeat)
                end
            end
        end
    end

    function love.keyreleased(key, scancode, isrepeat)
        for i, v in pairs(inputter.keyReleaseInputs) do
            if i == scancode then
                for ii, vv in ipairs(v) do
                    vv[1](key, isrepeat)
                end
            end
        end
    end
end

return inputter