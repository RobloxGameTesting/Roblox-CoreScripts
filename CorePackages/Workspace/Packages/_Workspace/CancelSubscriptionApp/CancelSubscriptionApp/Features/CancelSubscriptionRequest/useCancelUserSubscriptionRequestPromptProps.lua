local MarketplaceService = game:GetService("MarketplaceService")
local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local CancelSubscriptionEnded = require(CancelSubscriptionApp.Store.Actions.CancelSubscriptionEnded)
local CancelSubscriptionSucceeded = require(CancelSubscriptionApp.Store.Actions.CancelSubscriptionSucceeded)
local CancelSubscriptionFailed = require(CancelSubscriptionApp.Store.Actions.CancelSubscriptionFailed)
local CancelSubscriptionRequested = require(CancelSubscriptionApp.Store.Actions.CancelSubscriptionRequested)
local ErrorStateEnum = require(CancelSubscriptionApp.Enums.ErrorStateEnum)
local Types = require(CancelSubscriptionApp.Store.Types)
local selectExpirationDate = require(CancelSubscriptionApp.Store.Selectors.selectExpirationDate)
local selectSubscriptionId = require(CancelSubscriptionApp.Store.Selectors.selectSubscriptionId)

local CancelUserSubscriptionRequestPrompt = require(script.Parent.CancelUserSubscriptionRequestPrompt)

local function useCancelUserSubscriptionRequestPromptProps()
	local expirationDate = useSelector(selectExpirationDate) or ""
	local subscriptionId = useSelector(selectSubscriptionId) or ""
	local dispatch = useDispatch()

	local onCancel = React.useCallback(function()
		dispatch(CancelSubscriptionEnded())
	end, { dispatch })

	local onConfirm = React.useCallback(function()
		dispatch(CancelSubscriptionRequested())
		local success = pcall(function()
			return MarketplaceService:PerformCancelSubscription(subscriptionId)
		end)
		if success then
			dispatch(CancelSubscriptionSucceeded(subscriptionId))
		else
			dispatch(CancelSubscriptionFailed(ErrorStateEnum.ErrorCancelling, subscriptionId))
		end
	end, { dispatch })

	return {
		onCancel = onCancel,
		onConfirm = onConfirm,
		expirationDate = expirationDate,
		subscriptionId = subscriptionId,
	}
end

return useCancelUserSubscriptionRequestPromptProps