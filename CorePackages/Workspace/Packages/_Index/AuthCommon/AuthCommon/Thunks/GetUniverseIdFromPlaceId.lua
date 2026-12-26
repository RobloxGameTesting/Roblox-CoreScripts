local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local Url = require(parent.Http).Url

return function(callback, p)
	local text = string.format("%suniverses/v1/places/%d/universe", Url.APIS_URL, p)

	return callback(text, "GET"):andThen(function(p2)
		if p2 and p2.responseBody and p2.responseBody.universeId then
			return p2.responseBody.universeId
		end
		error("Failed to get universeId from placeId: " .. tostring(p))
	end)
end