local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Immutable = require(parent.AppCommonLib).Immutable
local AddGameDetails = require(GameDetailRodux.GameDetails.AddGameDetails)

return function(options, p)
	options = options or {}

	if p.type == AddGameDetails.name then
		options = Immutable.JoinDictionaries(options, p.gameDetails)
	end

	return options
end