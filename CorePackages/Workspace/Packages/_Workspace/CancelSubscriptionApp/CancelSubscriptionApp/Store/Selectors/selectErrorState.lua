local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")

local Types = require(CancelSubscriptionApp.Store.Types)
local ErrorStateEnum = require(CancelSubscriptionApp.Enums.ErrorStateEnum)

local function selectErrorState(p)
	return p.errorState
end

return selectErrorState