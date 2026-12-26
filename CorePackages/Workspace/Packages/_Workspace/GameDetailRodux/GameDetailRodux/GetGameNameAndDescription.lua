local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local promises = {}

return function(callback, key)
	if promises[key] then
		return promises[key]
	end

	local text = string.format("%sv1/games?universeIds=%s", Url.GAME_URL, tostring(key))
	promises[key] = callback(text, "GET"):andThen(function(p)
		local responseBody = p.responseBody

		if not responseBody or not p.responseBody.data then
			Promise.reject("Unexpected response when fetching game name")
		end

		local entry = p.responseBody.data[1]
		if not entry or not entry.name then
			Promise.reject("Unexpected response when fetching game name, no game info")
		end
		return Promise.resolve({
			Name = entry.name,
			Description = entry.description or "",
			Created = entry.created,
		})
	end, function(err)
		return Promise.reject(err)
	end)

	return promises[key]
end