local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")

local Types = require(CommercePurchaseApp.Store.Types)
local CommercePurchasePromptStateEnum = require(CommercePurchaseApp.Enums.CommercePurchasePromptStateEnum)

local function selectPromptState(player)
	return player.commercePurchaseState.promptState
end

return selectPromptState