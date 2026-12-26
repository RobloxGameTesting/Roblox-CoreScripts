local parent = script.Parent.Parent.Parent
local Url = require(parent.Network.Url)

return function(callback, placeIds)
	for i, placeId in ipairs(placeIds) do
		placeIds[i] = tostring(placeId)
	end

	local v = { placeIds = placeIds }

	local queryString = Url:makeQueryString(v)
	local text = string.format(
		"%s/v1/games/multiget-place-details?%s",
		Url.GAME_URL,
		queryString
	)

	return callback(text, "GET")
end