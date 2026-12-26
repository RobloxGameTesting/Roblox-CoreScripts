local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local NotificationService = game:GetService("NotificationService")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Promise = require(parent.Promise)
local tutils = require(parent.tutils)
local mutedError = require(parent.Loggers).mutedError
local Http = require(parent.Http)
local RoactUtils = require(parent.RoactUtils)
local SignalsReact = require(parent.SignalsReact)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local ToastRodux = require(parent.ToastRodux)
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local Cryo = require(parent.Cryo)
local SharedFlags = require(parent.SharedFlags)
local RobloxEventReceiver = require(parent.RealtimeDelivery).RobloxEventReceiver

local CheckoutPage = require(AvatarExperienceCatalog.Components.Checkout.CheckoutPage)
local getDeselectedItemPosition = require(AvatarExperienceCatalog.Components.Checkout.getDeselectedItemPosition)

local PurchaseItemsSuccessThunk = require(AvatarExperienceCatalog.State.Thunks.PurchaseItemsSuccessThunk)
local SaveAsAvatarThunk = require(AvatarExperienceCatalog.State.Thunks.SaveAsAvatarThunk)
local SaveAsMakeupLookThunk = require(AvatarExperienceCatalog.State.Thunks.SaveAsMakeupLookThunk)
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage
local SetSelectedTimedOption = require(AvatarExperienceCatalog.State.Actions.SetSelectedTimedOption)
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay

local Constants = AvatarExperienceCommon.Constants
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen
local ToastType = ToastRodux.Enums.ToastType
local AvatarScreenProperties = AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties
local DiscountTypeEnum = AvatarExperienceCommon.Enums.DiscountTypeEnum

local PurchaseItems = require(AvatarExperienceCatalog.Requests.PurchaseItems)
local getRobloxSubscriptionProducts = RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionProducts

local avatarLastEquippedStateStore = AvatarExperienceCommon.Stores.AvatarLastEquippedStateStore.avatarLastEquippedStateStore

local mapPurchaseItemsResponse = require(AvatarExperienceCatalog.Requests.PurchaseItems.mapPurchaseItemsResponse)
local getEquippableAssetsFromTryOnItems = require(AvatarExperienceCatalog.Utils.TryOns.getEquippableAssetsFromTryOnItems)
local getTryOnItemsContainsOnlyMakeupTypes = require(AvatarExperienceCatalog.Utils.TryOns.getTryOnItemsContainsOnlyMakeupTypes)
local getTryOnItemReducerKey = AvatarExperienceCommon.Utils.getTryOnItemReducerKey
local createAXShoppingCartStore = require(AvatarExperienceCatalog.Stores.createAXShoppingCartStore)
local getIsInsufficientRobuxError = AvatarExperienceCommon.Utils.getIsInsufficientRobuxError

local useAXCatalogStoreContext = require(AvatarExperienceCatalog.Context.useAXCatalogStoreContext)
local useOffersCartPricingCalculationsForCartItems = require(AvatarExperienceCatalog.Hooks.useOffersCartPricingCalculationsForCartItems)
local useSignalState = SignalsReact.useSignalState
local useNetworking = AvatarExperienceCommon.Hooks.useNetworking
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useNavigation = require(parent.Navigation).useNavigation
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local useSaveOptionsStoredValues = require(AvatarExperienceCatalog.Hooks.useSaveOptionsStoredValues)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationRoactContext = require(parent.Localization).LocalizationRoactContext

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendPartialUnifiedEventForDeferredAction = AvatarExperienceAnalytics.sendPartialUnifiedEventForDeferredAction
local getUnifiedLoggingSurface = AvatarExperienceAnalytics.Utils.getUnifiedLoggingSurface
local getMarketplaceUnifiedAssetType = AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedAssetType
local getMarketplaceUnifiedBundleType = AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedBundleType
local sendUnifiedEventsForMultiItemShopping = AvatarExperienceAnalytics.sendUnifiedEventsForMultiItemShopping
local getUnifiedEventsForMIS = AvatarExperienceAnalytics.Utils.getUnifiedEventsForMIS
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local UnifiedSelectionListStore = AvatarExperienceAnalytics.Store.UnifiedSelectionListStore
local CartIdService = AvatarExperienceAnalytics.Lib.CartIdService

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXDurablesForMIS = AvatarExperienceFlags.FFlagAXDurablesForMIS
local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local FFlagAXMISWithOffers = AvatarExperienceFlags.FFlagAXMISWithOffers
local FFlagAXEnableExpiredUserLookCheckout = AvatarExperienceFlags.FFlagAXEnableExpiredUserLookCheckout
local FFlagAXCatalogMakeupSupport = AvatarExperienceFlags.FFlagAXCatalogMakeupSupport

local FFlagAXRevertEquippedAssetsAfterLayeringTryOnMakeup = AvatarExperienceFlags.FFlagAXRevertEquippedAssetsAfterLayeringTryOnMakeup
local FFlagAXMISEnableMultiShoppingUnifiedEvents = AvatarExperienceFlags.FFlagAXMISEnableMultiShoppingUnifiedEvents
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads
local FFlagAXMISSaveWearFix = AvatarExperienceFlags.FFlagAXMISSaveWearFix
local FIntBlackbirdUpsellMinPriceForDiscountInclusive = SharedFlags.FIntBlackbirdUpsellMinPriceForDiscountInclusive
local FIntBlackbirdUpsellMaxPriceForDiscountInclusive = SharedFlags.FIntBlackbirdUpsellMaxPriceForDiscountInclusive
local reportBackgroundUserActionCounter = AvatarExperienceAnalytics.reportBackgroundUserActionCounter
local defineFastFlag = game:DefineFastFlag("AXFixSelectUserRobloxSubscriptionNil", false)

local function selectTryOnLookId(p)
	return p.AvatarExperience.AvatarScene.OutfitTryOn.LookId
end

local fn
if FFlagAXCatalogMakeupSupport then
	fn = function(p)
		return p.AvatarExperience.AvatarScene.OutfitTryOn.MakeupLookId
	end
end

local fn2, fn3
if FFlagAXMISEnableMultiShoppingUnifiedEvents then
	fn2 = function(p)
		return p.AvatarExperience.AvatarScene.OutfitTryOn.LookAnalyticsInfo
	end

	fn3 = function(p)
		return p.AvatarExperience.AvatarScene.OutfitTryOn.MakeupLookAnalyticsInfo
	end
end

local function selectAvatarSceneLooks(p)
	return p.AvatarExperience.AvatarScene.Looks
end

local function selectScreenSize(p)
	return p.ScreenSize
end

local function selectTryOnItems(p) -- 1 equivalent call inferred from this helper
	return p.AvatarExperience.AvatarScene.OutfitTryOn.TryOnItems
end

local function selectTryOnBodyColor3s(p)
	return p.AvatarExperience.AvatarScene.OutfitTryOn.BodyColor3s
end

local function selectTryOnBodyScales(p)
	return p.AvatarExperience.AvatarScene.OutfitTryOn.Scale
end

local function selectTryOnBodyPartColorRangeIds(part)
	return part.AvatarExperience.AvatarScene.OutfitTryOn.BodyPartColorRangeIds
end

local function selectAssetInfos(p) -- 1 equivalent call inferred from this helper
	return p.AvatarExperience.Common.AssetInfos or {}
end

local function selectBundleInfos(p) -- 1 equivalent call inferred from this helper
	return p.AvatarExperience.Common.BundleInfos or {}
end

local function selectCollectibles(p) -- 1 equivalent call inferred from this helper
	return p.AvatarExperience.Common.Collectibles or {}
end

local function selectLocalUserId(p) -- 2 equivalent calls inferred from this helper
	return p.LocalUserId
end

local function selectShouldTryOnWithoutEquippedItems(p)
	return p.AvatarExperience.AvatarScene.OutfitTryOn.ShouldTryOnWithoutEquippedItems
end

local function selectUserRobux(p)
	local localUserId = selectLocalUserId(p) -- inferred equivalent call
	if not localUserId or not p.UserRobux then
		return nil
	end
	return p.UserRobux[localUserId]
end

local function fn4(p)
	local localUserId = selectLocalUserId(p) -- inferred equivalent call
	if not localUserId or not p.Users or defineFastFlag and not p.Users[localUserId] then
		return false
	end
	return p.Users[localUserId].hasRobloxSubscription
end

local function selectItemInfoForTryOnItems(p)
	local tryOnItems = selectTryOnItems(p) -- inferred equivalent call
	local assetInfos = selectAssetInfos(p) -- inferred equivalent call
	local bundleInfos = selectBundleInfos(p) -- inferred equivalent call
	local collectibles = selectCollectibles(p) -- inferred equivalent call

	local itemInfoForTryOnItems = {}

	for _, tryOnItem in tryOnItems do
		if tryOnItem.itemId == Constants.AVATAR_BLOCKY_DEFAULT_BUNDLE_ID then
			table.insert(itemInfoForTryOnItems, {
				itemId = tryOnItem.itemId,
				itemType = tryOnItem.itemType,
				itemData = tryOnItem.itemData,
				collectibleItemId = tryOnItem.itemId,
				ordering = tryOnItem.itemRecency,
			})
		else
			local itemData
			if tryOnItem.itemType == Enum.AvatarItemType.Asset.Name then
				itemData = assetInfos[tryOnItem.itemId]
			else
				itemData = bundleInfos[tryOnItem.itemId]
			end
			local collectibleItemId = if itemData then itemData.collectibleItemId else nil
			local collectibleItemInfo
			if collectibleItemId and collectibles.CollectiblesItemInfo then
				collectibleItemInfo = collectibles.CollectiblesItemInfo[collectibleItemId]
			end

			if itemData and collectibleItemId and collectibleItemInfo then
				local resellableInstances
				if collectibles.CollectiblesResellableInstances then
					resellableInstances = collectibles.CollectiblesResellableInstances[collectibleItemId]
				end

				table.insert(itemInfoForTryOnItems, {
					itemId = tryOnItem.itemId,
					itemType = tryOnItem.itemType,
					itemData = itemData,
					collectibleItemId = collectibleItemId,
					ordering = tryOnItem.itemRecency,
					collectibleItemInfo = collectibleItemInfo,
					resellableInstances = resellableInstances,
					selectedTimedOptionIndex = if FFlagAXDurablesForMIS then tryOnItem.selectedTimedOptionIndex else nil,
				})
			end
		end
	end
	return itemInfoForTryOnItems
end

local function fn5(items, discountedItemsFromOffers)
	local clones = {}
	for _, item in items do
		local clone = table.clone(item)

		if discountedItemsFromOffers[clone.collectibleItemId] then
			clone.discountInformation = discountedItemsFromOffers[clone.collectibleItemId].discountInformation or {}
			clone.priceInRobuxDiscountedByOffers = discountedItemsFromOffers[clone.collectibleItemId].priceInRobux
			clone.offerApplied = #discountedItemsFromOffers[clone.collectibleItemId].offerIdsApplied > 0
		end
		table.insert(clones, clone)
	end
	return clones
end

local function useCheckoutPageViewModel(data)
	local PurchasePromptLite = require(parent.PurchasePromptLite)

	local axCatalogStoreContext = useAXCatalogStoreContext()
	local shoppingCartStore = axCatalogStoreContext.shoppingCartStore

	local navigation = useNavigation()
	local avatarRoute = useAvatarRoute()
	local networkImpl = useNetworking()
	local dispatch = useDispatch()
	local saveOptionsStoredValues = if FFlagAXMISWithOffers then useSaveOptionsStoredValues() else nil

	local signalState = useSignalState(shoppingCartStore.getItems)
	local vector = if FFlagAXUnifiedEventStrictPayloads then useSelector(selectScreenSize) else nil
	local signalState2 = if FFlagAXMISWithBlackbird then useSignalState(shoppingCartStore.getDiscounts) else nil
	local canPurchase = useSignalState(shoppingCartStore.getCanPurchase)
	local priceInRobux = useSignalState(shoppingCartStore.getPurchasableItemsTotalPriceInRobux)

	local signalState3 = useSignalState(shoppingCartStore.getPurchasableItemsTotalOriginalPriceInRobux)
	local erroredItemCount = useSignalState(shoppingCartStore.getErroredItemCount)

	local state, setState
	if FFlagAXMISWithOffers then
		state, setState = React.useState(false)
	end
	local isWearAfterPurchaseChecked, setIsWearAfterPurchaseChecked = React.useState(
		not FFlagAXMISWithOffers or not saveOptionsStoredValues or saveOptionsStoredValues.getWearAfterPurchase()
	)
	local isAddToMyAvatarsChecked, setIsAddToMyAvatarsChecked = React.useState(
		if FFlagAXMISWithOffers and saveOptionsStoredValues then saveOptionsStoredValues.getAddToAvatars() else false
	)
	local isPurchasing, setIsPurchasing = React.useState(false)
	local state2, setState2
	if FFlagAXMISWithBlackbird then
		state2, setState2 = React.useState({})
	end
	local state3, setState3
	if FFlagAXMISWithOffers then
		state3, setState3 = React.useState(false)
	end

	local result = useSelector(selectTryOnItems, tutils.deepEqual)
	local result2 = useSelector(selectTryOnBodyColor3s, tutils.deepEqual)
	local result3 = useSelector(selectTryOnBodyScales, tutils.deepEqual)
	local result4 = useSelector(selectTryOnBodyPartColorRangeIds, tutils.deepEqual)
	local result5 = useSelector(selectTryOnLookId)
	local itemId = if FFlagAXCatalogMakeupSupport then useSelector(fn) else nil

	local v = if FFlagAXMISEnableMultiShoppingUnifiedEvents then useSelector(fn2) else nil

	local v2 = if FFlagAXMISEnableMultiShoppingUnifiedEvents then useSelector(fn3) else nil

	local result6 = useSelector(selectAvatarSceneLooks, tutils.deepEqual)
	local result7 = useSelector(selectItemInfoForTryOnItems, tutils.deepEqual)
	local result8 = useSelector(selectShouldTryOnWithoutEquippedItems)
	local userId = useSelector(selectLocalUserId)
	local result9 = useSelector(selectUserRobux)
	local v3 = if FFlagAXMISWithBlackbird then useSelector(fn4) else nil

	local localization = useLocalization({
		purchaseFailedTitle = "Feature.Catalog.Title.Checkout.PurchaseFailedSingular",
		purchaseFailedTitlePlural = {
			"Feature.Catalog.Title.Checkout.PurchaseFailedPlural",
			count = #signalState,
		},
		purchaseFailedUnknownError = "CoreScripts.PurchasePrompt.PurchaseFailed.UnknownFailureNoItemName",
		purchaseFailedButton = "Feature.Avatar.Action.GotIt",
		characterSavedHeading = "Feature.Avatar.Heading.LooksAvatarSaved",
		characterSavedMsg = "Feature.Avatar.Message.LooksAvatarSaved",
	})
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local appPolicy = useAppPolicy(function(p)
		return p.getDisableResellingCollectiblesForCompliance()
	end)

	local appPolicy2 = if FFlagAXMISWithBlackbird
		then useAppPolicy(function(p)
			return p.getDisableBlackbirdEntrypoints()
		end)
		else nil

	local ref = React.useRef(false)

	local navigationFocus = useNavigationFocus()

	local ref2
	if FFlagAXEnableExpiredUserLookCheckout then
		local robloxEventReceiver = React.useMemo(function()
			return RobloxEventReceiver.new(NotificationService)
		end, {})
		ref2 = React.useRef(nil)

		if robloxEventReceiver ~= nil then
			ref2.current = robloxEventReceiver:observeEvent("AvatarAssetOwnershipNotifications", function()
				local name
				if FFlagAXEnableExpiredUserLookCheckout then
					name = avatarRoute and avatarRoute.current and avatarRoute.current.name
				end

				if name == AvatarScreen.ExpiredUserLookCheckout then
					navigation.pop(2)
				end
			end)
		end
	end

	React.useEffect(function()
		if data.fetchUserRobux and not result9 then
			data.fetchUserRobux()
		end

		if FFlagAXMISWithBlackbird then
			getRobloxSubscriptionProducts()
				:andThen(function(p)
					setState2(p)
				end)
				:catch(function(err)
					mutedError(
						"CheckoutPageViewModel",
						"Failed to fetch Roblox subscription products: " .. tostring(err)
					)
				end)
		end

		return function()
			if FFlagAXEnableExpiredUserLookCheckout and ref2.current ~= nil then
				ref2.current:disconnect()
				ref2.current = nil
			end
		end
	end, {})

	React.useEffect(function()
		if navigationFocus and ref.current and data.fetchUserRobux then
			data.fetchUserRobux()
			ref.current = false
		end
	end, { navigationFocus, data.fetchUserRobux })

	React.useLayoutEffect(
		function()
			shoppingCartStore.syncFromTryOns(result7, appPolicy)
			if FFlagAXMISWithOffers then
				setState3(true)
			end

			local name
			if FFlagAXEnableExpiredUserLookCheckout then
				name = avatarRoute and avatarRoute.current and avatarRoute.current.name
			end

			if FFlagAXEnableExpiredUserLookCheckout then
				if
					result7
					and #result7 <= 0
					and (name == AvatarScreen.Checkout or name == AvatarScreen.ExpiredUserLookCheckout)
				then
					navigation.goBack()
				end
			elseif result7 and #result7 <= 0 then
				navigation.goBack()
			end
		end,
		{
			shoppingCartStore,
			result7,
			appPolicy,
			navigation,
			if FFlagAXEnableExpiredUserLookCheckout then avatarRoute else nil,
		}
	)

	local isVisible = React.useMemo(function(): boolean
		local name = avatarRoute and avatarRoute.current and avatarRoute.current.name
		if FFlagAXEnableExpiredUserLookCheckout then
			return name == AvatarScreen.ExpiredUserLookCheckout or name == AvatarScreen.Checkout
		end

		return name == AvatarScreen.Checkout
	end, { avatarRoute })

	local offersCartPricingCalculationsForCartItems
	if FFlagAXMISWithOffers then
		offersCartPricingCalculationsForCartItems = useOffersCartPricingCalculationsForCartItems(
			signalState,
			isVisible,
			state3
		)
	end

	local cartItems = React.useMemo(
		function()
			local list = {}
			for k, state in signalState do
				table.insert(
					list,
					Cryo.Dictionary.join(state, {
						onActivated = function()
							if state.itemId == Constants.AVATAR_BLOCKY_DEFAULT_BUNDLE_ID then
								return
							end
							if data.onOpenItemDetailsPage then
								data.onOpenItemDetailsPage(state.itemId, state.itemType, state.itemSubType)
							end
						end,
						onRemove = function()
							if data.onRemoveItem then
								reportBackgroundUserActionCounter.reportIfAvatarBackgroundAsset(
									"RemoveTryOn",
									state.itemType,
									state.itemSubType
								)
								data.onRemoveItem(state.itemId, state.itemType)

								if FFlagAXMISEnableMultiShoppingUnifiedEvents then
									local v
									if state.itemType == "Asset" then
										v = UnifiedEventLogEnums.MarketplaceUnifiedItemType.ASSET
									elseif state.itemType == "Bundle" then
										v = UnifiedEventLogEnums.MarketplaceUnifiedItemType.BUNDLE
									end

									local gridPositionRow
									local gridPositionColumn
									local elementSizeHeight
									local elementSizeWidth
									local screenSizeHeight
									local screenSizeWidth
									if FFlagAXUnifiedEventStrictPayloads then
										local deselectedItemPosition = getDeselectedItemPosition(
											UnifiedSelectionListStore.getSelectionList(),
											state.itemId,
											v
										)
										gridPositionRow = deselectedItemPosition.gridPositionRow
										gridPositionColumn = deselectedItemPosition.gridPositionColumn
										elementSizeHeight = deselectedItemPosition.elementSizeHeight
										elementSizeWidth = deselectedItemPosition.elementSizeWidth
										screenSizeHeight = deselectedItemPosition.screenSizeHeight
										screenSizeWidth = deselectedItemPosition.screenSizeWidth
									end

									local v4 = {
										action = UnifiedEventLogEnums.MarketplaceUnifiedAction.ITEM_DESELECTED,
										cartId = CartIdService.getCartId(),
										itemId = state.itemId,

										itemType = if FFlagAXUnifiedEventStrictPayloads
											then (if state.itemType == "Asset" then UnifiedEventLogEnums.MarketplaceUnifiedItemType.ASSET else UnifiedEventLogEnums.MarketplaceUnifiedItemType.BUNDLE)
											else v,

										assetType = if state.itemType == "Asset"
											then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedAssetType(state.itemSubType) else state.itemSubType)
											else nil,

										bundleType = if state.itemType == "Asset" then nil
											elseif FFlagAXUnifiedEventStrictPayloads
											then getMarketplaceUnifiedBundleType(state.itemSubType)
											else state.itemSubType,
										gridPositionRow =
											if FFlagAXUnifiedEventStrictPayloads then gridPositionRow or k else nil,

										gridPositionColumn =
											if FFlagAXUnifiedEventStrictPayloads then gridPositionColumn or 1 else nil,

										elementSizeHeight =
											if FFlagAXUnifiedEventStrictPayloads then elementSizeHeight else nil,

										elementSizeWidth =
											if FFlagAXUnifiedEventStrictPayloads then elementSizeWidth else nil,

										screenSizeHeight = if FFlagAXUnifiedEventStrictPayloads
											then screenSizeHeight or (if vector then math.round(vector.Y) else nil)
											else nil,

										screenSizeWidth = if FFlagAXUnifiedEventStrictPayloads
											then screenSizeWidth or (if vector then math.round(vector.X) else nil)
											else nil,
									}

									sendPartialUnifiedEventForDeferredAction(
										v4,
										if FFlagAXUnifiedEventStrictPayloads then {
											surface = getUnifiedLoggingSurface(avatarRoute),
										} else nil
									)
								end
							end
						end,
						onTimedOptionPriceChanged = if FFlagAXDurablesForMIS
							then function(p: number, days: number?)
								if shoppingCartStore.updateItemPrice then
									if state.timedOptions then
										local selectedTimedOptionIndex = Cryo.List.findWhere(
											state.timedOptions,
											function(timedOption)
												return timedOption.days == days
											end
										)
											or #state.timedOptions

										dispatch(SetSelectedTimedOption({
											itemId = state.itemId,
											itemType = state.itemType,
											selectedTimedOptionIndex = selectedTimedOptionIndex,
										}))
									end

									shoppingCartStore.updateItemPrice(state.itemId, state.itemType, p, days)
								end
							end
							else nil,
					})
				)
			end

			if
				FFlagAXMISWithOffers
				and offersCartPricingCalculationsForCartItems.discountedItemsFromOffers
				and #Cryo.Dictionary.keys(offersCartPricingCalculationsForCartItems.discountedItemsFromOffers) > 0
			then
				list = fn5(
					list,
					offersCartPricingCalculationsForCartItems.discountedItemsFromOffers
				)
			end
			return list
		end,
		{
			signalState,
			if FFlagAXUnifiedEventStrictPayloads then vector else nil,
			if FFlagAXUnifiedEventStrictPayloads then avatarRoute else nil,
			data.onOpenItemDetailsPage,
			data.onRemoveItem,
			if FFlagAXDurablesForMIS then shoppingCartStore else nil,
			if FFlagAXDurablesForMIS then dispatch else nil,
			if FFlagAXMISWithOffers then offersCartPricingCalculationsForCartItems.discountedItemsFromOffers else nil,
		}
	)

	local v4 = if FFlagAXEnableExpiredUserLookCheckout
		then React.useMemo(function(): boolean
			local name = avatarRoute and avatarRoute.current and avatarRoute.current.name
			return name == AvatarScreen.ExpiredUserLookCheckout
		end, { avatarRoute })
		else nil

	local v5 = if FFlagAXMISWithBlackbird
		then React.useMemo(
			function(): boolean
				if
					not v3
					and not appPolicy2
					and (
						not FFlagAXMISWithOffers
						or FFlagAXMISWithOffers
							and #Cryo.Dictionary.keys(offersCartPricingCalculationsForCartItems.offersAvailable) == 0
					)
				then
					for _, state in signalState do
						if
							state.priceInRobux >= FIntBlackbirdUpsellMinPriceForDiscountInclusive
							and state.priceInRobux <= FIntBlackbirdUpsellMaxPriceForDiscountInclusive
							and (not state.isOwned or state.isOwned and state.expirationTime)
						then
							return true
						end
					end
				end

				return false
			end,
			{
				v3,
				appPolicy2,
				signalState,
				if FFlagAXMISWithOffers then offersCartPricingCalculationsForCartItems.offersAvailable else nil,
			}
		)
		else nil

	local onRemoveItem = React.useCallback(function(p: string, p2: string, _: string)
		if data.onRemoveItem then
			data.onRemoveItem(p, p2)
		end
	end, { data.onRemoveItem, result, navigation })

	local onOpenItemDetailsPage = React.useCallback(function(p: string, p2: string, p3: string)
		if data.onOpenItemDetailsPage then
			data.onOpenItemDetailsPage(p, p2, p3)
		end
	end, { data.onOpenItemDetailsPage })

	local onUnavailableButtonActivated = React.useCallback(function()
		navigation.navigate(AvatarScreen.CartUnavailableItemsPrompt)
	end, { navigation })

	local onWearAfterPurchaseToggle = React.useCallback(function()
		setIsWearAfterPurchaseChecked(not isWearAfterPurchaseChecked)
		if FFlagAXMISWithOffers and saveOptionsStoredValues then
			saveOptionsStoredValues.setWearAfterPurchase(not isWearAfterPurchaseChecked)
		end
	end, { isWearAfterPurchaseChecked, if FFlagAXMISWithOffers then saveOptionsStoredValues else nil })

	local onAddToMyAvatarsToggle = React.useCallback(function()
		setIsAddToMyAvatarsChecked(not isAddToMyAvatarsChecked)
		if FFlagAXMISWithOffers and saveOptionsStoredValues then
			saveOptionsStoredValues.setAddToAvatars(not isAddToMyAvatarsChecked)
		end
	end, { isAddToMyAvatarsChecked, if FFlagAXMISWithOffers then saveOptionsStoredValues else nil })

	local onSaveOptionsOpenToggle = if FFlagAXMISWithOffers
		then React.useCallback(function()
			setState(not state)
		end, { state })
		else nil

	local callback = React.useCallback(function()
		local result = {}

		for _, state in signalState do
			if state.itemId == Constants.AVATAR_BLOCKY_DEFAULT_BUNDLE_ID then
				continue
			end

			local discountedItemsFromOffer
			if FFlagAXMISWithOffers then
				discountedItemsFromOffer = offersCartPricingCalculationsForCartItems.discountedItemsFromOffers[state.collectibleItemId]
			end

			table.insert(result, {
				agreedPriceRobux = if FFlagAXMISWithOffers and discountedItemsFromOffer
					then discountedItemsFromOffer.priceInRobux
					else state.priceInRobux,
				collectibleProductId = state.collectibleProductId,
				collectibleItemId = if FFlagAXMISWithOffers then state.collectibleItemId else nil,
				rentalOption = if FFlagAXDurablesForMIS and state.selectedTimedOptionDays and state.selectedTimedOptionDays > 0
					then { durationDays = state.selectedTimedOptionDays }
					else nil,

				offerIds = if FFlagAXMISWithOffers and discountedItemsFromOffer
					then discountedItemsFromOffer.offerIdsApplied
					else nil,
			})
		end

		return result
	end, { signalState, if FFlagAXMISWithOffers then offersCartPricingCalculationsForCartItems else nil })

	local callback2 = React.useCallback(function()
		local currentToastMessage = {
			isLocalized = true,
			toastMessage = localization.characterSavedHeading,
			toastSubMessage = localization.characterSavedMsg,
			toastType = ToastType.SuccessConfirmation,
		}
		dispatch(SetCurrentToastMessage(currentToastMessage))
	end, { dispatch, localization })

	local callback3 = React.useCallback(function(p)
		if FFlagAXCatalogMakeupSupport then
			local tryOnItemsContainsOnlyMakeupTypes = getTryOnItemsContainsOnlyMakeupTypes(p)
			local v = tryOnItemsContainsOnlyMakeupTypes and "Makeup" or "Avatar"

			if result6 and result6[itemId] and result6[itemId].name then
				v = result6[itemId].name
			end

			if result6 and result6[result5] and result6[result5].name then
				v = result6[result5].name
			end

			if tryOnItemsContainsOnlyMakeupTypes then
				if FFlagAXMISSaveWearFix then
					dispatch(
						SaveAsMakeupLookThunk(
							networkImpl,
							v,
							p,
							nil,
							data.getCombinedHumanoidDescriptionFromEquippedAndOutfitTryOn
						)
					)
				else
					dispatch(SaveAsMakeupLookThunk(networkImpl, v, p))
				end
			else
				dispatch(
					SaveAsAvatarThunk(
						v,
						data.getCombinedHumanoidDescriptionFromEquippedAndOutfitTryOn,
						p,
						callback2
					)
				)
			end
		else
			local name = "Avatar"

			if result6 and result6[result5] and result6[result5].name then
				name = result6[result5].name
			end

			dispatch(
				SaveAsAvatarThunk(
					name,
					data.getCombinedHumanoidDescriptionFromEquippedAndOutfitTryOn,
					p,
					callback2
				)
			)
		end
	end, {
		dispatch,
		callback2,
		data.getCombinedHumanoidDescriptionFromEquippedAndOutfitTryOn,
		result6,
		result5,
		if FFlagAXCatalogMakeupSupport then networkImpl else nil,
		if FFlagAXCatalogMakeupSupport then itemId else nil,
	})

	local callback4 = React.useCallback(
		function(p, dict)
			local result = shoppingCartStore.updateCartFromPurchaseResponse(p)
			local boughtItems = result.boughtItems
			local equippableItems = result.equippableItems
			local needDataRefeshItems = result.needDataRefeshItems

			local v, v6
			if FFlagAXMISEnableMultiShoppingUnifiedEvents then
				v = result6[result5]
				if v ~= nil then
					v = table.clone(v)
					v.itemId = result5
				end

				v6 = result6[itemId]
				if v6 ~= nil then
					v6 = table.clone(v6)
					v6.itemId = itemId
				end
			end

			for _, needDataRefeshItem in needDataRefeshItems do
				if data.fetchItemData then
					data.fetchItemData(needDataRefeshItem.itemId, needDataRefeshItem.itemType)
				end
			end

			dispatch(SetCurrentToastMessage({
				toastMessage = localizationRoact:Format("Feature.Catalog.Title.Checkout.ItemsPurchased", {
					count = #boughtItems,
				}),
				isLocalized = true,
				toastType = ToastType.InformationMessage,
			}))

			local list = {}
			for _, equippableItem in equippableItems do
				local tryOnItemReducerKey = getTryOnItemReducerKey(equippableItem.itemId, equippableItem.itemType)
				local entry = dict[tryOnItemReducerKey]
				if entry then
					table.insert(list, entry)
				end
			end

			if isAddToMyAvatarsChecked then
				callback3(list)
			end

			if not FFlagAXMISSaveWearFix then
				for _, equippableItem in equippableItems do
					if data.onRemoveItem then
						data.onRemoveItem(equippableItem.itemId, equippableItem.itemType)
					end
				end
			end

			local equippableAssets = {}

			if not FFlagAXMISSaveWearFix and FFlagAXRevertEquippedAssetsAfterLayeringTryOnMakeup then
				avatarLastEquippedStateStore.setShouldRevertLastEquippedState(false)
			end

			if isWearAfterPurchaseChecked then
				equippableAssets = getEquippableAssetsFromTryOnItems(list)
			end

			dispatch(
				PurchaseItemsSuccessThunk(
					boughtItems,
					equippableAssets,
					result8,
					result2,
					result3,
					result4,
					list,
					data.getBundleOutfitInfoFromProvidedTryOns,
					itemId ~= nil,
					if FFlagAXMISEnableMultiShoppingUnifiedEvents then v else nil,
					if FFlagAXMISEnableMultiShoppingUnifiedEvents then v6 else nil,
					if FFlagAXMISSaveWearFix then data.getCombinedHumanoidDescriptionFromEquippedAndOutfitTryOn else nil
				)
			)

			if FFlagAXMISSaveWearFix then
				for _, equippableItem in equippableItems do
					if data.onRemoveItem then
						data.onRemoveItem(equippableItem.itemId, equippableItem.itemType)
					end
				end

				if FFlagAXRevertEquippedAssetsAfterLayeringTryOnMakeup then
					avatarLastEquippedStateStore.setShouldRevertLastEquippedState(false)
				end
			end
		end,
		{
			dispatch,
			shoppingCartStore.updateCartFromPurchaseResponse,
			isWearAfterPurchaseChecked,
			isAddToMyAvatarsChecked,
			result2,
			result3,
			result4,
			result8,
			callback3,
			data.onRemoveItem,
			data.fetchItemData,
			data.getBundleOutfitInfoFromProvidedTryOns,
			itemId,
			if FFlagAXMISEnableMultiShoppingUnifiedEvents then result5 else nil,
			if FFlagAXMISEnableMultiShoppingUnifiedEvents then result6 else nil,
			if FFlagAXMISSaveWearFix then data.getCombinedHumanoidDescriptionFromEquippedAndOutfitTryOn else nil,
		}
	)

	local fn6 = if FFlagAXMISWithBlackbird
		then React.useCallback(function()
			local foundState
			if signalState2 then
				for _, state in signalState2 do
					if state.discountCampaign == DiscountTypeEnum.RobloxPlusSubscription then
						foundState = state
						break
					end
				end
			end

			local list = {}
			if foundState then
				table.insert(list, 1, {
					Type = DiscountTypeEnum.RobloxPlusSubscription,
					AmountInRobux = signalState3 - priceInRobux,
					Percent = foundState.robuxDiscountPercentage,
				})
			end
			if offersCartPricingCalculationsForCartItems.discountSummaryEntriesFromOffers then
				for _, discountSummaryEntriesFromOffer in offersCartPricingCalculationsForCartItems.discountSummaryEntriesFromOffers do
					table.insert(list, {
						Type = discountSummaryEntriesFromOffer.type,
						AmountInRobux = discountSummaryEntriesFromOffer.amountInRobux,
						Percent = discountSummaryEntriesFromOffer.percent,
						LocalizedDiscountAttribution = discountSummaryEntriesFromOffer.localizedDiscountAttribution,
					})
				end
			end

			dispatch(PurchasePromptLite.Thunks.OpenCentralOverlayForUnifiedPurchasePrompt({
				productPayload = { kind = "RobuxUpsell" },
				purchaseCallbacks = {
					onFlowComplete = function()
						dispatch(closeCentralOverlay())
					end,
					fetchProductInfo = function()
						return Promise.resolve({
							PriceInRobux = priceInRobux
								- offersCartPricingCalculationsForCartItems.totalSelectedOffersDiscount,
							IsForSale = true,
							Name = "RobuxUpsell",
							SavingsSummaryOverride =
								if foundState then offersCartPricingCalculationsForCartItems.savingsSummary else nil,

							BasePriceInRobux = if foundState then signalState3 else nil,

							PriceDiscountDetails = if foundState then list else nil,
						})
					end,
				},
			}))

			ref.current = true
		end, {
			navigation,
			dispatch,
			priceInRobux,
			signalState3,
			signalState2,
			offersCartPricingCalculationsForCartItems,
		})
		else React.useCallback(function()
			navigation.navigate(AvatarScreen.InsufficientRobuxPrompt)

			ref.current = true
		end, { navigation })

	local v6 = if FFlagAXMISWithBlackbird
		then React.useMemo(
			function()
				local foundState
				if signalState2 then
					for _, state in signalState2 do
						if state.discountCampaign == DiscountTypeEnum.RobloxPlusSubscription then
							foundState = state
							break
						end
					end
				end

				if FFlagAXMISWithOffers then
					local clone = table.clone(offersCartPricingCalculationsForCartItems.discountSummaryEntriesFromOffers)

					if foundState then
						table.insert(clone, 1, {
							type = DiscountTypeEnum.RobloxPlusSubscription,
							amountInRobux = signalState3 - priceInRobux,
							percent = foundState.robuxDiscountPercentage,
						})
					end

					return {
						itemPrice = {
							basePriceInRobux = signalState3,
							priceInRobux = math.max(
								priceInRobux - offersCartPricingCalculationsForCartItems.totalSelectedOffersDiscount,
								0
							),

							discounts = clone,
						},
						savingsSummary = offersCartPricingCalculationsForCartItems.savingsSummary,
					}
				end
				if foundState and signalState3 and priceInRobux then
					return {
						itemPrice = {
							basePriceInRobux = signalState3,
							priceInRobux = priceInRobux,
							discounts = {
								{
									type = DiscountTypeEnum.RobloxPlusSubscription,
									amountInRobux = signalState3 - priceInRobux,
									percent = foundState.robuxDiscountPercentage,
								},
							},
						},
					}
				end

				return nil
			end,
			{
				signalState3,
				priceInRobux,
				signalState2,
				if FFlagAXMISWithOffers
					then offersCartPricingCalculationsForCartItems.discountSummaryEntriesFromOffers
					else nil,
				if FFlagAXMISWithOffers
					then offersCartPricingCalculationsForCartItems.totalSelectedOffersDiscount
					else nil,
				if FFlagAXMISWithOffers then offersCartPricingCalculationsForCartItems.savingsSummary else nil,
			}
		)
		else nil

	local callback5 = React.useCallback(
		function()
			setIsPurchasing(true)

			if FFlagAXMISEnableMultiShoppingUnifiedEvents and not pcall(function()
				local v7 = result6[result5]
				if v7 ~= nil then
					v7 = table.clone(v7)
					v7.itemId = result5
				end

				local v8 = result6[itemId]
				if v8 ~= nil then
					v8 = table.clone(v8)
					v8.itemId = itemId
				end

				if v7 then
					v7.isOrganicLook = v == nil
				end

				if v8 then
					v8.isOrganicLook = v2 == nil
				end

				local name = avatarRoute and avatarRoute.current and avatarRoute.current.name
				local avatarScreenProperty = AvatarScreenProperties[name]

				local unifiedLoggingSurface
				if avatarScreenProperty and avatarScreenProperty.analyticsData then
					unifiedLoggingSurface = avatarScreenProperty.analyticsData.unifiedLoggingSurface
				end

				if FFlagAXUnifiedEventStrictPayloads then
					local unifiedEvents, v9 = getUnifiedEventsForMIS(
						signalState,
						result,
						v7,
						v8,
						UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_ATTEMPT,
						unifiedLoggingSurface,
						v,
						v2
					)

					sendUnifiedEventsForMultiItemShopping(unifiedEvents, unifiedLoggingSurface, v9)
					return
				end

				sendUnifiedEventsForMultiItemShopping(
					getUnifiedEventsForMIS(
						signalState,
						result,
						v7,
						v8,
						UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_ATTEMPT
					),
					unifiedLoggingSurface
				)
			end) then
				mutedError("Failed to send unified events for multi-item shopping purchase attempt")
			end

			PurchaseItems({
				networkImpl = networkImpl,
				userId = userId,
				lookId = result5,
				makeupLookId = if FFlagAXMISEnableMultiShoppingUnifiedEvents then itemId else nil,
				lineItems = callback(),
			}):andThen(function(data2)
				if data2.isJSONValid and data2.responseCode == 200 then
					local responseBody = data2.responseBody
					local result10 = mapPurchaseItemsResponse(responseBody)
					callback4(result10, tutils.deepCopy(result))

					PurchasePromptLite.Events.firePurchaseCompleted()

					if data.fetchUserRobux then
						data.fetchUserRobux()
					end
				end
			end)
				:catch(function(err)
					if getIsInsufficientRobuxError(err) then
						fn6()
					else
						navigation.navigate(AvatarScreen.GenericPrompt, {
							titleText = if #signalState == 1
								then localization.purchaseFailedTitle
								else localization.purchaseFailedTitlePlural,
							bodyText = localization.purchaseFailedUnknownError,
							buttonText = localization.purchaseFailedButton,
						})
					end
				end)
				:finally(function()
					setIsPurchasing(false)
				end)
		end,
		{
			callback,
			userId,
			networkImpl,
			fn6,
			data.fetchUserRobux,
			callback4,
			signalState,
			localization,
			navigation,
			result5,
			if FFlagAXMISEnableMultiShoppingUnifiedEvents then itemId else nil,
			if FFlagAXMISEnableMultiShoppingUnifiedEvents then result6 else nil,
			if FFlagAXMISEnableMultiShoppingUnifiedEvents then result else nil,
			if FFlagAXMISEnableMultiShoppingUnifiedEvents then v else nil,
			if FFlagAXMISEnableMultiShoppingUnifiedEvents then v2 else nil,
			if FFlagAXMISEnableMultiShoppingUnifiedEvents then avatarRoute else nil,
			PurchasePromptLite.Events.firePurchaseCompleted,
		}
	)

	local onCheckoutButtonActivated = React.useCallback(
		function()
			local v
			if FFlagAXMISWithOffers then
				v = priceInRobux - offersCartPricingCalculationsForCartItems.totalSelectedOffersDiscount
			else
				v = priceInRobux
			end

			if result9 and v > result9 then
				fn6()
			else
				callback5()
			end
		end,
		{
			result9,
			priceInRobux,
			callback5,
			fn6,
			if FFlagAXMISWithOffers then offersCartPricingCalculationsForCartItems.totalSelectedOffersDiscount else nil,
		}
	)

	return {
		canPurchase = canPurchase,
		cartItems = cartItems,
		discounts = if FFlagAXMISWithBlackbird then signalState2 else nil,
		erroredItemCount = erroredItemCount,
		isPurchasing = isPurchasing,
		isVisible = isVisible,
		hideBuyOptions = if FFlagAXEnableExpiredUserLookCheckout then v4 else nil,
		shouldShowBlackbirdUpsellBanner = if FFlagAXMISWithBlackbird then v5 else nil,
		isWearAfterPurchaseChecked = isWearAfterPurchaseChecked,
		isAddToMyAvatarsChecked = isAddToMyAvatarsChecked,
		isSaveOptionsOpen = state,
		onCheckoutButtonActivated = onCheckoutButtonActivated,
		onOpenItemDetailsPage = onOpenItemDetailsPage,
		onRemoveItem = onRemoveItem,
		onUnavailableButtonActivated = onUnavailableButtonActivated,
		onWearAfterPurchaseToggle = onWearAfterPurchaseToggle,
		onAddToMyAvatarsToggle = onAddToMyAvatarsToggle,
		onSaveOptionsOpenToggle = onSaveOptionsOpenToggle,
		purchasableItemsTotalPriceInRobux = if FFlagAXMISWithOffers
			then math.max(priceInRobux - offersCartPricingCalculationsForCartItems.totalSelectedOffersDiscount, 0)
			else priceInRobux,

		purchasableItemsTotalOriginalPriceInRobux = signalState3,
		robloxSubscriptionProducts = if FFlagAXMISWithBlackbird then state2 else nil,
		discountSummaryProps = if FFlagAXMISWithBlackbird then v6 else nil,
		offersAvailable =
			if FFlagAXMISWithOffers then offersCartPricingCalculationsForCartItems.offersAvailable else nil,
		handleDeselectOfferId =
			if FFlagAXMISWithOffers then offersCartPricingCalculationsForCartItems.handleDeselectOfferId else nil,
	}
end

return useCheckoutPageViewModel