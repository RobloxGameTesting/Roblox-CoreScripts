local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local VerifiedBadges = require(parent.VerifiedBadges)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Types = require(InExperienceShop.Types)

local formatPrice = require(InExperienceShop.Utils.formatPrice)

local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local Icon = Foundation.Icon
local Button = Foundation.Button
local IconButton = Foundation.IconButton
local Divider = Foundation.Divider
local Menu = Foundation.Menu
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local IconSize = Foundation.Enums.IconSize
local FillBehavior = Foundation.Enums.FillBehavior
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local Constants = require(InExperienceShop.Constants)
local shopOverflowConstants = require(InExperienceShop.Components.Shared.shopOverflowConstants)
local useShopReportOverflow = require(InExperienceShop.Hooks.useShopReportOverflow)

local OVERFLOW_ICON = shopOverflowConstants.OVERFLOW_ICON
local REPORT_ICON = shopOverflowConstants.REPORT_ICON
local REPORT_MENU_ITEM_ID = shopOverflowConstants.REPORT_MENU_ITEM_ID

local options = {
	owned = "Feature.Catalog.Label.Owned",
	buy = "Feature.Catalog.Action.Buy",
	try = "Feature.Catalog.Action.Try",
	total = "Feature.Catalog.Label.TotalUnformatted",
	category = "Feature.Catalog.Label.Category",
	updated = "Feature.GameDetails.Label.Updated",
	report = "Feature.Catalog.Action.Report",
	noDescription = "Feature.InExperienceShop.Label.NoDescription",
}

local function CreatorRow(props)
	local creator = props.creator
	local text = if creator.hasVerifiedBadge then creator.name .. VerifiedBadges.emoji.verified else creator.name

	return React.createElement(Text, {
		tag = "size-full-0 auto-y text-body-large text-align-x-left text-truncate-end content-muted",
		Text = text,
		LayoutOrder = props.LayoutOrder,
		testId = "ItemDetailsView_CreatorRow",
	})
end

local function DetailRow(props)
	return React.createElement(View, {
		tag = "row flex-x-between align-y-center size-full-0 auto-y padding-y-medium",
		LayoutOrder = props.LayoutOrder,
	}, {
		Label = React.createElement(Text, {
			tag = "auto-xy text-body-medium content-muted",
			Text = props.label,
			LayoutOrder = 1,
		}),
		Value = React.createElement(Text, {
			tag = "auto-xy text-caption-large content-emphasis",
			Text = props.value,
			LayoutOrder = 2,
		}),
	})
end

local function ItemDetailsView(props)
	local localization = useLocalization(options)
	local description
	if props.description ~= nil and props.description ~= "" then
		description = props.description
	else
		description = localization.noDescription
	end
	local isOwned = props.isOwned == true
	local isBuyDisabled = props.isBuyDisabled == true
	local hasPrice = props.price ~= nil
	local isCompact = props.isCompact

	local children = {}
	children.Category = React.createElement(DetailRow, {
		label = localization.category,
		value = props.categoryLabel,
		LayoutOrder = 1,
	})
	children.CategoryDivider = React.createElement(Divider, { LayoutOrder = 2 })
	if props.updated ~= nil and props.updated ~= "" then
		children.Updated = React.createElement(DetailRow, {
			label = localization.updated,
			value = props.updated,
			LayoutOrder = 3,
		})
		children.UpdatedDivider = React.createElement(Divider, { LayoutOrder = 4 })
	end

	local flag = props.creator ~= nil and props.creator.name ~= nil and props.creator.name ~= ""

	local titleBlock = React.createElement(
		View,
		{ tag = "col gap-xxsmall size-full-0 auto-y", LayoutOrder = 1 },
		{
			Name = React.createElement(Text, {
				tag = "size-full-0 auto-y text-heading-small text-align-x-left text-truncate-end content-emphasis",
				Text = props.name,
				LayoutOrder = 1,
			}),
			Creator = if flag
				then React.createElement(CreatorRow, {
					creator = props.creator,
					LayoutOrder = 2,
				})
				else nil,
		}
	)

	local description2 = React.createElement(Text, {
		tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
		Text = description,
		LayoutOrder = 2,
	})

	local detailsList = React.createElement(
		View,
		{ tag = "col size-full-0 auto-y", LayoutOrder = 3 },
		children
	)

	local totalRow = React.createElement(
		View,
		{ tag = "row flex-x-between align-y-center size-full-0 auto-y", LayoutOrder = 2 },
		{
			TotalLabel = React.createElement(Text, {
				tag = "auto-xy text-title-medium content-emphasis",
				Text = localization.total,
				LayoutOrder = 1,
			}),
			Price = if hasPrice
				then React.createElement(
					View,
					{ tag = "row align-y-center gap-xsmall auto-xy", LayoutOrder = 2 },
					{
						RobuxIcon = React.createElement(Icon, {
							name = Constants.ROBUX_ICON,
							size = IconSize.Small,
							LayoutOrder = 1,
						}),
						PriceLabel = React.createElement(Text, {
							tag = "auto-xy text-body-medium content-default",
							Text = formatPrice(props.price),
							LayoutOrder = 2,
						}),
					}
				)
				else nil,
		}
	)

	local items = {}
	if props.isReportingEnabled then
		table.insert(items, {
			id = REPORT_MENU_ITEM_ID,
			icon = REPORT_ICON,
			text = localization.report,
		})
	end

	local overflow
	if props.isReportingEnabled then
		overflow = React.createElement(Menu, {
			isOpen = props.isOverflowMenuOpen,
			items = items,
			size = InputSize.Medium,

			side = PopoverSide.Top,
			align = PopoverAlign.End,
			onPressedOutside = props.onOverflowMenuClosed,
			onActivated = props.onMenuItemActivated,
			LayoutOrder = 3,
			testId = "ItemDetailsView_OverflowMenu",
		}, {
			Trigger = React.createElement(IconButton, {
				icon = OVERFLOW_ICON,
				size = InputSize.Medium,
				variant = ButtonVariant.Standard,
				onActivated = props.onOverflowActivated,
				testId = "ItemDetailsView_OverflowButton",
			}),
		})
	else
		overflow = React.createElement(IconButton, {
			icon = OVERFLOW_ICON,
			size = InputSize.Medium,
			variant = ButtonVariant.Standard,
			onActivated = props.onOverflowActivated,
			LayoutOrder = 3,
			testId = "ItemDetailsView_OverflowButton",
		})
	end

	local actionRow = React.createElement(
		View,
		{ tag = "row align-y-center gap-small size-full-0 auto-y", LayoutOrder = 3 },
		{
			Buy = React.createElement(Button, {
				text = if isOwned then localization.owned else localization.buy,
				variant = if isOwned then ButtonVariant.Standard else ButtonVariant.Emphasis,
				size = InputSize.Medium,
				fillBehavior = FillBehavior.Fill,
				isDisabled = isOwned or isBuyDisabled or props.isActionDisabled == true,
				onActivated = props.onBuyActivated,
				LayoutOrder = 1,
			}),

			Try = if props.showTry and not isOwned
				then React.createElement(Button, {
					text = localization.try,
					variant = ButtonVariant.Standard,
					size = InputSize.Medium,
					fillBehavior = FillBehavior.Fill,
					onActivated = props.onTryActivated or function() end,
					isLoading = props.isActionLoading,
					isDisabled = props.isActionDisabled == true and props.isActionLoading ~= true,
					LayoutOrder = 2,
				})
				else nil,

			Overflow = overflow,
		}
	)

	local buyBar = React.createElement(View, {
		tag = "col gap-medium size-full-0 auto-y padding-x-large padding-y-medium",
		LayoutOrder = if isCompact then 3 else 2,
	}, {
		TopDivider = React.createElement(Divider, { LayoutOrder = 1 }),
		TotalRow = totalRow,
		ActionRow = actionRow,
	})

	local body

	if isCompact then
		local preview = React.createElement(
			View,
			{
				tag = "col align-x-center size-full-0 auto-y padding-x-xlarge padding-bottom-medium padding-top-large",
				LayoutOrder = 1,
			},
			{
				Thumbnail = React.createElement(Image, {
					tag = "radius-medium",
					Size = UDim2.fromOffset(180, 180),
					Image = props.thumbnail,
					ScaleType = Enum.ScaleType.Fit,
				}),
			}
		)

		local info = React.createElement(
			View,
			{ tag = "col fill gap-large size-full-0 padding-x-xlarge padding-bottom-large", LayoutOrder = 2 },
			{
				TitleBlock = titleBlock,
				Description = description2,
				DetailsList = detailsList,
			}
		)

		body = React.createElement(
			View,
			{ tag = "col fill size-full-0", LayoutOrder = 2 },
			{
				Preview = preview,
				Info = info,
				BuyBar = buyBar,
			}
		)
	else
		local leftPane = React.createElement(
			View,
			{ tag = "col fill gap-large size-full padding-x-xlarge padding-y-large", LayoutOrder = 1 },
			{
				TitleBlock = titleBlock,
				Description = description2,
				DetailsList = detailsList,
			}
		)

		local rightPane = React.createElement(View, {
			tag = "col",
			Size = UDim2.new(0, 236, 1, 0),
			LayoutOrder = 2,
		}, {
			Preview = React.createElement(
				View,
				{ tag = "fill size-full-0 padding-large", LayoutOrder = 1 },
				{
					Thumbnail = React.createElement(Image, {
						tag = "size-full radius-medium",
						Image = props.thumbnail,
						ScaleType = Enum.ScaleType.Fit,
					}),
				}
			),
			BuyBar = buyBar,
		})

		body = React.createElement(
			View,
			{ tag = "row align-y-top fill size-full-0", LayoutOrder = 2 },
			{
				LeftPane = leftPane,
				RightPane = rightPane,
			}
		)
	end

	return React.createElement(View, {
		tag = "col size-full",
		testId = "ItemDetailsView",
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
	}, {
		TopBarRow = React.createElement(
			View,
			{ tag = "row align-y-center size-full-0 auto-y padding-x-medium padding-top-medium", LayoutOrder = 1 },
			{
				BackButton = React.createElement(IconButton, {
					icon = IconName.ChevronLargeLeft,
					isCircular = true,
					size = InputSize.Medium,
					variant = ButtonVariant.Utility,
					onActivated = props.onClose,
					LayoutOrder = 1,
					testId = "ItemDetailsView_BackButton",
				}),
			}
		),
		Body = body,
	})
end

return ItemDetailsView