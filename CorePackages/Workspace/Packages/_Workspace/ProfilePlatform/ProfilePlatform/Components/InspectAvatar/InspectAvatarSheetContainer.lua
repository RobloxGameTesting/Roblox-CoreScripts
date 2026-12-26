local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local UserLib = require(parent.UserLib)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)

local Constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local Constants2 = require(ProfilePlatform.Common.Constants)
local Enums = require(ProfilePlatform.Common.Enums)
local useAvatarBackgroundFromWrapper = require(ProfilePlatform.Hooks.useAvatarBackgroundFromWrapper)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useMarketplaceAnalyticsContext = require(ProfilePlatform.Hooks.useMarketplaceAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)

local useProfileCardWidth = require(parent.ProfilePlatformCommon).Hooks.useProfileCardWidth
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)

local FFlagSocialEnableProfileInspectAndBuyAnalytics = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuyAnalytics
local FFlagProfileInspectAvatarBackground = require(ProfilePlatform.Flags.FFlagProfileInspectAvatarBackground)
local FFlagProfileUnifiedPurchaseLogging = require(ProfilePlatform.Flags.FFlagProfileUnifiedPurchaseLogging)
local FFlagProfileInspectAvatarSpin = require(parent.SharedFlags).FFlagProfileInspectAvatarSpin
local FFlagProfileInspectAvatarSlideIn = require(parent.SharedFlags).FFlagProfileInspectAvatarSlideIn

local GetInspectAvatarHeroStore =
	if FFlagProfileInspectAvatarSlideIn then require(ProfilePlatform.Stores.GetInspectAvatarHeroStore) else nil

local useInspectAvatarSlideIn =
	if FFlagProfileInspectAvatarSlideIn then require(script.Parent.SlideIn.useInspectAvatarSlideIn) else nil

local useProfileScrollContext = require(ProfilePlatform.Contexts.ProfileScrollContext.useProfileScrollContext)
local EditProfileBackground = require(parent.EditProfileBackground)

local useInspectAvatarData = require(script.Parent.useInspectAvatarData)
local InspectAvatarUtils = require(script.Parent.InspectAvatarUtils)
local InspectAvatarSheet = require(script.Parent.InspectAvatarSheet)
local Types = require(script.Parent.SpinnableAvatarViewport.Types)
local Types2 = require(ProfilePlatform.Common.Types)
local sendProfilePurchaseEvents = require(ProfilePlatform.Analytics.sendProfilePurchaseEvents)

local isItemPurchasable = InspectAvatarUtils.isItemPurchasable
local getPriceStatus = InspectAvatarUtils.getPriceStatus
local PriceStatusEnum = InspectAvatarUtils.PriceStatusEnum

local dict = {
	pin = "InspectAvatarPin",
	callout = "InspectAvatarCallout",
}

local function isFullyOnScreen(viewportFrame): boolean
	local layerCollector = viewportFrame:FindFirstAncestorWhichIsA("LayerCollector")
	if not layerCollector then
		return false
	end
	local absolutePosition = viewportFrame.AbsolutePosition
	local absoluteSize = viewportFrame.AbsoluteSize
	local absoluteSize2 = layerCollector.AbsoluteSize
	return absoluteSize.X > 0
		and absoluteSize.Y > 0
		and absolutePosition.X >= 0
		and absolutePosition.Y >= 0
		and absolutePosition.X + absoluteSize.X <= absoluteSize2.X
		and absolutePosition.Y + absoluteSize.Y <= absoluteSize2.Y
end

local function InspectAvatarSheetContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local marketplaceAnalyticsContext = useMarketplaceAnalyticsContext()
	local robuxBalance = RobloxAppHooks.useLocalRobuxBalance()
	local profileFormFactor = useProfileFormFactor()
	local isWide = profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide

	local profileId = profileWrapperContext.profileId

	local result = useSelector(function(p)
		return p.TopBar.statusBarHeight
	end)

	local topOffset = if isWide then 0 else result
	local cardWidth = useProfileCardWidth()

	local avatarViewportHeight = if isWide then 400 else math.floor(cardWidth * 0.75)

	local profileJsonComponent = useProfileJsonComponent(Enums.Components.UserProfileHeader)
	local username = profileJsonComponent.names and profileJsonComponent.names.username or ""

	local rbxthumb = getRbxthumbWithTypeSizeAndOptions(
		profileId,
		Constants.RbxthumbTypes.Avatar,
		Constants2.AVATAR_THUMBNAIL_SIZE
	)

	local avatarBackgroundFromWrapper
	if FFlagProfileInspectAvatarBackground then
		avatarBackgroundFromWrapper = useAvatarBackgroundFromWrapper()
	end

	local assets = useProfileJsonComponent(Enums.Components.CurrentlyWearing).assets or {}

	local inspectAvatarData = useInspectAvatarData(assets)
	local displayItems = inspectAvatarData.displayItems

	local selectedItems, setSelectedItems = React.useState({})
	local ref = React.useRef({})

	React.useEffect(function()
		if #displayItems == 0 then
			return
		end
		local idSet = {}
		local flag = false
		for _, displayItem in displayItems do
			local id = displayItem.id
			if isItemPurchasable(displayItem) and not ref.current[id] then
				ref.current[id] = true
				idSet[id] = true
				flag = true
			end
		end
		if not flag then
			return
		end
		setSelectedItems(function(p)
			return Dash.join(p, idSet)
		end)
	end, { displayItems })

	local onToggleItem = React.useCallback(function(key: string)
		setSelectedItems(function(dict)
			return Dash.join(dict, { [key] = not dict[key] })
		end)
	end, {})

	local result2 = React.useMemo(function()
		if FFlagProfileInspectAvatarSpin then
			local displayItems2 = {}
			for _, displayItem in displayItems do
				if displayItem.id and selectedItems[displayItem.id] then
					table.insert(displayItems2, displayItem)
				end
			end
			return InspectAvatarUtils.buildPurchaseRequest(displayItems2, FFlagProfileUnifiedPurchaseLogging)
		end
		local lineItems = {}
		local totalPrice = 0
		local count = 0
		local purchasedWearIds = {}
		local purchasedItemIds = {}
		local purchasedBundleIds = {}

		local purchasedItems = if FFlagProfileUnifiedPurchaseLogging then {} else nil
		local idSet = {}
		for _, displayItem in displayItems do
			if not displayItem.id then
				continue
			end
			local id = displayItem.id
			if selectedItems[id] and isItemPurchasable(displayItem) then
				local effectivePrice = InspectAvatarUtils.getEffectivePrice(displayItem)
				local priceStatus = getPriceStatus(displayItem)
				local productId
				if priceStatus == PriceStatusEnum.PurchaseFromResale and displayItem.collectibleItemDetails then
					productId = displayItem.collectibleItemDetails.collectibleLowestAvailableResaleProductId
						or displayItem.collectibleProductId
				else
					productId = displayItem.collectibleProductId
				end
				table.insert(lineItems, {
					collectibleProductId = productId,
					agreedPriceRobux = effectivePrice,
				})
				totalPrice += effectivePrice
				count += 1
				table.insert(purchasedItemIds, id)
				if FFlagProfileUnifiedPurchaseLogging and purchasedItems then
					table.insert(purchasedItems, {
						itemId = id,
						itemType = displayItem.itemType,
						itemSubType = tonumber(displayItem.itemSubType),
						priceInRobux = effectivePrice,
					})
				end
				if displayItem.itemType == Enums.ItemTypes.Bundle then
					table.insert(purchasedBundleIds, id)
				end

				if #displayItem.bundleAssetIds > 0 then
					for _, bundleAssetId in displayItem.bundleAssetIds do
						if not idSet[bundleAssetId] then
							idSet[bundleAssetId] = true
							table.insert(purchasedWearIds, bundleAssetId)
						end
					end
				else
					local id2 = tonumber(displayItem.id)
					if id2 and not idSet[id2] then
						idSet[id2] = true
						table.insert(purchasedWearIds, id2)
					end
				end
			end
		end
		return {
			lineItems = lineItems,
			totalPrice = totalPrice,
			count = count,
			purchasedWearIds = purchasedWearIds,
			purchasedItemIds = purchasedItemIds,
			purchasedBundleIds = purchasedBundleIds,
			purchasedItems = purchasedItems,
		}
	end, { displayItems, selectedItems })

	local wearTypeMap = React.useMemo(function()
		local typesById = {}
		for _, displayItem in displayItems do
			local id = tonumber(displayItem.id)
			local itemSubType = tonumber(displayItem.itemSubType)
			if id and itemSubType then
				typesById[id] = itemSubType
			end
			if displayItem.assetsInBundle then
				for _, v in displayItem.assetsInBundle do
					local id2 = tonumber(v.id)
					local assetType = tonumber(v.assetType)
					if id2 and assetType then
						typesById[id2] = assetType
					end
				end
			end
		end
		return typesById
	end, { displayItems })

	local fn = if FFlagProfileInspectAvatarSpin
		then React.useCallback(
			function(data, source: string, ownedAssetIds)
				if FFlagSocialEnableProfileInspectAndBuyAnalytics then
					profileAnalyticsContext.fireAnalyticsEvent(EventNames.InspectAvatarBuyClicked, {
						profileSessionId = profileWrapperContext.profileSessionId,
						itemIds = table.concat(data.purchasedItemIds, ","),
						totalPrice = data.totalPrice,
						source = source,
					})
				end

				if robuxBalance ~= nil and data.totalPrice > robuxBalance then
					props.navigation.navigate(Enums.Screens.InsufficientRobuxDialog, {
						totalPrice = data.totalPrice,
						robuxBalance = robuxBalance,
					})
					return
				end

				props.navigation.navigate(Enums.Screens.PurchaseConfirmationModal, {
					totalPrice = data.totalPrice,
					itemCount = data.count,
					purchasableLineItems = data.lineItems,
					userId = inspectAvatarData.localUserId,
					purchasedWearIds = data.purchasedWearIds,
					ownedAssetIds = ownedAssetIds,
					purchasedItemIds = data.purchasedItemIds,
					purchasedBundleIds = data.purchasedBundleIds,
					purchasedItems = if FFlagProfileUnifiedPurchaseLogging then data.purchasedItems else nil,
					wearTypeMap = wearTypeMap,
					robuxBalance = robuxBalance,
					source = source,
				})
			end,
			{
				inspectAvatarData.localUserId,
				props.navigation,
				wearTypeMap,
				robuxBalance,
				if FFlagSocialEnableProfileInspectAndBuyAnalytics then profileAnalyticsContext else nil,
				if FFlagSocialEnableProfileInspectAndBuyAnalytics then profileWrapperContext.profileSessionId else nil,
			}
		)
		else nil

	local onBuyAll = React.useCallback(
		function()
			if #result2.lineItems == 0 or not inspectAvatarData.localUserId then
				return
			end
			if FFlagProfileInspectAvatarSpin then
				fn(result2, "buyAll", inspectAvatarData.ownedAssetIds)
				return
			end
			if FFlagSocialEnableProfileInspectAndBuyAnalytics then
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.InspectAvatarBuyClicked, {
					profileSessionId = profileWrapperContext.profileSessionId,
					itemIds = table.concat(result2.purchasedItemIds, ","),
					totalPrice = result2.totalPrice,
				})
			end

			if robuxBalance ~= nil and result2.totalPrice > robuxBalance then
				props.navigation.navigate(Enums.Screens.InsufficientRobuxDialog, {
					totalPrice = result2.totalPrice,
					robuxBalance = robuxBalance,
				})
				return
			end

			props.navigation.navigate(Enums.Screens.PurchaseConfirmationModal, {
				totalPrice = result2.totalPrice,
				itemCount = result2.count,
				purchasableLineItems = result2.lineItems,
				userId = inspectAvatarData.localUserId,
				purchasedWearIds = result2.purchasedWearIds,
				ownedAssetIds = inspectAvatarData.ownedAssetIds,
				purchasedItemIds = result2.purchasedItemIds,
				purchasedBundleIds = result2.purchasedBundleIds,
				purchasedItems = if FFlagProfileUnifiedPurchaseLogging then result2.purchasedItems else nil,

				wearTypeMap = wearTypeMap,
				robuxBalance = robuxBalance,
			})
		end,
		{
			result2,
			inspectAvatarData.localUserId,
			inspectAvatarData.ownedAssetIds,
			props.navigation,
			wearTypeMap,
			robuxBalance,
			if FFlagSocialEnableProfileInspectAndBuyAnalytics then profileAnalyticsContext else nil,
			if FFlagSocialEnableProfileInspectAndBuyAnalytics then profileWrapperContext.profileSessionId else nil,
			if FFlagProfileInspectAvatarSpin then fn else nil,
		}
	)

	local v = if FFlagProfileInspectAvatarSpin
		then React.useCallback(function(id: string)
			if not inspectAvatarData.localUserId or inspectAvatarData.isLoading then
				return
			end
			local foundDisplayItem
			for _, displayItem in displayItems do
				if displayItem.id == id then
					foundDisplayItem = displayItem
					break
				end
			end
			if not foundDisplayItem then
				return
			end
			local purchaseRequest = InspectAvatarUtils.buildPurchaseRequest(
				{ foundDisplayItem },
				FFlagProfileUnifiedPurchaseLogging
			)
			if purchaseRequest.count == 0 then
				return
			end

			fn(purchaseRequest, "callout", {})
		end, { displayItems, inspectAvatarData.localUserId, inspectAvatarData.isLoading, fn })
		else nil

	local onClosed = React.useCallback(function()
		props.navigation.pop()
	end, { props.navigation })

	local isPeekView = if FFlagProfileInspectAvatarSlideIn
		then profileFormFactor.formFactor == Enums.ProfileFormFactor.PeekView
		else nil

	local isPeekViewFullyOpen =
		if FFlagProfileInspectAvatarSlideIn then useProfileScrollContext().isPeekViewFullyOpen else nil

	local scene = if FFlagProfileInspectAvatarSlideIn
		then React.useState(function()
			local scene = GetInspectAvatarHeroStore(false).getScenes(false)[tostring(profileId)]
			if scene and (not isPeekView or isPeekViewFullyOpen and isFullyOnScreen(scene.viewportFrame)) then
				return scene
			end
			return nil
		end)
		else nil

	local reducedMotion
	if FFlagProfileInspectAvatarSlideIn then
		reducedMotion = Foundation.Hooks.usePreferences().reducedMotion == true
	end

	local inspectAvatarSlideIn
	if FFlagProfileInspectAvatarSlideIn then
		inspectAvatarSlideIn = useInspectAvatarSlideIn({
			scene = scene,
			userId = tostring(profileId),
			onClosed = onClosed,
			reducedMotion = reducedMotion,
			keepScroll = isPeekView,
		})
	end

	local v2 = FFlagProfileInspectAvatarSlideIn and scene ~= nil

	local onDismiss = React.useCallback(function()
		props.navigation.pop()
		task.defer(function()
			profileWrapperContext.navigateTo.previousView(false)
		end)
	end, { props.navigation, profileWrapperContext.navigateTo })

	local openItemDetails = React.useCallback(
		function(btnUnitId: string, p: string, btnSortPosition: number?, key)
			profileWrapperContext.navigateTo.itemOrBundleDetails(btnUnitId, p)
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.CatalogItemOpened, {
				btnContext = FFlagProfileInspectAvatarSpin and key and dict[key] or "InspectAvatar",

				btnUnitId = tostring(btnUnitId),
				btnSortPosition = tostring(btnSortPosition),
			})
			profileWrapperContext.externalAnalytics.catalogAnalytics.clickCatalogItemFromProfile(
				marketplaceAnalyticsContext,
				btnUnitId,
				p,
				"InspectAvatar",
				btnSortPosition
			)
		end,
		{
			profileWrapperContext.navigateTo.itemOrBundleDetails,
			profileWrapperContext.externalAnalytics.catalogAnalytics,
			profileAnalyticsContext,
			marketplaceAnalyticsContext,
		}
	)

	local ref2 = if FFlagProfileInspectAvatarSpin then React.useRef(false) else nil

	local v3 = if FFlagProfileInspectAvatarSpin
		then React.useCallback(function()
			if ref2.current then
				return
			end
			ref2.current = true
			if FFlagSocialEnableProfileInspectAndBuyAnalytics then
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.InspectAvatarSpinStarted, {
					profileSessionId = profileWrapperContext.profileSessionId,
				})
			end
		end, { profileAnalyticsContext, profileWrapperContext.profileSessionId })
		else nil

	local ref3 = if FFlagProfileInspectAvatarSpin then React.useRef(nil) else nil

	local v4 = if FFlagProfileInspectAvatarSpin
		then React.useCallback(function(items)
			local list = {}
			local effectivePrices = {}
			for _, item in items do
				table.insert(list, item.id)
				table.insert(effectivePrices, tostring(InspectAvatarUtils.getEffectivePrice(item)))
			end
			local clone = table.clone(list)
			table.sort(clone)
			local current = table.concat(clone, ",")
			if current == ref3.current then
				return
			end
			ref3.current = current
			if FFlagSocialEnableProfileInspectAndBuyAnalytics then
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.InspectAvatarCalloutsShown, {
					profileSessionId = profileWrapperContext.profileSessionId,
					itemIds = table.concat(list, ","),
					prices = table.concat(effectivePrices, ","),
					count = #list,
				})
			end
		end, { profileAnalyticsContext, profileWrapperContext.profileSessionId })
		else nil

	local ref4 = if FFlagProfileInspectAvatarSpin then React.useRef(nil) else nil

	local v5 = if FFlagProfileInspectAvatarSpin
		then React.useCallback(function(p: string, p2: string, p3: number?)
			local current = ref4.current
			if current and current.focusItem(p) then
				return
			end
			openItemDetails(p, p2, p3)
		end, { openItemDetails })
		else nil

	return React.createElement(InspectAvatarSheet, {
		displayItems = displayItems,
		selectedItems = selectedItems,
		isLoading = inspectAvatarData.isLoading,
		username = username,
		profileId = profileId,
		avatarThumbnail = rbxthumb,
		avatarBackgroundImage = if FFlagProfileInspectAvatarBackground then avatarBackgroundFromWrapper else nil,
		avatarViewportHeight = avatarViewportHeight,
		cardWidth = cardWidth,
		topOffset = topOffset,
		purchaseSummary = {
			totalPrice = result2.totalPrice,
			count = result2.count,
		},
		onToggleItem = onToggleItem,
		onBuyAll = onBuyAll,
		onClose = if FFlagProfileInspectAvatarSlideIn and v2 then inspectAvatarSlideIn.requestClose else onClosed,
		onDismiss = onDismiss,
		openItemDetails = openItemDetails,
		onBuyItem = if FFlagProfileInspectAvatarSpin then v else nil,
		slideIn = if FFlagProfileInspectAvatarSlideIn and v2 then inspectAvatarSlideIn else nil,
		openRowItem = if FFlagProfileInspectAvatarSpin then v5 else nil,
		spinControllerRef = if FFlagProfileInspectAvatarSpin then ref4 else nil,
		onSpinStarted = if FFlagProfileInspectAvatarSpin then v3 else nil,
		onCalloutsShown = if FFlagProfileInspectAvatarSpin then v4 else nil,
	})
end

return InspectAvatarSheetContainer