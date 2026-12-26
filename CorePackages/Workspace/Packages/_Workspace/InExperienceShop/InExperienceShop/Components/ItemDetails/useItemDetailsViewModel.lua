local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local SharedFlags = require(parent.SharedFlags)
local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local FFlagLuaAppEnableGamePassFreeTrials = require(InExperienceShop.Flags.FFlagLuaAppEnableGamePassFreeTrials)
local FFlagEnableFreeTrialTopBarChip = require(InExperienceShop.Flags.FFlagEnableFreeTrialTopBarChip)
local FFlagEnableGamePassTrialUnifiedLogging = require(InExperienceShop.Flags.FFlagEnableGamePassTrialUnifiedLogging)

local initiateShopItemPurchase = require(InExperienceShop.initiateShopItemPurchase)
local FFlagCategoryLoggingInShopPurchase = require(InExperienceShop.Flags.FFlagCategoryLoggingInShopPurchase)
local formatUpdatedDate = require(InExperienceShop.Utils.formatUpdatedDate)
local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local Constants = require(InExperienceShop.Constants)
local ShopPageType = require(InExperienceShop.Analytics.Constants).ShopPageType
local useGamePassTrialRedemption = require(InExperienceShop.Hooks.useGamePassTrialRedemption)
local useShopReportOverflow = require(InExperienceShop.Hooks.useShopReportOverflow)

local Types = require(InExperienceShop.Types)

local ItemDetailsView = require(script.Parent.ItemDetailsView)

local v = { product = "Feature.DeveloperProducts.Label.Product" }

local function findSectionForItem(signalState, id: string, itemType)
	for _, item in signalState do
		for _, item2 in item.items do
			if item2.id == id and item2.itemType == itemType then
				return item
			end
		end
	end
	return nil
end

local function categoryLabelForType(itemType, product: string): string -- 1 equivalent call inferred from this helper
	if itemType == "GamePass" then
		return "Game pass"
	end
	return product
end

local function useItemDetailsViewModel(data)
	local item = data.item
	local localization = useLocalization(v)

	local signalState = SignalsReact.useSignalState(getInExperienceShopStore)

	local signalState2
	if FFlagCategoryLoggingInShopPurchase then
		signalState2 = SignalsReact.useSignalState(signalState.getSections)
	end

	local signalState3 = SignalsReact.useSignalState(function(p)
		return signalState.getOwnership(p)[item.id]
	end)

	local showTry = SignalsReact.useSignalState(function(p): boolean
		if not FFlagLuaAppEnableGamePassFreeTrials or item.itemType ~= "GamePass" then
			signalState.getOwnership(p)
			return false
		end
		local available = signalState.getTrialAvailabilities(p).available
		return available[item.id] == true
	end)

	React.useEffect(function()
		if item.itemType == "GamePass" then
			signalState.fetchGamePassOwnership(item.id)
		end
	end, { item.id, item.itemType, signalState.fetchGamePassOwnership })

	local isOwned = if signalState3 ~= nil then signalState3 else item.isOwned

	local result = React.useMemo(
		function()
			local categoryLocation
			if FFlagCategoryLoggingInShopPurchase and signalState2 ~= nil then
				local section = findSectionForItem(signalState2, item.id, item.itemType)
				if section ~= nil then
					categoryLocation = {
						categoryGroup = section.categoryGroup,
						categoryPosition = section.id,
						categoryName = section.name,
						stableCategoryId = section.stableCategoryId,
					}
				end
			end
			return {
				shopPageType = if ShopPageType then ShopPageType.Category else nil,
				categoryLocation = categoryLocation,
				trialStatus = if FFlagEnableGamePassTrialUnifiedLogging and item.itemType == "GamePass"
					then showTry and isOwned ~= true and "available" or "unavailable"
					else nil,
			}
		end,
		{
			item.id,
			item.itemType,
			signalState2,
			if FFlagEnableGamePassTrialUnifiedLogging then showTry else nil,
			if FFlagEnableGamePassTrialUnifiedLogging then isOwned else nil,
		}
	)

	local onBuyActivated = React.useCallback(function()
		local categoryLocation = result.categoryLocation
		if categoryLocation ~= nil then
			initiateShopItemPurchase(item.id, item.itemType, result.shopPageType, categoryLocation)
		else
			initiateShopItemPurchase(item.id, item.itemType, result.shopPageType)
		end
	end, { item.id, item.itemType, result })

	local gamePassTrialRedemption = useGamePassTrialRedemption(
		item.id,
		result,
		if FFlagEnableFreeTrialTopBarChip then item.thumbnail else nil
	)

	if FFlagEnableGamePassTrialUnifiedLogging then
		local ref = React.useRef(nil)
		React.useEffect(function()
			if item.itemType ~= "GamePass" or not showTry or signalState3 ~= false then
				return
			end
			if ref.current == item.id then
				return
			end
			ref.current = item.id
			local sendGamePassTrialUnifiedEvent = require(InExperienceShop.Analytics.sendGamePassTrialUnifiedEvent)
			sendGamePassTrialUnifiedEvent.send({
				action = sendGamePassTrialUnifiedEvent.impressionAction,
				elementName = sendGamePassTrialUnifiedEvent.trialElement,
				itemId = item.id,
				shopPageType = result.shopPageType,
				trialStatus = result.trialStatus,
			})
		end, { item.id, item.itemType, showTry, signalState3, result })
	end

	local fFlagEnableReportingFlowForExperienceShop = SharedFlags.FFlagEnableReportingFlowForExperienceShop

	local buildReportSession = React.useCallback(function()
		if item.itemType == "GamePass" then
			return {
				abuseVector = AbuseVector.GamePass,
				targetId = item.id,
			}
		end
		return {
			abuseVector = AbuseVector.DeveloperProduct,
			targetId = item.id,
		}
	end, { item.id, item.itemType })

	local shopReportOverflow = useShopReportOverflow.useShopReportOverflow({
		isReportingEnabled = fFlagEnableReportingFlowForExperienceShop,
		buildReportSession = buildReportSession,
	})

	local updated = React.useMemo(function()
		return formatUpdatedDate(item.updated)
	end, { item.updated })

	local categoryLabel = categoryLabelForType(item.itemType, localization.product) -- inferred equivalent call

	local isCompact, setIsCompact = React.useState(false)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X
		if x <= 0 then
			return
		end
		local flag = x < Constants.COMPACT_BREAKPOINT_WIDTH
		setIsCompact(function(p)
			if p == flag then
				return p
			end
			return flag
		end)
	end, {})

	return {
		itemId = item.id,
		name = item.name,
		thumbnail = item.thumbnail,
		price = item.price,
		isOwned = isOwned,
		showTry = showTry,
		isActionLoading = gamePassTrialRedemption.isActionLoading,
		isActionDisabled = gamePassTrialRedemption.isActionDisabled,
		isBuyDisabled = data.disableBuy == true,
		description = item.description,
		creator = item.creator,
		categoryLabel = categoryLabel,
		updated = updated,
		isCompact = isCompact,
		isOverflowMenuOpen = shopReportOverflow.isOverflowMenuOpen,
		isReportingEnabled = shopReportOverflow.isReportingEnabled,
		reportSession = shopReportOverflow.reportSession,
		onClose = data.onClose,
		onBuyActivated = onBuyActivated,
		onTryActivated = gamePassTrialRedemption.onTryActivated,
		onOverflowActivated = shopReportOverflow.onOverflowActivated,
		onOverflowMenuClosed = shopReportOverflow.onOverflowMenuClosed,
		onMenuItemActivated = shopReportOverflow.onMenuItemActivated,
		onReportClose = shopReportOverflow.onReportClose,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}
end

return useItemDetailsViewModel