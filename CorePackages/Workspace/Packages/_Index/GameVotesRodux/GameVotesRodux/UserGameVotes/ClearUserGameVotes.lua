local GameVotesRodux = script:FindFirstAncestor("GameVotesRodux")
local parent = GameVotesRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(universeId)
	assert(type(universeId) == "string", "ClearUserGameVotes: universeId must be a string")

	return { universeId = universeId }
end)