local MarketplaceService = game:GetService("MarketplaceService")
local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local BulkPurchaseEnded = require(BulkPurchaseApp.Store.Actions.BulkPurchaseEnded)
local selectPurchaseResults = require(BulkPurchaseApp.Store.Selectors.selectPurchaseResults)

local BulkPurchaseSuccess = require(script.Parent.BulkPurchaseSuccess)

local function useBulkPurchaseSuccessProps()
	local dispatch = useDispatch()
	local result = useSelector(selectPurchaseResults)

	local itemCount = 0
	for _, item in result.Items do
		if item.status == Enum.MarketplaceItemPurchaseStatus.Success then
			itemCount += 1
		end
	end

	local function onDismiss()
		MarketplaceService:signalPromptBulkPurchaseFinished(1, result)
		dispatch(BulkPurchaseEnded())
	end

	return {
		onDismiss = onDismiss,
		itemCount = itemCount,
	}
end

return useBulkPurchaseSuccessProps