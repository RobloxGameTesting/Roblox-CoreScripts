local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local DataHydration = require(parent.DataHydration)
local useGameIconsForSize = require(GameHydrationReact.useGameIconsForSize)

local function useFetchGameIcons(a, b)
	return useGameIconsForSize(a, b, true)
end

return useFetchGameIcons