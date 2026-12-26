local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local SessionService = game:GetService("SessionService")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local Icon = Foundation.Icon
local Enums = Foundation.Enums
local Badge = Foundation.Badge
local useTokens = Foundation.Hooks.useTokens

local IconSize = Enums.IconSize

local useLocalization = require(parent.Localization).Hooks.useLocalization

local ShopItemFooter = require(InExperienceShop.Components.ShopItemFooter)
local useGamePassTrialRedemption = require(InExperienceShop.Hooks.useGamePassTrialRedemption)
local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local toUnifiedCategoryId = require(InExperienceShop.Analytics.toUnifiedCategoryId)
local computeShopRowTileWidths = require(InExperienceShop.Components.computeShopRowTileWidths)
local SHOP_ITEM_MEDIA_HEIGHT_SCALE = computeShopRowTileWidths.SHOP_ITEM_MEDIA_HEIGHT_SCALE
local FFlagEnableCategoryLoggingInShop = require(InExperienceShop.Flags.FFlagEnableCategoryLoggingInShop)
local FFlagCategoryLoggingInShopPurchase = require(InExperienceShop.Flags.FFlagCategoryLoggingInShopPurchase)
local FFlagEnableDiscountOnInShopTile = require(InExperienceShop.Flags.FFlagEnableDiscountOnInShopTile)
local FFlagLuaAppEnableGamePassFreeTrials = require(InExperienceShop.Flags.FFlagLuaAppEnableGamePassFreeTrials)
local FFlagUseOverMediaOnAllFreeTrialBadges = require(InExperienceShop.Flags.FFlagUseOverMediaOnAllFreeTrialBadges)
local FoundationBadgeOverMediaAdaptive = Foundation.Utility.Flags.FoundationBadgeOverMediaAdaptive
local FFlagEnableFreeTrialTopBarChip = require(InExperienceShop.Flags.FFlagEnableFreeTrialTopBarChip)
local FFlagEnableGamePassTrialUnifiedLogging = require(InExperienceShop.Flags.FFlagEnableGamePassTrialUnifiedLogging)
local getIconRichText = Foundation.Utility.getIconRichText
local formatPrice = if FFlagEnableDiscountOnInShopTile then require(InExperienceShop.Utils.formatPrice) else nil

local Types = require(InExperienceShop.Types)

local Constants = require(InExperienceShop.Constants)

local options = {
	freeTrial = "Feature.InExperienceShop.Label.FreeTrial",
	trial = "Feature.InExperienceShop.Label.Trial",
	active = "Feature.InExperienceShop.Label.Active",
	keepIt = "Feature.InExperienceShop.Label.KeepIt",
}

local function TrialBadge(props)
	local localization = useLocalization(options)
	local tokens = useTokens()

	local text
	if props.freeTrialStatus == "active" then
		text = localization.active
	elseif props.freeTrialStatus == "redeemed" then
		text = localization.keepIt
	else
		text = localization.trial
	end

	local variant
	if not FFlagUseOverMediaOnAllFreeTrialBadges and props.freeTrialStatus == "active" then
		variant = Enums.BadgeVariant.Emphasis
	elseif FoundationBadgeOverMediaAdaptive then
		variant = Enums.BadgeVariant.OverMediaWhite
	else
		variant = Enums.BadgeVariant.OverMedia
	end

	return React.createElement(Badge, {
		text = text,
		variant = variant,
		size = Enums.BadgeSize.Small,
		Position = UDim2.fromOffset(tokens.Gap.Small, tokens.Gap.Small),
		testId = "ShopItemTile-TrialBadge",
	})
end

local function FreeTrialLabel(props)
	local localization = useLocalization(options)
	local tokens = useTokens()

	return React.createElement(Text, {
		tag = "auto-xy",
		fontStyle = tokens.Typography.BodyMedium,
		Text = localization.freeTrial,
		LayoutOrder = props.LayoutOrder,
	})
end

local function ShopItemTile(props)
	local signalState = SignalsReact.useSignalState(getInExperienceShopStore)
	local ref = React.useRef(nil)

	local isOwned = SignalsReact.useSignalState(function(p)
		return signalState.getOwnership(p)[props.itemId]
	end)

	React.useEffect(function()
		if props.itemType == "GamePass" then
			signalState.fetchGamePassOwnership(props.itemId)
		end
	end, { props.itemId, props.itemType, signalState.fetchGamePassOwnership })

	local showTry = SignalsReact.useSignalState(function(p): boolean
		local available = signalState.getTrialAvailabilities(p).available
		if not FFlagLuaAppEnableGamePassFreeTrials or props.itemType ~= "GamePass" then
			return false
		end
		return available[props.itemId] == true
	end)

	local v = FFlagLuaAppEnableGamePassFreeTrials and showTry and not isOwned

	local signalState2 = if FFlagLuaAppEnableGamePassFreeTrials
		then SignalsReact.useSignalState(function(p): boolean
			local active = signalState.getTrialAvailabilities(p).active
			if props.itemType ~= "GamePass" then
				return false
			end
			return active[props.itemId] == true
		end)
		else false

	local signalState3 = if FFlagLuaAppEnableGamePassFreeTrials
		then SignalsReact.useSignalState(function(p): boolean
			local redeemed = signalState.getTrialAvailabilities(p).redeemed
			if props.itemType ~= "GamePass" or redeemed == nil then
				return false
			end
			return redeemed[props.itemId] ~= nil
		end)
		else false
	local freeTrialStatus = v and "available"
		or signalState2 and not isOwned and "active"
		or signalState3 and "redeemed"
		or nil
	local trialStatus = if not FFlagEnableGamePassTrialUnifiedLogging or props.itemType ~= "GamePass"
		then nil
		else freeTrialStatus == "available" and "available" or freeTrialStatus == "active" and "Active" or freeTrialStatus == "redeemed" and "Redeemed" or "unavailable"

	local signalState4 = if FFlagEnableGamePassTrialUnifiedLogging
		then SignalsReact.useSignalState(function(p)
			local trialAvailabilityPhase = signalState.getTrialAvailabilityPhase(p)
			return if props.itemType == "GamePass" then trialAvailabilityPhase else "settled"
		end)
		else "settled"
	local v2

	if trialStatus == nil then
		v2 = nil
	else
		v2 = {
			shopPageType = props.shopPageType,
			universeId = if props.universeId ~= nil then tonumber(props.universeId) else nil,
			trialStatus = trialStatus,
		}
	end
	React.useEffect(
		function()
			if
				FFlagEnableGamePassTrialUnifiedLogging
				and props.itemType == "GamePass"
				and signalState4 ~= "settled"
			then
				return
			end

			task.defer(function()
				local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
				local addUnifiedEventLogging = AvatarExperienceAnalytics.addUnifiedEventLogging
				local mapShopItemTypeToUnifiedItemType = require(InExperienceShop.Utils.mapShopItemTypeToUnifiedItemType)

				local itemType = mapShopItemTypeToUnifiedItemType(props.itemType)
				if itemType == nil then
					return
				end

				local fFlagAXUnifiedEventStrictPayloads = AvatarExperienceAnalytics.Flags.FFlagAXUnifiedEventStrictPayloads
				local state = {
					universeId = if props.universeId ~= nil then tonumber(props.universeId) else game.GameId,
					itemId = props.itemId,
					itemType = itemType,
					categoryId = if fFlagAXUnifiedEventStrictPayloads
						then toUnifiedCategoryId(props.categoryId)
						else props.categoryId,
					gridPositionRow = props.gridPositionRow,
					gridPositionColumn = props.gridPositionColumn,
					categoryType = if FFlagEnableCategoryLoggingInShop then props.categoryType else nil,
					stableCategoryId = if FFlagEnableCategoryLoggingInShop then props.stableCategoryId else nil,
					categoryGroup = if FFlagEnableCategoryLoggingInShop then props.categoryGroup else nil,
					categoryName = if FFlagEnableCategoryLoggingInShop then props.categoryName else nil,
				}

				if FFlagEnableGamePassTrialUnifiedLogging and props.itemType == "GamePass" then
					state.trialStatus = trialStatus

					local elementsShown
					if trialStatus == "available" then
						elementsShown = "try_button,trial_badge,free_trial_text"
					elseif trialStatus == "Redeemed" then
						elementsShown = props.price ~= nil and "trialed_badge,price" or "trialed_badge"
					elseif trialStatus == "Active" then
						elementsShown = props.price ~= nil and "active_badge,price" or "active_badge"
					end

					if elementsShown ~= nil then
						state.elementMetadata = game:GetService("HttpService"):JSONEncode({
							elementsShown = elementsShown,
						})
					elseif ref.current ~= nil then
						local unifiedEventLogConstants = AvatarExperienceAnalytics.UnifiedEventLogConstants
						ref.current:SetAttribute(unifiedEventLogConstants.ATTRIBUTE_PREFIX .. "elementMetadata", nil)
					end
				end
				addUnifiedEventLogging(ref, state, {
					sessionTagName = SessionService:GetSessionTag("level2a"),
				})
			end)
		end,
		{
			props.itemId,
			props.itemType,
			props.universeId,
			props.categoryId,
			props.gridPositionRow,
			props.gridPositionColumn,
			if FFlagEnableCategoryLoggingInShop then props.categoryType else nil,
			if FFlagEnableCategoryLoggingInShop then props.stableCategoryId else nil,
			if FFlagEnableCategoryLoggingInShop then props.categoryGroup else nil,
			if FFlagEnableCategoryLoggingInShop then props.categoryName else nil,
			if FFlagEnableGamePassTrialUnifiedLogging then signalState4 else nil,
			if FFlagEnableGamePassTrialUnifiedLogging then trialStatus else nil,
			if FFlagEnableGamePassTrialUnifiedLogging then props.price else nil,
		}
	)

	local onItemActivated = props.onItemActivated

	local itemType = props.itemType
	local callback = React.useCallback(function()
		if onItemActivated then
			onItemActivated(props.itemId, itemType)
		end
	end, { props.itemId, itemType, onItemActivated })

	local v3
	if FFlagCategoryLoggingInShopPurchase then
		local v4 = {
			categoryGroup = props.categoryGroup,
			categoryPosition = props.categoryId,
			gridPositionRow = props.gridPositionRow,
			gridPositionColumn = props.gridPositionColumn,
			categoryName = props.categoryName,
			stableCategoryId = props.stableCategoryId,
		}

		if
			v4.categoryGroup ~= nil
			or v4.categoryPosition ~= nil
			or v4.gridPositionRow ~= nil
			or v4.gridPositionColumn ~= nil
			or v4.categoryName ~= nil
			or v4.stableCategoryId ~= nil
		then
			v3 = v4
		end
	end

	local gamePassTrialRedemption = useGamePassTrialRedemption(props.itemId, {
		shopPageType = props.shopPageType,
		categoryLocation = v3,
		universeId = if v2 ~= nil then v2.universeId else nil,
		trialStatus = if v2 ~= nil then v2.trialStatus else nil,
	}, if FFlagEnableFreeTrialTopBarChip then props.thumbnail else nil)

	local v4 = FFlagEnableDiscountOnInShopTile
		and props.userBasePriceInRobux ~= nil
		and props.price ~= nil
		and props.userBasePriceInRobux > props.price
	local formattedPrice = if v4 and formatPrice then formatPrice(props.userBasePriceInRobux) else nil
	local text = if v4 and formatPrice then formatPrice(props.price) else nil

	if FFlagEnableGamePassTrialUnifiedLogging and props.itemType == "GamePass" and signalState4 ~= "settled" then
		return React.createElement(View, {
			tag = "col fill size-full-0 auto-y radius-medium clip bg-shift-200",
			LayoutOrder = props.LayoutOrder,
			testId = "ShopItemTile-TrialLoading",
		}, {
			Media = React.createElement(View, {
				tag = "radius-medium bg-shift-200",
				Size = UDim2.fromScale(1, SHOP_ITEM_MEDIA_HEIGHT_SCALE),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				LayoutOrder = 1,
			}),
			TileContent = React.createElement(
				View,
				{ tag = "col gap-medium size-full-0 auto-y padding-medium", LayoutOrder = 2 },
				{
					Title = React.createElement(View, {
						tag = "radius-small bg-shift-200",
						Size = UDim2.new(1, 0, 0, 16),
						LayoutOrder = 1,
					}),
					Price = React.createElement(View, {
						tag = "radius-small bg-shift-200",
						Size = UDim2.new(0.4, 0, 0, 12),
						LayoutOrder = 2,
					}),
					Button = React.createElement(View, {
						tag = "radius-small bg-shift-200",
						Size = UDim2.new(1, 0, 0, 28),
						LayoutOrder = 3,
					}),
				}
			),
		})
	end

	return React.createElement(View, {
		tag = "col fill size-full-0 auto-y radius-medium clip bg-shift-200",
		LayoutOrder = props.LayoutOrder,
		onActivated = if onItemActivated then callback else nil,
		ref = ref,
	}, {
		Media = React.createElement(Image, {
			tag = "radius-medium bg-shift-200",
			testId = "ShopItemTile-Thumbnail",
			Size = UDim2.fromScale(1, SHOP_ITEM_MEDIA_HEIGHT_SCALE),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			Image = props.thumbnail,
			ScaleType = Enum.ScaleType.Fit,
			LayoutOrder = 1,
		}, {
			TrialBadge = if freeTrialStatus ~= nil
				then React.createElement(TrialBadge, { freeTrialStatus = freeTrialStatus })
				else nil,
		}),

		TileContent = React.createElement(
			View,
			{ tag = "col gap-medium size-full-0 auto-y padding-medium", LayoutOrder = 2 },
			{
				ContentHeader = React.createElement(
					View,
					{ tag = "col size-full-0 auto-y", LayoutOrder = 1 },
					{
						Title = React.createElement(Text, {
							tag = "size-full-0 auto-y text-title-medium text-align-x-left text-truncate-end content-emphasis",
							Text = props.name,
							LayoutOrder = 1,
						}),
						FreeTrialLabel = if v then React.createElement(FreeTrialLabel, { LayoutOrder = 2 }) else nil,
						Metadata = if props.price and not v
							then (if FFlagEnableDiscountOnInShopTile then React.createElement(
								View,
								{ tag = "row align-y-center gap-xsmall auto-xy", LayoutOrder = 2 },
								{
									SalePrice = React.createElement(
										View,
										{ tag = "row align-y-center gap-xsmall auto-xy", LayoutOrder = 1 },
										{
											SaleRobuxIcon = React.createElement(Icon, {
												name = Constants.ROBUX_ICON,
												size = IconSize.Small,
												LayoutOrder = 1,
											}),
											SalePriceLabel = React.createElement(Text, {
												tag = "auto-xy text-body-medium text-truncate-end content-emphasis",
												Text = text or tostring(props.price),
												LayoutOrder = 2,
											}),
										}
									),
									OriginalPrice = if v4 and formattedPrice
										then React.createElement(Text, {
											tag = "auto-xy text-body-small text-truncate-end content-default",
											Text = "<s>" .. getIconRichText(Enums.IconName.Robux) .. " "
												.. formattedPrice .. "</s>",
											RichText = true,
											LayoutOrder = 2,
										})
										else nil,
								}
							) else React.createElement(
								View,
								{ tag = "row align-y-center gap-xsmall auto-xy", LayoutOrder = 2 },
								{
									RobuxIcon = React.createElement(Icon, {
										name = Constants.ROBUX_ICON,
										size = IconSize.Small,
										LayoutOrder = 1,
									}),
									PriceLabel = React.createElement(Text, {
										tag = "auto-xy text-body-medium text-truncate-end content-default",
										Text = tostring(props.price),
										LayoutOrder = 2,
									}),
								}
							))
							else nil,
					}
				),

				Footer = React.createElement(ShopItemFooter, {
					itemId = props.itemId,
					itemType = props.itemType,
					isOwned = isOwned,
					showTry = showTry,
					isActionLoading = gamePassTrialRedemption.isActionLoading,
					isActionDisabled = gamePassTrialRedemption.isActionDisabled,
					onTryActivated = gamePassTrialRedemption.onTryActivated,
					price = props.price,
					shopPageType = props.shopPageType,
					purchaseCategoryLocation = v3,
					LayoutOrder = 2,
				}),
			}
		),
	})
end

return React.memo(ShopItemTile)