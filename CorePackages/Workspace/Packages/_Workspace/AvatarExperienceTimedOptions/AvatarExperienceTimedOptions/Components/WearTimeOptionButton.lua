local AvatarExperienceTimedOptions = script:FindFirstAncestor("AvatarExperienceTimedOptions")
local parent = AvatarExperienceTimedOptions.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local React = require(parent.React)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local Enums = Foundation.Enums

local FFlagAXDurables2Option = AvatarExperienceFlags.FFlagAXDurables2Option

local forwardRef = React.forwardRef(function(props, _)
	local tokens = useTokens()

	local localization = useLocalization({
		infinite = "Feature.Durables.ItemDetails.WearTimeOptions.Button.Infinite",
		xDay = { "Feature.Durables.ItemDetails.WearTimeOptions.Button.XDay", num = props.option.days },
		xDays = { "Feature.Durables.ItemDetails.WearTimeOptions.Button.XDays", num = props.option.days },
		buy = FFlagAXDurables2Option and "Feature.Catalog.Action.Buy" or nil,
		rent = FFlagAXDurables2Option and "Feature.Catalog.Action.Rent" or nil,
	})

	local text
	if props.option.days == 0 then
		text = if FFlagAXDurables2Option then localization.buy else localization.infinite
	elseif props.option.days == 1 then
		text = if FFlagAXDurables2Option then localization.rent else localization.xDay
	elseif FFlagAXDurables2Option then
		text = localization.rent
	else
		text = localization.xDays
	end

	return React.createElement(Foundation.View, {
		tag = {
			["row align-y-center gap-small padding-medium radius-medium stroke-standard"] = true,
			["align-x-center"] = if FFlagAXDurables2Option then props.isFullWidth else nil,
			["stroke-thick"] = props.option.selected,
			["stroke-system-contrast"] = props.option.selected,
			["stroke-emphasis"] = not props.option.selected,
		},
		onActivated = props.onActivated,
		AutomaticSize =
			if FFlagAXDurables2Option and props.isFullWidth then Enum.AutomaticSize.None else Enum.AutomaticSize.X,
		Size = if FFlagAXDurables2Option and props.isFullWidth
			then UDim2.new(1, 0, 0, tokens.Size.Size_800)
			else UDim2.new(0, 0, 0, tokens.Size.Size_1000),
		stateLayer = { affordance = Enums.StateLayerAffordance.None },
		selection = { Selectable = true },
	}, {
		DaysLabel = React.createElement(Text, {
			tag = "auto-xy text-title-small content-emphasis",
			Text = text,
			RichText = if FFlagAXDurables2Option then true else nil,
			LayoutOrder = 1,
			selection = { Selectable = false },
		}),
		PriceTag = React.createElement(
			Foundation.View,
			{
				tag = FFlagAXDurables2Option and "row align-y-center gap-xxsmall auto-xy"
					or "row align-y-center gap-xsmall auto-xy",
				LayoutOrder = 2,
			},
			{
				RobuxIcon = React.createElement(Foundation.Icon, {
					name = Enums.IconName.Robux,
					variant = Enums.IconVariant.Filled,
					size = Enums.IconSize.XSmall,
					LayoutOrder = 1,
				}),
				PriceLabel = React.createElement(Text, {
					tag = "auto-xy text-body-small",
					Text = if FFlagAXDurables2Option and props.option.selected and props.option.priceInRobuxDiscountedByOffers
						then tostring(props.option.priceInRobuxDiscountedByOffers)
						else tostring(props.option.price),
					LayoutOrder = 2,
					selection = { Selectable = false },
				}),
			}
		),
		OriginalPriceTag = if FFlagAXDurables2Option and (props.option.discountInformation or props.option.priceInRobuxDiscountedByOffers and props.option.selected and props.option.priceInRobuxDiscountedByOffers < props.option.price)
			then React.createElement(
				Foundation.View,
				{ tag = "auto-xy", LayoutOrder = 3 },
				{
					PriceContent = React.createElement(
						Foundation.View,
						{ tag = "row align-y-center gap-xxsmall auto-xy" },
						{
							RobuxIcon = React.createElement(Foundation.Icon, {
								name = Enums.IconName.Robux,
								variant = Enums.IconVariant.Filled,
								size = Enums.IconSize.XSmall,
								style = tokens.Color.Content.Muted,
								LayoutOrder = 1,
							}),
							PriceLabel = React.createElement(Text, {
								tag = "auto-xy text-body-small content-muted",
								Text = if props.option.discountInformation
									then tostring(props.option.discountInformation.originalPrice)
									else tostring(props.option.price),
								LayoutOrder = 2,
								selection = { Selectable = false },
							}),
						}
					),
					Strikethrough = React.createElement(Foundation.View, {
						tag = "position-center-center anchor-center-center bg-system-neutral",
						Size = UDim2.new(1, 0, 0, 1),
					}),
				}
			)
			else nil,
	})
end)

return forwardRef