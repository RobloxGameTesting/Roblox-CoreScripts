local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local FFlagEnableTiltLoadingScreen = require(parent.SharedFlags).FFlagEnableTiltLoadingScreen
local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch

local function isTiltLoadingScreenEnabled()
	return FFlagEnableTiltLoadingScreen or isPioneerLaunch()
end

return isTiltLoadingScreenEnabled