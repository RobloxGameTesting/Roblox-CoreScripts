local MarketplaceService = game:GetService("MarketplaceService")
local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local CancelSubscriptionEnded = require(CancelSubscriptionApp.Store.Actions.CancelSubscriptionEnded)
local selectErrorState = require(CancelSubscriptionApp.Store.Selectors.selectErrorState)
local ErrorStateEnum = require(CancelSubscriptionApp.Enums.ErrorStateEnum)
local selectSubscriptionId = require(CancelSubscriptionApp.Store.Selectors.selectSubscriptionId)

local CancelUserSubscriptionErrorPrompt = require(script.Parent.CancelUserSubscriptionErrorPrompt)

local function useCancelUserSubscriptionErrorPromptProps()
	local errorState = useSelector(selectErrorState)
	local dispatch = useDispatch()
	local v = useSelector(selectSubscriptionId) or ""

	local onDismiss = React.useCallback(function()
		if errorState == ErrorStateEnum.Expiring then
			MarketplaceService:SignalUserSubscriptionStatusChanged(v)
		end
		dispatch(CancelSubscriptionEnded())
	end, { errorState, dispatch })

	return {
		onDismiss = onDismiss,
		errorState = errorState,
	}
end

return useCancelUserSubscriptionErrorPromptProps