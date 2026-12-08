local list = {}
list.windows = {}

function list:loadWindows()
	self.windows = {}

	local files = love.filesystem.getDirectoryItems("windows")
	table.sort(files)

	for _, file in ipairs(files) do
		local name = file:match("^(.*)%.lua$")

		if name and name ~= "list" and name ~= "window" then
			self.windows[name] = require("windows/" .. name)
		end
	end

	return self.windows
end

function list:get(name)
	if name then
		return self.windows[name]
	end

	return self.windows
end

return list