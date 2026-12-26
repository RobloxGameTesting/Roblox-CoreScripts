local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)

local function useGameInfo(p)
	local text = tostring(p)

	local result = React.useMemo(function()
		return DataHydration.Game.getGameInfoStore(false).getGameInfo(text).data
	end, { text })

	return SignalsReact.useSignalState(result)
end

return useGameInfo