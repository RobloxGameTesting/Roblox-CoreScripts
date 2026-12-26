local GameVotesRodux = script:FindFirstAncestor("GameVotesRodux")
local parent = GameVotesRodux.Parent
local Url = require(parent.Http).Url

return function(callback, value)
	assert(type(value) == "string", "GetGameVotes request expects universeId to be a string")

	local text = string.format("%sv1/games/%s/votes", Url.GAME_URL, value)

	return callback(text, "GET")
end