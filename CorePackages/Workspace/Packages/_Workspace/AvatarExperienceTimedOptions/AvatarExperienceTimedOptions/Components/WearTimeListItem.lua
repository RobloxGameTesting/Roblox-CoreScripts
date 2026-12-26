local LocalizationService = game:GetService("LocalizationService")
local HttpService = game:GetService("HttpService")
local AvatarExperienceTimedOptions = script:FindFirstAncestor("AvatarExperienceTimedOptions")
local parent = AvatarExperienceTimedOptions.Parent
local React = require(parent.React)
local Localization = require(parent.Localization)
local Localization2 = require(parent.RobloxAppLocales).Localization
local useLocalization = Localization.Hooks.useLocalization
local NumberLocalization = Localization.NumberLocalization
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local View = Foundation.View
local Enums = Foundation.Enums
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local addUnifiedEventLogging = AvatarExperienceAnalytics.addUnifiedEventLogging
local UnifiedEventLogConstants = AvatarExperienceAnalytics.UnifiedEventLogConstants
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXWearTimeListItemUnifiedLogging = AvatarExperienceFlags.FFlagAXWearTimeListItemUnifiedLogging

local forwardRef = React.forwardRef(function(props, ref)
	local tokens = useTokens()
	local localization = React.useMemo(function()
		return Localization2.new(LocalizationService.RobloxLocaleId)
	end, {})
	local localization2 = useLocalization({
		infinite = "Feature.Durables.ItemDetails.WearTimeOptions.Button.Infinite",
		xDay = { "Feature.Durables.ItemDetails.WearTimeOptions.Button.XDay", num = props.days },
		xDays = { "Feature.Durables.ItemDetails.WearTimeOptions.Button.XDays", num = props.days },
	})

	local text
	if props.days == 0 then
		text = localization2.infinite
	elseif props.days == 1 then
		text = localization2.xDay
	else
		text = localization2.xDays
	end

	if FFlagAXWearTimeListItemUnifiedLogging and not ref then
		ref = React.createRef()
	end

	if FFlagAXWearTimeListItemUnifiedLogging then
		React.useEffect(function()
			addUnifiedEventLogging(ref, {
				action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
				elementName = "TIMED_OPTION_LIST_ITEM",
				elementMetadata = HttpService:JSONEncode({
					days = props.days == 0 and "permanent" or tostring(props.days),
					price = tostring(props.price),
				}),
			}, { sessionTagName = UnifiedEventLogConstants.L2_SESSION_TAG_NAME })
		end, { props.days, props.price })
	end

	return React.createElement(View, {
		tag = "row align-y-center gap-medium padding-medium radius-medium size-full-0 auto-y",
		ref = ref,
		onActivated = props.onActivated,
		backgroundStyle = if props.isActive then tokens.Color.Shift.Shift_300 else nil,
		LayoutOrder = props.LayoutOrder,
		stateLayer = { affordance = Enums.StateLayerAffordance.None },
		selection = { Selectable = true },
	}, {
		ContentContainer = React.createElement(
			View,
			{ tag = "row align-y-center size-full-0 auto-y flex-x-between", LayoutOrder = 1 },
			{
				DurationText = React.createElement(Text, {
					tag = "auto-xy",
					Text = text,
					textStyle = tokens.Color.Content.Emphasis,
					fontStyle = {
						Font = tokens.Typography.LabelMedium.Font,
						FontSize = tokens.FontSize.FontSize_400,
					},
					LayoutOrder = 1,
					selection = { Selectable = false },
				}),
				PriceContainer = React.createElement(
					View,
					{ tag = "row align-y-center gap-xsmall auto-xy", LayoutOrder = 2 },
					{
						RobuxIcon = React.createElement(Foundation.Icon, {
							name = Enums.IconName.Robux,
							variant = Enums.IconVariant.Regular,
							size = Enums.IconSize.Medium,
							style = tokens.Color.Content.Default,
							LayoutOrder = 1,
						}),
						PriceText = React.createElement(Text, {
							tag = "auto-xy",
							Text = NumberLocalization.localize(props.price, localization:GetLocale()),
							textStyle = tokens.Color.Content.Default,
							fontStyle = {
								Font = tokens.Typography.LabelMedium.Font,
								FontSize = tokens.FontSize.FontSize_400,
							},
							LayoutOrder = 2,
							selection = { Selectable = false },
						}),
					}
				),
			}
		),
	})
end)

return forwardRef