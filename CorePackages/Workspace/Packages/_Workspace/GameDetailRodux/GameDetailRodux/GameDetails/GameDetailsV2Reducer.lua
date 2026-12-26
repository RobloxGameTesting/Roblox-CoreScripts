local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Immutable = require(parent.AppCommonLib).Immutable
local AddGameDetailsV2 = require(GameDetailRodux.GameDetails.AddGameDetailsV2)

return function(options, p)
	options = options or {}

	if p.type == AddGameDetailsV2.name then
		options = Immutable.JoinDictionaries(options, p.gameDetails)
	end

	return options
end