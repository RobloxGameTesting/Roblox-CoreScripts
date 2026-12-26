local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent
local HttpService = game:GetService("HttpService")
local React = require(parent.React)
local useEffect = React.useEffect
local AppBlox = require(parent.AppBlox)
local Foundation = require(parent.Foundation)
local useCallback = React.useCallback

local Cryo = require(parent.Cryo)
local Types = require(SocialUpsell.Types)
local Constants = require(SocialUpsell.Constants)
local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)
local isCompactUpsellBanner = require(SocialUpsell.Utils.isCompactUpsellBanner)
local getUpsellSignalStore = require(SocialUpsell.SignalStores.getUpsellSignalStore)

local SocialUpsellAnalytics = require(SocialUpsell.Analytics.SocialUpsellAnalytics)
local UpsellComponent = require(SocialUpsell.Analytics.Enum.UpsellComponent)
local eventTypes = require(parent.SocialLuaAnalytics).Analytics.Enums.EventTypes

local FFlagAgeBasedUXHomepageVerificationBannerGreyButton = require(parent.SharedFlags).FFlagAgeBasedUXHomepageVerificationBannerGreyButton

local UPSELL_BUTTON_ACTION = Constants.UPSELL_BUTTON_ACTION
local ButtonVariant = Foundation.Enums.ButtonVariant

local Banner = AppBlox.Banner

local v = { isContained = true }

local function getButtonVariant(button, config) -- 1 equivalent call inferred from this helper
	if FFlagAgeBasedUXHomepageVerificationBannerGreyButton and button.variantOverride then
		return button.variantOverride
	end

	local compactUpsellBanner = isCompactUpsellBanner(config)
	if button.action then
		if button.action == UPSELL_BUTTON_ACTION.Primary then
			return if compactUpsellBanner then ButtonVariant.SoftEmphasis else ButtonVariant.Emphasis
		end
		if button.action == UPSELL_BUTTON_ACTION.Secondary then
			return ButtonVariant.Utility
		end
	end
	return nil
end

local function getBannerPropsFromConfig(config, dict)
	local badges = {}
	local buttons = {}

	if config.buttons then
		for _, button in config.buttons do
			table.insert(buttons, {
				text = button.text,
				variant = getButtonVariant(button, config), -- inferred equivalent call
				onActivated = dict[button.action],
			})
		end
	end

	if config.labelItems then
		for _, labelItem in config.labelItems do
			if labelItem.type == Constants.UPSELL_LABEL_ITEM_TYPE_COUNTDOWN then
				table.insert(badges, {
					text = labelItem.text,
					icon = {
						variant = Foundation.Enums.IconVariant.Filled,
						position = Foundation.Enums.IconPosition.Left,
						name = Foundation.Enums.IconName.Clock,
					},
					variant = Foundation.Enums.BadgeVariant.Neutral,
				})
			end
		end
	end

	return {
		title = config.title,
		body = config.body,
		badges = badges,
		buttons = buttons,
		onDismiss = if config.isDismissable then dict[UPSELL_BUTTON_ACTION.Dismiss] else nil,
		image = config.image,
		icon = if config.image then nil else config.icon,
	}
end

local function UpsellBanner(p)
	local union = Cryo.Dictionary.union(v, p)

	local impressionId = React.useMemo(function()
		return union.impressionId or HttpService:GenerateGUID(false)
	end, { union.impressionId, union.config.type })

	local ref = React.useRef(nil)
	local upsellSignalStore = getUpsellSignalStore()

	local upsellStage = React.useMemo(function()
		return SocialUpsellAnalytics.evaluateUpsellStage(
			union.upsellEntrySurface,
			UpsellComponent.Banner,
			union.upsellEntryComponent
		)
	end, { union.upsellEntrySurface, union.upsellEntryComponent })

	useEffect(
		function()
			if impressionId and ref.current ~= impressionId then
				SocialUpsellAnalytics.logUpsellEvent(eventTypes.SocialUpsellShown, {
					upsellPurpose = union.config.type,
					upsellEntrySurface = union.upsellEntrySurface,
					upsellStage = upsellStage,
					upsellImpressionId = impressionId,
					upsellComponent = UpsellComponent.Banner,
					conversationId = union.conversationId,
					upsellEntryComponent = union.upsellEntryComponent,
				})

				ref.current = impressionId
			end
		end,
		{
			union.config.type,
			union.upsellEntrySurface,
			upsellStage,
			impressionId,
			union.upsellEntryComponent,
		}
	)

	useEffect(function()
		local kind = union.config.type
		local upsellEntrySurface = union.upsellEntrySurface
		upsellSignalStore.setUpsellBannerData(kind, upsellEntrySurface, union.config)

		return function()
			upsellSignalStore.setUpsellBannerData(kind, upsellEntrySurface, nil)
		end
	end, { union.upsellEntrySurface, union.config, upsellSignalStore })

	local callback = useCallback(
		function(callback, btn)
			return function()
				SocialUpsellAnalytics.logUpsellEvent(eventTypes.SocialUpsellButtonClick, {
					upsellPurpose = union.config.type,
					upsellEntrySurface = union.upsellEntrySurface,
					upsellStage = upsellStage,
					upsellImpressionId = impressionId,
					upsellComponent = UpsellComponent.Banner,
					btn = btn,
					conversationId = union.conversationId,
					upsellEntryComponent = union.upsellEntryComponent,
				})
				callback(impressionId)
			end
		end,
		{
			union.upsellEntrySurface,
			union.config.type,
			upsellStage,
			impressionId,
			union.upsellEntryComponent,
		}
	)

	local callback2 = useCallback(
		callback(union.onPrimaryAction, UPSELL_BUTTON_ACTION.Primary),
		{ callback, union.onPrimaryAction }
	)

	local callback3 = useCallback(
		callback(union.onSecondaryAction, UPSELL_BUTTON_ACTION.Secondary),
		{ callback, union.onSecondaryAction }
	)

	local callback4 = useCallback(
		callback(union.onDismiss, "Dismiss"),
		{ callback, union.onDismiss }
	)

	local bannerProps = React.useMemo(
		function()
			return getBannerPropsFromConfig(union.config, {
				[UPSELL_BUTTON_ACTION.Primary] = callback2,
				[UPSELL_BUTTON_ACTION.Secondary] = callback3,
				[UPSELL_BUTTON_ACTION.Dismiss] = callback4,
			})
		end,
		{
			union.config,
			callback2,
			callback3,
			callback4,
		}
	)
	return React.createElement(
		Banner,
		Cryo.Dictionary.join(bannerProps, { isContained = union.isContained })
	)
end

return UpsellBanner