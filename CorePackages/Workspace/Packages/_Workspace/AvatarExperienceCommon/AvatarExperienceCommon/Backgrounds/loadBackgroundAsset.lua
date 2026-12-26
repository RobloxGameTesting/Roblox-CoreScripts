local assetSource = require(script.Parent.assetSource)
local types = require(script.Parent.types)

local default = assetSource.default

local dict = {}

local function loadBackgroundAsset(key: number)
	local entry = dict[key]
	if entry then
		return entry
	end

	local result = default(key):catch(function(message)
		dict[key] = nil
		error(message)
	end)
	dict[key] = result
	return result
end

local function clearCache()
	dict = {}
end

return {
	load = loadBackgroundAsset,
	clearCache = clearCache,
}