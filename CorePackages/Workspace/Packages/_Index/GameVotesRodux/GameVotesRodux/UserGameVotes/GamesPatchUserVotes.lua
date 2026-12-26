local HttpService = game:GetService("HttpService")
local GameVotesRodux = script:FindFirstAncestor("GameVotesRodux")
local parent = GameVotesRodux.Parent
local Url = require(parent.Http).Url
local VoteStatus = require(GameVotesRodux.Enums.VoteStatus)

local votes = {
	[VoteStatus.VotedUp] = true,
	[VoteStatus.VotedDown] = false,
	[VoteStatus.NotVoted] = "null",
}

return function(callback, value, key)
	assert(type(value) == "string", "GamesPatchUserVotes request expects universeId to be a string")

	local vote = votes[key]
	assert(vote ~= nil, "GamesPatchUserVotes request expects a valid vote")

	local text = string.format("%sv1/games/%s/user-votes", Url.GAME_URL, value)

	local postBody = HttpService:JSONEncode({ vote = vote })

	return callback(text, "PATCH", { postBody = postBody })
end