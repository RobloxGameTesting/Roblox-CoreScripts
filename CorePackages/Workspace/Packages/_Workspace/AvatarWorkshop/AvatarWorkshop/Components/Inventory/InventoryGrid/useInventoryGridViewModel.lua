local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)
local AvatarInventory = require(parent.DataHydration.AvatarInventory)

local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)
local AvatarCompatibilityState = require(AvatarWorkshop.Enums.AvatarCompatibilityState)
local useAvatarCompatibility = require(AvatarWorkshop.Hooks.useAvatarCompatibility)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)
local Screens = require(AvatarWorkshop.Navigation.Screens)
local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)
local FFlagAXAvatarWorkshopOutfitBackgrounds = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopOutfitBackgrounds)

local AvatarBackground =
	if FFlagAXAvatarWorkshopOutfitBackgrounds then require(parent.DataHydration.AvatarBackground) else nil

local usePinnedOutfitId = require(AvatarWorkshop.Hooks.usePinnedOutfitId)
local useStartSaveAvatarFlow = require(AvatarWorkshop.Hooks.useStartSaveAvatarFlow)
local getInventoryPageStore = require(AvatarWorkshop.Stores.Getters.getInventoryPageStore)
local getUiStateStore = require(AvatarWorkshop.Stores.Getters.getUiStateStore)
local FFlagAvatarWorkshopPreviewAnimations = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewAnimations)
local getUniverseId = require(AvatarWorkshop.Utils.getUniverseId)
local getEquippedAssetIdsOfTypes = require(AvatarWorkshop.Utils.getEquippedAssetIdsOfTypes)
local getOutfitKind = require(AvatarWorkshop.Utils.getOutfitKind)
local getPreviewAnimationRequest = require(AvatarWorkshop.Utils.getPreviewAnimationRequest)
local getOutfitAvatarState = require(AvatarWorkshop.Utils.getOutfitAvatarState)
local isWearingOutfit = require(AvatarWorkshop.Utils.isWearingOutfit)
local pinEquippedItems = require(AvatarWorkshop.Utils.pinEquippedItems)
local FFlagAvatarWorkshopCompatibilityWarnings = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopCompatibilityWarnings)
local InventoryGridConstants = require(script.Parent.InventoryGridConstants)
local InventoryGridTypes = require(script.Parent.InventoryGridTypes)

local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState
local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local ThumbnailType = Foundation.Enums.ThumbnailType

local assetTypeFromId = AvatarAssetTypeMappings.assetTypeFromId

local function doNothing() end

local function getPinnedAssets(signalState, assetTypes)
	local pinnedAssets = { ids = {}, assetTypes = {} }
	for _, assetType in assetTypes do
		for _, equippedAssetIdsOfType in getEquippedAssetIdsOfTypes(signalState, { assetType }) do
			table.insert(pinnedAssets.ids, equippedAssetIdsOfType)
			pinnedAssets.assetTypes[equippedAssetIdsOfType] = assetType
		end
	end
	return pinnedAssets
end

local function useInventoryGridViewModel(p)
	local pageData = p.pageData
	local getAssetCardState = p.getAssetCardState
	local assetTypes = pageData.assetTypes
	local showTitles = pageData.showTitles == true
	local tokens = useTokens()

	local inventoryPageStore = getInventoryPageStore(pageData)
	local signalState = useSignalState(getUiStateStore)
	local signalState2 = useSignalState(getAvatarStateStore)
	local signalState3 = useSignalState(inventoryPageStore.getEntries)
	local signalState4 = useSignalState(inventoryPageStore.getIsFetching)
	local signalState5 = useSignalState(inventoryPageStore.getDidInitialFetch)
	local signalState6 = useSignalState(inventoryPageStore.getHasLoadedPage)
	local signalState7 = useSignalState(inventoryPageStore.getHasFetchError)
	local signalState8 = useSignalState(inventoryPageStore.getLastPageReached)
	local lastMeasuredGridWidth = useSignalState(signalState.getLastMeasuredGridWidth)
	local signalState9 = useSignalState(signalState2.getEquippedAssetIds)
	local signalState10 = useSignalState(signalState2.getAvatarState)
	local avatarCompatibility = if FFlagAvatarWorkshopCompatibilityWarnings then useAvatarCompatibility() else nil

	local fetchNextPage = inventoryPageStore.fetchNextPage
	local startSaveAvatarFlow = useStartSaveAvatarFlow()

	local flag = pageData == InventoryPagesData[Screens.Inventory.Avatars]

	local flag2 = #signalState3 > 0
	React.useEffect(function()
		if not (flag2 or signalState4 or signalState7 or signalState8) then
			fetchNextPage()
		end
	end, { flag2, signalState4, signalState7, signalState8, fetchNextPage })

	local state, setState = React.useState(function()
		return if assetTypes and signalState10 then getPinnedAssets(signalState10, assetTypes) else nil
	end)

	React.useEffect(function()
		if state == nil and assetTypes and signalState10 then
			setState(getPinnedAssets(signalState10, assetTypes))
		end
	end, { state, assetTypes, signalState10 })

	local callback
	if FFlagAvatarWorkshopPreviewAnimations then
		local current = React.useRef({}).current
		React.useEffect(function()
			return function()
				signalState.clearPreviewAnimationRequest(current)
			end
		end, { signalState, current })
		callback = React.useCallback(function(p: number?)
			local previewAnimationRequest = getPreviewAnimationRequest(pageData, p)
			if previewAnimationRequest then
				signalState.setPreviewAnimationRequest(previewAnimationRequest, current)
			end
		end, { pageData, signalState, current })
	end

	local pinnedOutfitId = if FFlagAXAvatarWorkshopPinning then usePinnedOutfitId(getUniverseId()) else nil

	local result = React.useMemo(function()
		return if state then pinEquippedItems(signalState3, state.ids) else signalState3
	end, { signalState3, state })

	local v = result
	if FFlagAXAvatarWorkshopPinning then
		v = React.useMemo(function()
			if pinnedOutfitId == nil or not flag then
				return result
			end

			local result2 = {}
			for _, v in result do
				if v.itemType == "Outfit" and v.itemId == pinnedOutfitId then
					table.insert(result2, 1, v)
				else
					table.insert(result2, v)
				end
			end
			return result2
		end, { result, pinnedOutfitId, flag })
	end

	local items = React.useMemo(
		function()
			local result = table.create(#v + (flag and 1 or 0))

			if flag then
				table.insert(result, {
					id = InventoryGridConstants.ADD_NEW_ITEM_ID,
					image = "",
					isSelected = false,
					onActivated = function()
						startSaveAvatarFlow()
					end,
				})
			end

			for _, v2 in v do
				local itemId = v2.itemId
				local item = inventoryPageStore.getItem(v2)

				local isSelected = false
				local onActivated = doNothing

				local showCompatibilityFlag
				if FFlagAvatarWorkshopCompatibilityWarnings then
					showCompatibilityFlag = false
				end

				local avatarBackgroundImageUrl

				if v2.itemType == "Outfit" then
					local outfitDetail = if item then item.outfitDetail else nil
					if item and outfitDetail then
						local outfitKind = getOutfitKind(item.itemCategory.itemSubType, outfitDetail)
						isSelected = signalState10 ~= nil
							and isWearingOutfit(getOutfitAvatarState(itemId, outfitDetail), outfitKind, signalState10)

						if FFlagAvatarWorkshopCompatibilityWarnings then
							showCompatibilityFlag = avatarCompatibility ~= nil
								and avatarCompatibility.isAvatarAffected ~= nil
								and outfitKind == "EditableAvatar"
								and avatarCompatibility.isAvatarAffected(getOutfitAvatarState(itemId, outfitDetail))
						end
						onActivated = function()
							signalState2.toggleOutfit(outfitDetail, outfitKind)
						end
					end

					if FFlagAXAvatarWorkshopOutfitBackgrounds and outfitDetail then
						local background = outfitDetail.background
						local backgroundAsset = if background then background.backgroundAsset else nil
						local id = if backgroundAsset then tonumber(backgroundAsset.id) else nil

						if id and id > 0 then
							avatarBackgroundImageUrl = AvatarBackground.getAvatarBackgroundImageUrl(id)
						end
					end
				else
					local number = tonumber(itemId)

					local v3 = if item then assetTypeFromId[item.itemCategory.itemSubType]
						elseif state then state.assetTypes[itemId]
						else nil

					if number and v3 and getAssetCardState then
						local assetCardState = getAssetCardState(number)
						isSelected = assetCardState.isSelected
						onActivated = assetCardState.onActivated
					elseif number and v3 then
						isSelected = signalState9[number] == true
						onActivated = function()
							signalState2.toggleAsset(number, v3, assetTypes)
						end
					end
				end

				if callback and onActivated ~= doNothing then
					local fn = onActivated
					local v3 = if v2.itemType ~= "Outfit" then tonumber(itemId) else nil
					onActivated = function()
						fn()
						callback(v3)
					end
				end

				table.insert(result, {
					id = itemId,
					image = if v2.itemType == "Outfit"
						then getRbxThumb(ThumbnailType.Outfit, itemId, ThumbnailSize.Medium)
						else getRbxThumb(ThumbnailType.Asset, itemId, ThumbnailSize.Medium),
					backgroundImage = avatarBackgroundImageUrl,
					title = if showTitles and item then item.itemName else nil,
					isSelected = isSelected,
					showCompatibilityFlag = showCompatibilityFlag,
					isPinned = if FFlagAXAvatarWorkshopPinning
						then v2.itemType == "Outfit" and pinnedOutfitId == itemId
						else nil,

					onActivated = onActivated,
				})
			end

			return result
		end,
		{
			v,
			state,
			inventoryPageStore,
			signalState2,
			signalState9,
			signalState10,
			flag,
			startSaveAvatarFlow,
			showTitles,
			assetTypes,
			getAssetCardState,
			callback,
			if FFlagAXAvatarWorkshopPinning then pinnedOutfitId else nil,
			if FFlagAvatarWorkshopCompatibilityWarnings then avatarCompatibility else nil,
		}
	)

	local v2 = flag2 or flag and signalState6
	local flag3 = #items > 0

	return {
		items = items,
		tileShape = pageData.tileShape or "Square",

		isLoadingInitialPage = (signalState4 or flag and not signalState5 and not signalState7) and not v2,
		isLoadingNextPage = signalState4 and v2,

		isEmpty = signalState5 and signalState8 and not signalState4 and not signalState7 and not flag3,
		hasFetchError = signalState7 and not v2,
		hasNextPageError = signalState7 and v2,
		fallbackNumColumns = 5,

		minItemWidth = tokens.Size.Size_2000,
		minColumns = 3,
		lastMeasuredGridWidth = lastMeasuredGridWidth,
		onGridWidthChanged = signalState.setLastMeasuredGridWidth,
		rowGap = tokens.Gap.Medium,
		columnGap = tokens.Gap.Medium,
		contentPaddingY = tokens.Padding.Large,
		showPresetBanner = if FFlagAvatarWorkshopCompatibilityWarnings
			then flag and avatarCompatibility ~= nil and avatarCompatibility.state == AvatarCompatibilityState.PresetAvatars
			else nil,

		onEndReached = if signalState7 then nil else fetchNextPage,
		onRetry = fetchNextPage,
	}
end

return useInventoryGridViewModel