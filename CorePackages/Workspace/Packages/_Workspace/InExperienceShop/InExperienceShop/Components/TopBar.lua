local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local shopOverflowConstants = require(InExperienceShop.Components.Shared.shopOverflowConstants)

local FFlagEnableContentPersonalizationForExperienceShop = require(InExperienceShop.Flags.FFlagEnableContentPersonalizationForExperienceShop)
local FFlagUseAccountSettingsVlopKey = require(InExperienceShop.Flags.FFlagUseAccountSettingsVlopKey)
local FFlagAlignSideSheetWindowCloseRight = require(parent.SharedFlags).FFlagAlignSideSheetWindowCloseRight

local View = Foundation.View
local Text = Foundation.Text
local IconButton = Foundation.IconButton
local Menu = Foundation.Menu
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign
local Chip = Foundation.Chip
local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant

local OVERFLOW_ICON = shopOverflowConstants.OVERFLOW_ICON
local REPORT_ICON = shopOverflowConstants.REPORT_ICON
local REPORT_MENU_ITEM_ID = shopOverflowConstants.REPORT_MENU_ITEM_ID
local CONTENT_PERSONALIZATION_MENU_ITEM_ID = shopOverflowConstants.CONTENT_PERSONALIZATION_MENU_ITEM_ID
local CONTENT_PERSONALIZATION_ICON = shopOverflowConstants.CONTENT_PERSONALIZATION_ICON

local v = {
	title = "Feature.Avatar.Action.Shop",
	report = "Feature.Catalog.Action.Report",
	contentPersonalization = FFlagUseAccountSettingsVlopKey
		and "Feature.AccountSettings.Heading.Tab.PersonalizedRecommendations"
		or "Feature.InExperienceShop.Label.ContentPersonalization",
}

local function TopBar(props)
	local localization = useLocalization(v)

	local items = {}
	if props.isReportingEnabled then
		table.insert(items, {
			id = REPORT_MENU_ITEM_ID,
			icon = REPORT_ICON,
			text = localization.report,
		})
	end

	if FFlagEnableContentPersonalizationForExperienceShop and props.isContentPersonalizationEnabled then
		table.insert(items, {
			id = CONTENT_PERSONALIZATION_MENU_ITEM_ID,
			icon = CONTENT_PERSONALIZATION_ICON,
			text = localization.contentPersonalization,
		})
	end

	local isReportingEnabled = props.isReportingEnabled
	if FFlagEnableContentPersonalizationForExperienceShop and props.isContentPersonalizationEnabled then
		isReportingEnabled = true
	end

	local element = React.createElement(View, {
		tag = "auto-xy padding-top-xxsmall",
		LayoutOrder = if FFlagAlignSideSheetWindowCloseRight then 4 else 1,
	}, {
		CloseButton = React.createElement(IconButton, {
			icon = IconName.X,
			isCircular = false,
			size = InputSize.Medium,
			variant = ButtonVariant.Utility,
			onActivated = props.onClose,
		}),
	})

	local overflow
	if isReportingEnabled then
		overflow = React.createElement(
			Menu,
			{
				isOpen = props.isOverflowMenuOpen,
				items = items,
				size = InputSize.Medium,
				side = PopoverSide.Top,
				align = PopoverAlign.End,
				onPressedOutside = props.onOverflowMenuClosed,
				onActivated = props.onMenuItemActivated,
				LayoutOrder = 2,
				testId = "TopBar_OverflowMenu",
			},
			{
				Trigger = React.createElement(IconButton, {
					icon = OVERFLOW_ICON,
					isCircular = false,
					size = InputSize.Medium,
					variant = ButtonVariant.Utility,
					onActivated = props.onOverflowActivated,
					testId = "TopBar_OverflowButton",
				}),
			}
		)
	end

	return React.createElement(
		View,
		{ tag = "row flex-between align-y-center size-full-1200 padding-x-xlarge radius-medium bg-surface-0" },
		{
			Leading = React.createElement(
				View,
				{ tag = "row align-y-center gap-small auto-xy", LayoutOrder = 1 },
				{
					CloseButtonContainer = if FFlagAlignSideSheetWindowCloseRight then nil else element,

					Title = React.createElement(Text, {
						tag = "size-0-1000 auto-x text-heading-small text-align-y-center content-emphasis",
						Text = localization.title,
						LayoutOrder = 2,
					}),
				}
			),

			Trailing = React.createElement(
				View,
				{ tag = "row align-y-center gap-small auto-xy", LayoutOrder = 3 },
				{
					OfferChip = if props.showOfferChip
						then React.createElement(Chip, {
							text = props.offerChipText,

							leading = {
								iconName = props.offerChipIcon and IconName[props.offerChipIcon] or IconName.Tag,
								iconVariant = IconVariant.Filled,
							},
							size = ChipSize.Small,
							variant = ChipVariant.Standard,
							onActivated = props.onOfferChipActivated,
							LayoutOrder = 1,
							testId = "OfferChip",
						})
						else nil,

					Overflow = overflow,
					SearchButton = React.createElement(IconButton, {
						icon = IconName.MagnifyingGlass,
						isCircular = false,
						size = InputSize.Medium,
						variant = ButtonVariant.Utility,
						onActivated = props.onSearchOpen,
						LayoutOrder = 3,
						testId = "SearchButton",
					}),
					CloseButtonContainer = if FFlagAlignSideSheetWindowCloseRight then element else nil,
				}
			),
		}
	)
end

return TopBar