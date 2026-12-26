local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local DataHydration = require(parent.DataHydration)
local useGameIconsForSize = require(GameHydrationReact.useGameIconsForSize)

local function useGameIcons(a, b)
	return useGameIconsForSize(a, b)
end

return useGameIcons