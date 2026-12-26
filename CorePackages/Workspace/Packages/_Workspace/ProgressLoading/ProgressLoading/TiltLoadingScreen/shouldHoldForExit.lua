local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local FFlagTiltLoadingScreenEnterExitHold = require(parent.SharedFlags).FFlagTiltLoadingScreenEnterExitHold

local function shouldHoldForExit(flag: boolean)
	return FFlagTiltLoadingScreenEnterExitHold and not flag
end

return shouldHoldForExit