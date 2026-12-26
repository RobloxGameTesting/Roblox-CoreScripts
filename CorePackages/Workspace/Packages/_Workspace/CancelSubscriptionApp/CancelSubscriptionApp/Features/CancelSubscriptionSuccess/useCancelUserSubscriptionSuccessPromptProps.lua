local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local MarketplaceService = game:GetService("MarketplaceService")
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local selectSubscriptionId = require(CancelSubscriptionApp.Store.Selectors.selectSubscriptionId)

local CancelSubscriptionEnded = require(CancelSubscriptionApp.Store.Actions.CancelSubscriptionEnded)
local Types = require(CancelSubscriptionApp.Store.Types)

local CancelUserSubscriptionSuccessPrompt = require(script.Parent.CancelUserSubscriptionSuccessPrompt)

local function useCancelUserSubscriptionSuccessPromptProps()
	local dispatch = useDispatch()
	local v = useSelector(selectSubscriptionId) or ""

	local onDismissed = React.useCallback(function()
		MarketplaceService:SignalUserSubscriptionStatusChanged(v)
		dispatch(CancelSubscriptionEnded())
	end, { dispatch })

	return { onDismissed = onDismissed }
end

return useCancelUserSubscriptionSuccessPromptProps