local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)

local function useGameVotes(p)
	local text = tostring(p)

	local result = React.useMemo(function()
		return DataHydration.Game.getVotesStore(false).getVote(text).data
	end, { text })

	return SignalsReact.useSignalState(result)
end

return useGameVotes