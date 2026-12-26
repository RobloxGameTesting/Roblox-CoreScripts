local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")

local Types = require(CancelSubscriptionApp.Store.Types)
local CancelUserSubscriptionAsyncPromptStateEnum = require(CancelSubscriptionApp.Enums.CancelUserSubscriptionAsyncPromptStateEnum)

local function selectPromptState(player)
	return player.promptState
end

return selectPromptState