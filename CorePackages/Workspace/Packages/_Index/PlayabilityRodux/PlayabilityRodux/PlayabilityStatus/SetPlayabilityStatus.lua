local PlayabilityRodux = script:FindFirstAncestor("PlayabilityRodux")
local parent = PlayabilityRodux.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(playabilityStatus)
	assert(type(playabilityStatus) == "table", "SetPlayabilityStatus action expects playabilityStatus to be a table")

	return { playabilityStatus = playabilityStatus }
end)