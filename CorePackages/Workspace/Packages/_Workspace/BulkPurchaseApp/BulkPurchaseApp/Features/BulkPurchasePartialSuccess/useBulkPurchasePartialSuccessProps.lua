local MarketplaceService = game:GetService("MarketplaceService")
local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local BulkPurchaseEnded = require(BulkPurchaseApp.Store.Actions.BulkPurchaseEnded)
local selectPurchaseResults = require(BulkPurchaseApp.Store.Selectors.selectPurchaseResults)
local getThumbnailUrl = require(BulkPurchaseApp.Utils.getThumbnailUrl)
local Types = require(BulkPurchaseApp.Store.Types)

local BulkPurchasePartialSuccess = require(script.Parent.BulkPurchasePartialSuccess)

local function createBulkPurchasePartialSuccessItem(data, status) -- 1 equivalent call inferred from this helper
	return {
		id = data.id,
		image = getThumbnailUrl(data.id, data.type),
		name = data.name,
		status = status,
	}
end

local function selectBulkPurchasePartialSuccessState(data)
	local successfulItems = {}
	local unsuccessfulItems = {}
	local robuxSpent = 0
	if data.itemData and data.itemStatuses then
		for _, data2 in data.itemData do
			local itemStatus = data.itemStatuses[data2.id]
			local bulkPurchasePartialSuccessItem = createBulkPurchasePartialSuccessItem(data2, itemStatus) -- inferred equivalent call
			if itemStatus == Enum.MarketplaceItemPurchaseStatus.Success then
				robuxSpent += data2.priceRobux
				table.insert(successfulItems, bulkPurchasePartialSuccessItem)
			elseif itemStatus then
				table.insert(unsuccessfulItems, bulkPurchasePartialSuccessItem)
			end
		end
	end
	return {
		robuxSpent = robuxSpent,
		currentBalance = data.balance or 0,
		unsuccessfulItems = unsuccessfulItems,
		successfulItems = successfulItems,
	}
end

local function useBulkPurchasePartialSuccessProps()
	local result = useSelector(selectPurchaseResults)
	local result2 = useSelector(selectBulkPurchasePartialSuccessState)
	local dispatch = useDispatch()

	local onDismiss = React.useCallback(function()
		MarketplaceService:signalPromptBulkPurchaseFinished(1, result)
		dispatch(BulkPurchaseEnded())
	end, { result, dispatch })

	return {
		onDismiss = onDismiss,
		successfulItems = result2.successfulItems,
		unsuccessfulItems = result2.unsuccessfulItems,
		robuxSpent = result2.robuxSpent,
		currentBalance = result2.currentBalance,
	}
end

return useBulkPurchasePartialSuccessProps