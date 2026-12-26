local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)
local Promise = require(parent.Promise)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local CatalogNetworking = require(parent.CatalogNetworking)
local useSignalState = require(parent.SignalsReact).useSignalState

local useLocalUserId = RobloxAppHooks.useLocalUserId

local Enums = require(ProfilePlatform.Common.Enums)
local myRoduxNetworkingImpl = require(ProfilePlatform.Networking.myRoduxNetworkingImpl)

local InspectAvatarUtils = require(script.Parent.InspectAvatarUtils)
local Types = require(ProfilePlatform.Common.Types)

local PurchaseDetailsStore = CatalogNetworking.PurchaseDetailsStore
local CollectibleProductIdStore = CatalogNetworking.CollectibleProductIdStore
local BundleOwnershipStore = CatalogNetworking.BundleOwnershipStore
local ItemDetailsStore = CatalogNetworking.ItemDetailsStore

local function useLookApiData(list)
	local cache = useSignalState(PurchaseDetailsStore.getCache)
	local responseIds, setResponseIds = React.useState({})
	local isLoading, setIsLoading = React.useState(true)

	React.useEffect(function()
		if #list == 0 then
			setIsLoading(false)
			return
		end
		local array = Dash.collectArray(list, function(_, p)
			if p.itemType ~= Enums.ItemTypes.Bundle then
				return { id = tonumber(p.assetId) or p.assetId }
			end
			return nil
		end)
		if #array == 0 then
			setIsLoading(false)
			return
		end

		setIsLoading(true)
		setResponseIds({})
		PurchaseDetailsStore.fetchAll(myRoduxNetworkingImpl, array)
			:andThen(function(p)
				if p and p.look and p.look.items then
					local mapped = Dash.map(p.look.items, function(item)
						return tostring(item.id)
					end)
					setResponseIds(mapped)
				end
			end, function(err)
				warn("[useInspectAvatarData] Failed to fetch purchase details:", tostring(err))
			end)
			:finally(function()
				setIsLoading(false)
			end)
	end, { list })

	return {
		responseIds = responseIds,
		cache = cache,
		isLoading = isLoading,
	}
end

local function useCatalogEnrichment(lookApiData, list)
	local catalogDetails = useSignalState(ItemDetailsStore.getCache)
	local isCatalogLoading, setIsCatalogLoading = React.useState(true)
	local collectibleCache = useSignalState(CollectibleProductIdStore.getCache)
	local ownershipCache = useSignalState(BundleOwnershipStore.getCache)

	React.useEffect(function()
		if lookApiData.isLoading then
			return
		end
		if #list == 0 then
			setIsCatalogLoading(false)
			return
		end

		local itemTypesByAssetId = {}
		local assetIds = {}
		for _, item in list do
			itemTypesByAssetId[tostring(item.assetId)] = item.itemType or "Asset"
			if item.itemType == Enums.ItemTypes.Bundle then
				local assetId = tonumber(item.assetId)
				if assetId then
					table.insert(assetIds, assetId)
				end
			end
		end

		local list2 = {}
		local idSet = {}

		for _, responseId in lookApiData.responseIds do
			local id = tonumber(responseId)
			if id and not idSet[responseId] then
				idSet[responseId] = true
				table.insert(list2, {
					id = id,
					itemType = itemTypesByAssetId[responseId] or "Bundle",
				})
			end
		end

		for _, item in list do
			local assetId = tostring(item.assetId)
			local assetId2 = tonumber(item.assetId)
			if assetId2 and not idSet[assetId] then
				idSet[assetId] = true
				table.insert(list2, {
					id = assetId2,
					itemType = item.itemType or "Asset",
				})
			end
		end

		if #list2 == 0 and #assetIds == 0 then
			setIsCatalogLoading(false)
			return
		end

		setIsCatalogLoading(true)

		local v
		if #list2 > 0 then
			v = ItemDetailsStore.fetchAndCache(myRoduxNetworkingImpl, list2)
		else
			v = Promise.resolve()
		end

		local v2 = if #assetIds > 0
			then BundleOwnershipStore.fetchAndCache(myRoduxNetworkingImpl, assetIds):catch(function(err)
				warn("[useInspectAvatarData] Failed to fetch bundle ownership:", tostring(err))
			end)
			else Promise.resolve()

		Promise.all({ v, v2 }):andThen(function()
			setIsCatalogLoading(false)
		end)
			:catch(function(err)
				warn("[useInspectAvatarData] Failed to fetch catalog details:", tostring(err))
				setIsCatalogLoading(false)
			end)
	end, { lookApiData.responseIds, lookApiData.isLoading, list })

	React.useEffect(function()
		local collectibleItemIds = {}
		local collectibleItemIdSet = {}
		for _, item in list do
			local catalogDetail = catalogDetails[tostring(item.assetId)]
			if not catalogDetail or not catalogDetail.collectibleItemId then
				continue
			end
			local collectibleItemId = catalogDetail.collectibleItemId
			if collectibleItemIdSet[collectibleItemId] then
				continue
			end
			local flag = item.itemType == Enums.ItemTypes.Bundle and not catalogDetail.isOffSale
			local hasResellers = catalogDetail.hasResellers == true
			if flag or hasResellers then
				collectibleItemIdSet[collectibleItemId] = true
				table.insert(collectibleItemIds, collectibleItemId)
			end
		end

		for _, responseId in lookApiData.responseIds do
			local catalogDetail = catalogDetails[responseId]
			if not catalogDetail or not catalogDetail.collectibleItemId then
				continue
			end
			local collectibleItemId = catalogDetail.collectibleItemId
			if collectibleItemIdSet[collectibleItemId] then
				continue
			end
			if catalogDetail.hasResellers == true then
				collectibleItemIdSet[collectibleItemId] = true
				table.insert(collectibleItemIds, collectibleItemId)
			end
		end

		if #collectibleItemIds == 0 then
			return
		end
		CollectibleProductIdStore.fetchAndCache(myRoduxNetworkingImpl, collectibleItemIds):catch(function(err)
			warn("[useInspectAvatarData] Failed to fetch collectible product IDs:", tostring(err))
		end)
	end, { catalogDetails, list, lookApiData.responseIds })

	return {
		catalogDetails = catalogDetails,
		isCatalogLoading = isCatalogLoading,
		ownershipCache = ownershipCache,
		collectibleCache = collectibleCache,
	}
end

local function useInspectAvatarData(list)
	local localUserId = useLocalUserId()
	local lookApiData = useLookApiData(list)
	local catalogEnrichment = useCatalogEnrichment(lookApiData, list)

	local displayItems = React.useMemo(
		function()
			if #list == 0 then
				return {}
			end

			local assetIdSet = {}
			for _, item in list do
				assetIdSet[tostring(item.assetId)] = true
			end

			local bundleComponentIds = InspectAvatarUtils.collectBundleComponentIds(
				lookApiData.responseIds,
				lookApiData.cache
			)
			local itemData = {}
			local responseIdSet = {}

			for _, responseId in lookApiData.responseIds do
				local entry = lookApiData.cache[responseId]
				if not entry then
					continue
				end
				responseIdSet[responseId] = true
				if not entry.assetsInBundle and bundleComponentIds[responseId] then
					continue
				end
				local catalogDetail = catalogEnrichment.catalogDetails[responseId]
				if not catalogDetail then
					continue
				end
				local resaleProductId
				if catalogDetail.collectibleItemId then
					local collectible = catalogEnrichment.collectibleCache[catalogDetail.collectibleItemId]
					resaleProductId = if collectible then collectible.resaleProductId else nil
				end
				table.insert(
					itemData,
					InspectAvatarUtils.buildItemData(catalogDetail, entry, assetIdSet, nil, nil, resaleProductId)
				)
			end

			for _, item in list do
				local assetId = tostring(item.assetId)
				if responseIdSet[assetId] or bundleComponentIds[assetId] then
					continue
				end
				local catalogDetail = catalogEnrichment.catalogDetails[assetId]
				if catalogDetail then
					local productId
					local resaleProductId
					if catalogDetail.collectibleItemId then
						local collectible = catalogEnrichment.collectibleCache[catalogDetail.collectibleItemId]
						if collectible then
							productId = collectible.productId
							resaleProductId = collectible.resaleProductId
						end
					end
					local ownership = catalogEnrichment.ownershipCache[assetId]
					table.insert(
						itemData,
						InspectAvatarUtils.buildItemData(
							catalogDetail,
							nil,
							assetIdSet,
							productId,
							ownership,
							resaleProductId
						)
					)
				end
			end

			return InspectAvatarUtils.sortDisplayItems(itemData)
		end,
		{
			lookApiData.responseIds,
			lookApiData.cache,
			list,
			catalogEnrichment.catalogDetails,
			catalogEnrichment.collectibleCache,
			catalogEnrichment.ownershipCache,
		}
	)

	local ownedAssetIds = React.useMemo(function()
		local result = {}
		local idSet = {}
		for _, displayItem in displayItems do
			if not displayItem.isOwned then
				continue
			end

			if #displayItem.bundleAssetIds > 0 then
				for _, bundleAssetId in displayItem.bundleAssetIds do
					if not idSet[bundleAssetId] then
						idSet[bundleAssetId] = true
						table.insert(result, bundleAssetId)
					end
				end
			else
				local id = tonumber(displayItem.id)
				local itemSubType = if displayItem.itemSubType then tonumber(displayItem.itemSubType) else nil
				if
					id
					and (not itemSubType or InspectAvatarUtils.isWearableAssetType(itemSubType))
					and not idSet[id]
				then
					idSet[id] = true
					table.insert(result, id)
				end
			end
		end
		return result
	end, { displayItems })

	return {
		displayItems = displayItems,
		ownedAssetIds = ownedAssetIds,
		localUserId = localUserId,
		isLoading = lookApiData.isLoading or catalogEnrichment.isCatalogLoading,
	}
end

return useInspectAvatarData