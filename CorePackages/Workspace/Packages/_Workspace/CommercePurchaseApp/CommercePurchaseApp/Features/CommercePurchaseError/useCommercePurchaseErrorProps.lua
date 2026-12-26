local CommerceService = game:GetService("CommerceService")
local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local CommercePurchaseEnded = require(CommercePurchaseApp.Store.Actions.CommercePurchaseEnded)
local selectErrorCode = require(CommercePurchaseApp.Store.Selectors.selectErrorCode)
local selectCommerceProductId = require(CommercePurchaseApp.Store.Selectors.selectCommerceProductId)
local ErrorCodeEnum = require(CommercePurchaseApp.Enums.ErrorCodeEnum)

local CommercePurchaseError = require(script.Parent.CommercePurchaseError)

local function useCommercePurchaseErrorProps()
	local errorCode = useSelector(selectErrorCode)
	local result = useSelector(selectCommerceProductId)
	local dispatch = useDispatch()

	local onDismiss = React.useCallback(function()
		CommerceService:SignalPromptCommerceProductPurchaseFinished(result, false)
		dispatch(CommercePurchaseEnded())
	end, { result, dispatch })

	return {
		onDismiss = onDismiss,
		errorCode = errorCode,
	}
end

return useCommercePurchaseErrorProps