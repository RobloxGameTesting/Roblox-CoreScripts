local MarketplaceService = game:GetService("MarketplaceService")
local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local BulkPurchaseEnded = require(BulkPurchaseApp.Store.Actions.BulkPurchaseEnded)
local selectPurchaseResults = require(BulkPurchaseApp.Store.Selectors.selectPurchaseResults)
local selectErrorCode = require(BulkPurchaseApp.Store.Selectors.selectErrorCode)
local selectErrorMetadata = require(BulkPurchaseApp.Store.Selectors.selectErrorMetadata)
local ErrorCodeEnum = require(BulkPurchaseApp.Enums.ErrorCodeEnum)

local BulkPurchaseError = require(script.Parent.BulkPurchaseError)

local function useBulkPurchaseErrorProps()
	local result = useSelector(selectPurchaseResults)
	local errorCode = useSelector(selectErrorCode)
	local errorMetadata = useSelector(selectErrorMetadata)
	local dispatch = useDispatch()

	local onDismiss = React.useCallback(function()
		MarketplaceService:signalPromptBulkPurchaseFinished(3, result)
		dispatch(BulkPurchaseEnded())
	end, { result, dispatch })

	return {
		onDismiss = onDismiss,
		errorCode = errorCode,
		errorMetadata = errorMetadata,
	}
end

return useBulkPurchaseErrorProps