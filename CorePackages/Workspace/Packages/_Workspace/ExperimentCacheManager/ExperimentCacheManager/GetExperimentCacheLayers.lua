local parent = script:FindFirstAncestor("ExperimentCacheManager").Parent
local Dash = require(parent.Dash)
local getAllAppUserLayers = require(parent.ExperimentLayers).getAllAppUserLayers

return function()
	local allAppUserLayers = getAllAppUserLayers()
	return Dash.values(allAppUserLayers)
end