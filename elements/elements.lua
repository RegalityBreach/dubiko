local elements = {}
local files = love.filesystem.getDirectoryItems("elements")
table.sort(files)

for _, file in ipairs(files) do
    local name = file:match("^(.*)%.lua$")
    if name and name ~= "element" and name ~= "elements" then
        elements[name] = require("elements/" .. name)
    end
end

return elements