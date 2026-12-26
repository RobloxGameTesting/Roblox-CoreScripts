local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)

local function useGameIconForSize(p, p2)
	local text = tostring(p)

	local result = React.useMemo(function()
		local gameIcon = DataHydration.Game.getGameIconStore(false).getGameIcon(text, p2)
		return function(p)
			local data = gameIcon.data(p)
			return if data then data.url else nil
		end
	end, { text, p2 })

	return SignalsReact.useSignalState(result)
end

return useGameIconForSize