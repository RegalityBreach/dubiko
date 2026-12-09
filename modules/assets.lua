local assets = {
	fonts = {},
	sprites = {},
	loaded = false,
	fontFiles = {
		mono = "assets/fonts/NotoSansMono-Regular.ttf",
	},
}

function assets:loadSprites(path)
	path = path or "assets/sprites"
	local sprites = {}
	local files = love.filesystem.getDirectoryItems(path)
	table.sort(files)

	for _, file in ipairs(files) do
		local filePath = path .. "/" .. file
		local fileInfo = love.filesystem.getInfo(filePath)

		if fileInfo.type == "directory" then
			sprites[file] = self:loadSprites(filePath)
		elseif file:match("%.png$") then
			local name = file:match("^(.*)%.png$")
			local image = love.graphics.newImage(filePath)
			image:setFilter("nearest")
			sprites[name] = image
		end
	end

	return sprites
end

function assets:requestFont(name, size)
	local fontPath = assert(self.fontFiles[name], "Unknown font: " .. tostring(name))
	self.fonts[name] = self.fonts[name] or {}

	if not self.fonts[name][size] then
		self.fonts[name][size] = love.graphics.newFont(fontPath, size)
	end

	return self.fonts[name][size]
end

function assets:load()
	if self.loaded then
		return
	end

	self.sprites = self:loadSprites()
	self.loaded = true
end

return assets
