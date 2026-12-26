local GameProductInfoRodux = script:FindFirstAncestor("GameProductInfoRodux")
local GamesProductInfoReducer = require(GameProductInfoRodux.GamesProductInfoReducer)

local parent = GameProductInfoRodux.Parent
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function useGameProductInfoSelector(key)
	local result = useSelector(function(dict)
		return dict[GamesProductInfoReducer.key][key]
	end)
	return result
end

return useGameProductInfoSelector