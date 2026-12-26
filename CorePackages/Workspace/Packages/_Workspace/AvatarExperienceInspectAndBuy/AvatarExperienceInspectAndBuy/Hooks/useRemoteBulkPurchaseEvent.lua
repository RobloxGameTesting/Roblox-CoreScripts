local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Types = require(AvatarExperienceInspectAndBuy.Types)
local SharedFlags = require(parent.SharedFlags)
local FIntBulkPurchaseRequestLimit = SharedFlags.FIntBulkPurchaseRequestLimit
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local bulkPurchaseUtils = require(AvatarExperienceInspectAndBuy.Utils.bulkPurchaseUtils)
local buildBulkPurchaseAnalyticsPayload = require(AvatarExperienceInspectAndBuy.Utils.buildBulkPurchaseAnalyticsPayload)
local tutils = require(parent.tutils)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local ItemSelectionStoreContext = require(AvatarExperienceInspectAndBuy.Contexts.ItemSelectionStoreContext)
local useItemSelectionStore = ItemSelectionStoreContext.useItemSelectionStore
local createItemSelectionStore = require(AvatarExperienceInspectAndBuy.Stores.createItemSelectionStore)

local function fn(p)
	return {
		assets = p.assets,
		bundles = p.bundles,
	}
end

local function fn2(p)
	return p.collectibleResellableInstances
end

local function useRemoteBulkPurchaseEvent(player, p)
	local result = useSelector(fn, tutils.deepEqual)
	local collectibleResellableInstances = useSelector(fn2, tutils.deepEqual)

	local itemSelectionStore = useItemSelectionStore()
	local signalState = useSignalState(itemSelectionStore.getItemDataMap)

	local bulkPurchaseEligibleItems = React.useMemo(function()
		return bulkPurchaseUtils.getBulkPurchaseEligibleItems(player, result, signalState)
	end, { player, result, signalState })

	local callback = React.useCallback(
		function()
			coroutine.wrap(function()
				local serverSideBulkPurchaseEvent = RobloxReplicatedStorage:WaitForChild(
					"ServerSideBulkPurchaseEvent",
					math.huge
				)

				serverSideBulkPurchaseEvent:FireServer(bulkPurchaseEligibleItems.requestedItems)

				for _, requestedItem in bulkPurchaseEligibleItems.requestedItems do
					local itemType = requestedItem.itemType
					local itemType2
					if itemType == Enum.AvatarItemType.Asset.Value then
						itemType2 = ItemTypeEnum.Asset
					else
						itemType2 = ItemTypeEnum.Bundle
					end
					local id = tostring(requestedItem.id)

					local storedData = signalState and signalState[id]
					local bulkPurchaseAnalyticsPayload = buildBulkPurchaseAnalyticsPayload({
						itemId = id,
						itemType = itemType2,
						assetsMap = result.assets,
						bundlesMap = result.bundles,
						collectibleResellableInstances = collectibleResellableInstances,
						storedData = storedData,
					})
					if bulkPurchaseAnalyticsPayload then
						p.reportPurchaseAttemptUnifiedEvent(itemType2, id, bulkPurchaseAnalyticsPayload)
					end
				end
			end)()
		end,
		{
			bulkPurchaseEligibleItems,
			signalState,
			result,
			collectibleResellableInstances,
			p.reportPurchaseAttemptUnifiedEvent,
		}
	)

	local hasRequestedItems = React.useMemo(function()
		if bulkPurchaseEligibleItems.requestedItems then
			return #bulkPurchaseEligibleItems.requestedItems <= FIntBulkPurchaseRequestLimit
				and #bulkPurchaseEligibleItems.requestedItems > 0
		end
		return false
	end, { bulkPurchaseEligibleItems })

	return callback, hasRequestedItems, bulkPurchaseEligibleItems.totalPrice or 0
end

return useRemoteBulkPurchaseEvent