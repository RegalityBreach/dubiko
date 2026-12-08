local essentials = {}

function essentials:collectGarbage(scope)
    local removed = false

    for index = #scope.objects, 1, -1 do
        if scope.objects[index]._garbage then
            table.remove(scope.objects, index)
            removed = true
        end
    end

    if removed then
        scope.selected = 0
        scope.hover = 0
        scope.fullHover = 0
        scope.drag = false
        scope.initial = false
    end
end

function essentials:clone(obj)
    if type(obj) == "table" then
        local new = {}

        for i, v in pairs(obj) do
            new[i] = v
        end

        return new
    end
end

function essentials:deepclone(obj)
    if type(obj) == "table" then
        local new = {}

        for i, v in pairs(obj) do
            if type(v) == "table" then
                new[i] = self:deepclone(v)
            else
                new[i] = v
            end
        end

        return new
    end
end

return essentials