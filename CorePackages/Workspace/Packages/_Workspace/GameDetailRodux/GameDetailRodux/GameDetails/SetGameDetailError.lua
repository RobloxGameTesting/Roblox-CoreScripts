local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(universeId, errorType, _)
	return {
		universeId = universeId,
		errorType = errorType,
	}
end)