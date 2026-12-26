local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local Url = require(parent.Http).Url

return function(callback, p: string)
	local text = string.format("%sv2/games/%s/media", Url.GAME_URL, p)

	return callback(text, "GET")
end