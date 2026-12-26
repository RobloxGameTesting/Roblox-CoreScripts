local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization
local SignalsReact = require(parent.SignalsReact)
local isSideSheetEnabled = require(parent.InExperienceSideSheetUtils.isSideSheetEnabled)

local Constants = require(InExperienceShop.Constants)
local SharedFlags = require(parent.SharedFlags)
local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local useShopReportOverflow = require(InExperienceShop.Hooks.useShopReportOverflow)

local Types = require(InExperienceShop.Types)

local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local FFlagCloseShopOnTrialRedemption = require(InExperienceShop.Flags.FFlagCloseShopOnTrialRedemption)
local FFlagShopRobuxPurchaseCompletionModal = require(InExperienceShop.Flags.FFlagShopRobuxPurchaseCompletionModal)

local FFlagEnableContentPersonalizationForExperienceShop = require(InExperienceShop.Flags.FFlagEnableContentPersonalizationForExperienceShop)
local formatPrice = require(InExperienceShop.Utils.formatPrice)
local shopItemSelection = require(InExperienceShop.Utils.shopItemSelection)
local resolveItemForSelection = shopItemSelection.resolveItemForSelection
local useShopOfferChip = require(InExperienceShop.Hooks.useShopOfferChip)
local InExperienceOffers = require(parent.InExperienceOffers)
local FFlagHideHeaderForBuyRobuxInExperienceShop = SharedFlags.FFlagHideHeaderForBuyRobuxInExperienceShop

local v = { homeLabel = "CommonUI.Features.Label.Home" }

local ShopView = require(script.Parent.ShopView)

local function isQueryValid(text: string): boolean -- 2 equivalent calls inferred from this helper
	local _, count = string.gsub(text, " ", "")
	local difference = #text - count
	return difference >= Constants.SEARCH_MIN_LENGTH
end

local fn

local function useShopViewModel(p)
	local tokens = useTokens()
	local localization = useLocalization(v)
	local signalState = SignalsReact.useSignalState(getInExperienceShopStore)
	local signalState2 = SignalsReact.useSignalState(signalState.getCategories)
	local signalState3 = SignalsReact.useSignalState(signalState.getSections)
	local itemsPerRow = SignalsReact.useSignalState(signalState.getItemsPerRow)
	local signalState4 = SignalsReact.useSignalState(signalState.getShouldOpenToRobuxTab)
	local signalState5 = SignalsReact.useSignalState(signalState.getOpenedFromBuyRobux)
	local robuxPurchaseSuccess
	if FFlagShopRobuxPurchaseCompletionModal then
		local signalState6 = SignalsReact.useSignalState(signalState.getPurchasedRobuxAmount)
		React.useEffect(function()
			if signalState6 == nil then
				return nil
			end
			return function()
				if signalState.getPurchasedRobuxAmount(false) == signalState6 then
					signalState.dismissRobuxPurchaseSuccess()
				end
			end
		end, { signalState6, signalState })
		local localization2 = useLocalization({
			bodyText = if signalState6 ~= nil
				then {
					"Feature.InExperienceShop.Message.RobuxPurchaseSuccess",
					ROBUX_AMOUNT = formatPrice(signalState6),
				}
				else nil,
		})

		if signalState6 ~= nil then
			robuxPurchaseSuccess = {
				bodyText = localization2.bodyText,
				onClose = signalState.dismissRobuxPurchaseSuccess,
			}
		end
	end

	if FFlagCloseShopOnTrialRedemption then
		local current = SignalsReact.useSignalState(signalState.getTrialRedeemSuccessCount)

		local signalState6 = SignalsReact.useSignalState(signalState.getNotificationFreeTrialTopBarChip)
		local ref = React.useRef(current)
		React.useEffect(function()
			local refCurrent = ref.current

			ref.current = current
			if refCurrent < current and signalState6 then
				p.toggleWindow()
			end
		end, { current, signalState6, p.toggleWindow })
	end

	local result = React.useMemo(function()
		return fn(signalState2, signalState3)
	end, { signalState2, signalState3 })

	local homeLabel = localization.homeLabel
	local tabs = React.useMemo(function()
		local result2 = table.create(#result.categories)
		for k, category in result.categories do
			local text = if category.id == "home" then homeLabel else category.name
			result2[k] = { id = category.id, text = text }
		end
		return result2
	end, { result.categories, homeLabel })

	local callback = React.useCallback(function()
		if not isSideSheetEnabled then
			return nil
		end
		for _, category in result.categories do
			if category.name == "Robux" then
				return category.id
			end
		end
		return nil
	end, { result.categories })

	local selectedCategoryId, setSelectedCategoryId = React.useState(function()
		if isSideSheetEnabled and signalState4 then
			local result2 = callback()
			if result2 ~= nil then
				return result2
			end
		end
		if #result.categories > 0 then
			return result.categories[1].id
		end
		return ""
	end)

	local state, setState = React.useState(function()
		return nil
	end)
	local state2, setState2 = React.useState(function()
		return nil
	end)
	React.useEffect(function()
		local categories = result.categories
		if #categories == 0 then
			return
		end
		setSelectedCategoryId(function(id)
			for _, category in categories do
				if category.id == id then
					return id
				end
			end
			return categories[1].id
		end)
	end, { result.categories })

	React.useEffect(
		function()
			if isSideSheetEnabled and signalState4 and #result.categories > 0 then
				signalState.setShouldOpenToRobuxTab(false)
				local result2 = callback()
				if result2 ~= nil then
					setSelectedCategoryId(result2)
				end
			end
		end,
		{ callback, result.categories, signalState4, signalState.setShouldOpenToRobuxTab }
	)

	local result2 = false
	if FFlagHideHeaderForBuyRobuxInExperienceShop then
		result2 = React.useMemo(function()
			if #result.categories ~= 2 then
				return false
			end
			local flag = false
			local flag2 = false
			for _, category in result.categories do
				if category.name == "CommonUI.Features.Label.Home" then
					flag = true
				elseif category.name == "Robux" then
					flag2 = true
				end
			end
			return flag and flag2
		end, { result.categories })

		React.useEffect(function()
			return function()
				signalState.setOpenedFromBuyRobux(false)
			end
		end, { signalState.setOpenedFromBuyRobux })
	end

	React.useEffect(function()
		if state == nil or state2 == nil then
			return
		end
		if resolveItemForSelection(result.sections, state, state2) == nil then
			setState(nil)
			setState2(nil)
		end
	end, { result.sections, state, state2 })

	local itemForSelection = React.useMemo(function()
		return resolveItemForSelection(result.sections, state, state2)
	end, { result.sections, state, state2 })

	local robuxBonusOnlySelection = React.useMemo(function()
		return shopItemSelection.isRobuxBonusOnlySelection(
			result.sections,
			state,
			state2
		)
	end, { result.sections, state, state2 })

	local onCategorySelected = React.useCallback(function(p)
		setSelectedCategoryId(p)
	end, {})

	local searchQuery, setSearchQuery = React.useState("")
	local committedQuery, setCommittedQuery = React.useState("")

	React.useEffect(function()
		if not isQueryValid(searchQuery) then -- inferred equivalent call
			setCommittedQuery("")
			return
		end

		local flag = false
		task.delay(Constants.SEARCH_DEBOUNCE_SECONDS, function()
			if flag then
				return
			end
			setCommittedQuery(searchQuery)
		end)
		return function()
			flag = true
		end
	end, { searchQuery })

	local onSearchQueryChanged = React.useCallback(function(p: string)
		setSearchQuery(p)
	end, {})

	local onSearchSubmit = React.useCallback(function(text: string)
		setSearchQuery(text)
		if isQueryValid(text) then -- inferred equivalent call
			setCommittedQuery(text)
		else
			setCommittedQuery("")
		end
	end, {})

	local onItemActivated = React.useCallback(function(p: string, p2)
		if p2 == nil then
			return
		end
		if resolveItemForSelection(result.sections, p, p2) == nil then
			return
		end
		setState(p)
		setState2(p2)
	end, { result.sections })

	local onDetailsClose = React.useCallback(function()
		setState(nil)
		setState2(nil)
	end, {})

	local isSearchOpen, setIsSearchOpen = React.useState(false)

	local onSearchOpen = React.useCallback(function()
		setIsSearchOpen(true)
	end, {})

	local onSearchCancel = React.useCallback(function()
		setIsSearchOpen(false)
		setSearchQuery("")
		setCommittedQuery("")
	end, {})

	local setItemsPerRow = signalState.setItemsPerRow

	local state3, setState3 = React.useState(false)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X
		if x == 0 then
			return
		end

		local rounded = math.floor(x / Constants.MIN_TILE_WIDTH)
		local itemsPerRow = math.max(Constants.MIN_COLUMNS, math.min(Constants.ITEMS_PER_SECTION, rounded))
		setItemsPerRow(itemsPerRow)
		setState3(x < Constants.COMPACT_BREAKPOINT_WIDTH)
	end, { setItemsPerRow, setState3 })

	local fFlagEnableReportingFlowForExperienceShop = SharedFlags.FFlagEnableReportingFlowForExperienceShop

	local showInContextPersonalizedRecommendationsInExperienceShop = false
	if FFlagEnableContentPersonalizationForExperienceShop then
		local UniversalAppPolicy = require(parent.UniversalAppPolicy)
		showInContextPersonalizedRecommendationsInExperienceShop = UniversalAppPolicy.getAppFeaturePolicies().getShowInContextPersonalizedRecommendationsInExperienceShop()
	end

	local buildReportSession = React.useCallback(function()
		return {
			abuseVector = AbuseVector.InExperienceShop,
			targetId = tostring(game.PlaceId),
		}
	end, {})

	local shopReportOverflow = useShopReportOverflow.useShopReportOverflow({
		isReportingEnabled = fFlagEnableReportingFlowForExperienceShop,
		isContentPersonalizationEnabled = if FFlagEnableContentPersonalizationForExperienceShop
			then showInContextPersonalizedRecommendationsInExperienceShop
			else nil,

		buildReportSession = buildReportSession,
	})

	local offer = useShopOfferChip(InExperienceOffers.FeatureKeys.RobloxShop, state3)

	return {
		fullScreen = p.fullScreen,
		overMediaColor = tokens.Color.OverMedia.OverMedia_0.Color3,
		overMediaTransparency = tokens.Color.OverMedia.OverMedia_0.Transparency,
		onClose = p.toggleWindow,
		robuxPurchaseSuccess = robuxPurchaseSuccess,
		tabs = tabs,
		hideTabs = FFlagHideHeaderForBuyRobuxInExperienceShop and signalState5 and result2,
		selectedCategoryId = selectedCategoryId,
		onCategorySelected = onCategorySelected,
		searchQuery = searchQuery,
		committedQuery = committedQuery,
		onSearchQueryChanged = onSearchQueryChanged,
		onSearchSubmit = onSearchSubmit,
		isSearchOpen = isSearchOpen,
		onSearchOpen = onSearchOpen,
		onSearchCancel = onSearchCancel,
		sections = result.sections,
		selectedItem = itemForSelection,
		selectedItemDisableBuy = robuxBonusOnlySelection,
		onItemActivated = onItemActivated,
		onDetailsClose = onDetailsClose,
		itemsPerRow = itemsPerRow,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		isReportingEnabled = shopReportOverflow.isReportingEnabled,
		isContentPersonalizationEnabled = shopReportOverflow.isContentPersonalizationEnabled,
		isOverflowMenuOpen = shopReportOverflow.isOverflowMenuOpen,
		topBarReportSession = shopReportOverflow.reportSession,
		onOverflowActivated = shopReportOverflow.onOverflowActivated,
		onOverflowMenuClosed = shopReportOverflow.onOverflowMenuClosed,
		onMenuItemActivated = shopReportOverflow.onMenuItemActivated,
		onTopBarReportClose = shopReportOverflow.onReportClose,

		offer = offer,
	}
end

fn = function(signalState, sections)
	local idSet = {}
	for _, section in sections do
		idSet[section.id] = true
	end

	local flag = #sections > 0

	local categories = {}
	for _, category in signalState do
		if idSet[category.id] or flag then
			table.insert(categories, category)
		end
	end

	return {
		categories = categories,
		sections = sections,
	}
end

return useShopViewModel