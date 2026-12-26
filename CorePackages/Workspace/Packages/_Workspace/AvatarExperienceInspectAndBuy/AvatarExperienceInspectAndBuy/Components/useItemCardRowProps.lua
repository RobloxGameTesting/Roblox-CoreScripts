local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local SessionService = game:GetService("SessionService")
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Localization = require(parent.Localization)
local AXCommon = require(parent.AXCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardThumbnail = AvatarExperienceUIKit.ItemCardComponents.ItemCardThumbnail
local AvatarExperienceTimedOptions = require(parent.AvatarExperienceTimedOptions)
local WearTimeSelectedOptionInList = AvatarExperienceTimedOptions.WearTimeSelectedOptionInList
local useLocalization = Localization.Hooks.useLocalization
local React = require(parent.React)
local useConvertedItemData = require(AvatarExperienceInspectAndBuy.Hooks.useConvertedItemData)
local useRobloxPlusUpsell = require(AvatarExperienceInspectAndBuy.Hooks.useRobloxPlusUpsell)
local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies
local Types = require(AvatarExperienceInspectAndBuy.Types)
local Constants = require(AvatarExperienceInspectAndBuy.Constants)
local AssetLocalizationKeys = Constants.AssetLocalizationKeys
local BundleLocalizationKeys = Constants.BundleLocalizationKeys
local PriceStatusLocalizationKeys = Constants.PriceStatusLocalizationKeys
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local addUnifiedEventLogging = AvatarExperienceAnalytics.addUnifiedEventLogging
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local getItemThumbnailUrl = require(AvatarExperienceInspectAndBuy.Utils.getItemThumbnailUrl)
local getCatalogCardItemType = require(AvatarExperienceInspectAndBuy.Utils.getCatalogCardItemType)
local getPriceLineContent = require(AvatarExperienceInspectAndBuy.Utils.getPriceLineContent)
local itemDetailsUtils = require(AvatarExperienceInspectAndBuy.Utils.itemDetailsUtils)
local getPriceInRobux = itemDetailsUtils.getPriceInRobux
local getPriceStatus = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatus)
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local ItemSelectionStoreContext = require(AvatarExperienceInspectAndBuy.Contexts.ItemSelectionStoreContext)
local useItemSelectionStore = ItemSelectionStoreContext.useItemSelectionStore

local FFlagAXMarketplaceLicensingItemCards = require(parent.AvatarExperienceFlags).FFlagAXMarketplaceLicensingItemCards
local FFlagAXIaBPlusExclusiveUpsell = require(parent.AvatarExperienceFlags).FFlagAXIaBPlusExclusiveUpsell

local CatalogItemCardStatusIconTypeEnum = AXCommon.Components.CatalogItemCard.CatalogItemCardStatusIconTypeEnum

local function useItemCardRowProps(props, layoutOrder: number, p, callback, p2: number)
	local tokens = useTokens()
	local convertedItemData, done = useConvertedItemData(props)
	local localizationKeys
	if props.itemType == ItemTypeEnum.Bundle then
		localizationKeys = BundleLocalizationKeys
	else
		localizationKeys = AssetLocalizationKeys
	end

	local joined = Cryo.Dictionary.join(
		localizationKeys,
		PriceStatusLocalizationKeys,
		if FFlagAXIaBPlusExclusiveUpsell then {
			exclusiveWithPlus = "Feature.Avatar.BackgroundGeneration.Label.ExclusiveWithPlus",
		} else {}
	)
	local localization = useLocalization(joined)

	local robloxPlusUpsell = if FFlagAXIaBPlusExclusiveUpsell then useRobloxPlusUpsell(convertedItemData) else nil

	local itemSelectionStore = useItemSelectionStore()
	local signalState = useSignalState(itemSelectionStore.getItemData(props.id))

	local isOwned = React.useMemo(function()
		return getPriceStatus(convertedItemData) == PriceStatus.Owned
	end, { convertedItemData })

	React.useEffect(function()
		if not convertedItemData or not convertedItemData.timedOptions then
			return
		end

		local priceInRobux = getPriceInRobux(convertedItemData, getPriceStatus(convertedItemData)) or 0
		local clone = table.clone(convertedItemData.timedOptions)
		table.insert(clone, {
			days = 0,
			price = priceInRobux,
			selected = true,
		})
		itemSelectionStore.setItemData(props.id, { timedOptions = clone })
	end, { convertedItemData, props.id, itemSelectionStore })

	local onTimedOptionPriceChanged = React.useCallback(function(price: number, days: number?)
		if not signalState or not signalState.timedOptions then
			return
		end

		local timedOptions = {}
		for _, timedOption in signalState.timedOptions do
			table.insert(timedOptions, {
				days = timedOption.days,
				price = timedOption.price,
				selected = timedOption.price == price and (days == nil or timedOption.days == days),
			})
		end

		itemSelectionStore.setItemData(props.id, { timedOptions = timedOptions })
	end, { props.id, signalState, itemSelectionStore })

	local timedOptions = signalState and signalState.timedOptions or nil

	local price = React.useMemo(function()
		if not timedOptions then
			return nil
		end
		for _, timedOption in timedOptions do
			if timedOption.selected then
				return timedOption.price
			end
		end
		return nil
	end, { timedOptions })

	if not convertedItemData then
		return {}
	end

	local itemThumbnailUrl = getItemThumbnailUrl(props)
	local itemSubType = localization[convertedItemData.itemSubType]
	local catalogCardItemType = getCatalogCardItemType(convertedItemData.itemRestrictions)
	local itemStatus
	if convertedItemData.timedOptions and not isOwned then
		itemStatus = { type = "icon", iconType = CatalogItemCardStatusIconTypeEnum.Durable }
	end

	local priceLineContent
	if
		FFlagAXIaBPlusExclusiveUpsell
		and done == retrievalStatus.Done
		and convertedItemData.isPlusExclusive
		and not isOwned
		and not getAppFeaturePolicies().getDisableBlackbirdEntrypoints()
	then
		priceLineContent = {
			{
				type = "text",
				text = localization.exclusiveWithPlus,
				icon = Foundation.Enums.IconName.RobloxPlus,
			},
		}
	elseif done == retrievalStatus.Done then
		priceLineContent = getPriceLineContent(
			convertedItemData,
			tokens,
			localization
		)
	end

	local actionButton
	if robloxPlusUpsell then
		actionButton = React.createElement(Foundation.Button, {
			testId = `--economy-avatar-experience-button-item-row-get-roblox-plus-{p}-{props.itemType}-{props.id}`,
			text = robloxPlusUpsell.text,
			size = Foundation.Enums.InputSize.Small,
			variant = Foundation.Enums.ButtonVariant.Standard,
			onActivated = robloxPlusUpsell.onActivated,
		})
	end

	local creator
	if convertedItemData.creator then
		creator = {
			name = convertedItemData.creator.creatorName or "",
			verified = convertedItemData.creator.creatorHasVerifiedBadge,
		}
	end

	local ref = React.useRef(nil)
	React.useEffect(function()
		addUnifiedEventLogging(ref, {
			action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
			surface = UnifiedLoggingSurface.IN_EXPERIENCE_INSPECT_BUY,
			elementName = "CLICK_INSPECTBUY_ITEM_" .. props.id,
		}, {
			sessionTagName = SessionService:GetSessionTag("level2a"),
		})
	end, { props.id })

	local onActivated = React.useCallback(function()
		callback(props)
	end, { callback, props })

	return {
		title = convertedItemData.name,
		presentationSlot = React.createElement(ItemCardThumbnail, { url = itemThumbnailUrl }),
		itemSubType = itemSubType,
		itemType = catalogCardItemType,
		creator = creator,
		itemLicensingInfo = if FFlagAXMarketplaceLicensingItemCards then convertedItemData.itemLicensingInfo else nil,
		priceLineContent = priceLineContent,
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(p2, 0),
		headerSize = UDim2.fromOffset(p2, p2),
		footerAutomaticSize = Enum.AutomaticSize.XY,
		AutomaticSize = Enum.AutomaticSize.XY,
		onActivated = onActivated,
		ref = ref,
		itemStatus = itemStatus,
		isOwned = isOwned,
		timedOptions = timedOptions,
		onTimedOptionPriceChanged = onTimedOptionPriceChanged,
		selectedTimedOptionPrice = price,
		wearTimeSelectedOptionInList = WearTimeSelectedOptionInList,
		actionButton = actionButton,
	}
end

return useItemCardRowProps