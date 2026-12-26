local GameVotesRodux = script:FindFirstAncestor("GameVotesRodux")
local parent = GameVotesRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(universeId, upVotes, downVotes)
	assert(type(universeId) == "string", "SetGameVotes: universeId must be a string")
	assert(type(upVotes) == "number", "SetGameVotes: upVotes must be a number")
	assert(type(downVotes) == "number", "SetGameVotes: downVotes must be a number")

	return {
		universeId = universeId,
		upVotes = upVotes,
		downVotes = downVotes,
	}
end)