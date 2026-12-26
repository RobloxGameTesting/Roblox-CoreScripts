local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize
local Image = Foundation.Image
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local Corner = require(AvatarWorkshop.Enums.Corner)
local FFlagAvatarWorkshopCompatibilityWarnings = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopCompatibilityWarnings)
local FFlagAXAvatarWorkshopOutfitBackgrounds = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopOutfitBackgrounds)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local TileShape = require(AvatarWorkshop.Constants.TileShape)

local result = utf8.char(57344)

local SQUARE_ASPECT = TileShape.SQUARE_ASPECT

local TALL_ASPECT = TileShape.TALL_ASPECT

local byCorner = {
	[Corner.TopLeft] = "position-top-left anchor-top-left",
	[Corner.TopRight] = "position-top-right anchor-top-right",
	[Corner.BottomLeft] = "position-bottom-left anchor-bottom-left",
	[Corner.BottomRight] = "position-bottom-right anchor-bottom-right",
}

local function ItemCard(props)
	local localization = useLocalization({ detailsText = "Feature.Avatar.Label.DetailsButton" })

	local text
	if props.username and props.hasVerifiedBadge then
		text = `{props.username}{result}`
	else
		text = props.username
	end

	local aspectRatio
	if props.tileShape == "Tall" then
		aspectRatio = TALL_ASPECT
	elseif props.vertical then
		aspectRatio = 0.8
	else
		aspectRatio = SQUARE_ASPECT
	end

	local hasTitle = props.title ~= nil or text ~= nil or props.price ~= nil

	local cornerIcons = props.cornerIcons

	local children
	if cornerIcons then
		children = {}
		for _, cornerIcon in cornerIcons do
			children[cornerIcon.corner] = React.createElement(
				Foundation.View,
				{
					tag = if FFlagAvatarWorkshopCompatibilityWarnings
						then `auto-xy padding-xsmall {byCorner[cornerIcon.corner]}`
						else `auto-xy padding-xsmall radius-circle bg-over-media-200 {byCorner[cornerIcon.corner]}`,
					testId = cornerIcon.testId,
				},
				{
					Icon = React.createElement(Foundation.Icon, {
						tag = FFlagAvatarWorkshopCompatibilityWarnings and "content-emphasis" or nil,
						name = cornerIcon.name,
						variant = cornerIcon.variant or IconVariant.Regular,
						size = IconSize.XSmall,
					}),
				}
			)
		end
	end

	return React.createElement(Foundation.View, {
		tag = "size-full",
		LayoutOrder = props.LayoutOrder,
	}, {
		Card = React.createElement(Foundation.View, {
			tag = "col gap-small size-full-0 auto-y",
			onActivated = props.onActivated,
			stateLayer = { affordance = StateLayerAffordance.None },
		}, {
			Thumbnail = React.createElement(
				Image,
				{
					tag = {
						["radius-medium clip bg-shift-200"] = true,
						["stroke-system-contrast"] = props.isSelected,
					},
					aspectRatio = {
						AspectRatio = aspectRatio,
						AspectType = Enum.AspectType.FitWithinMaxSize,
						DominantAxis = Enum.DominantAxis.Width,
					},
					Size = UDim2.new(1, 0, 0, TileShape.MAX_THUMBNAIL_HEIGHT),
					ScaleType = Enum.ScaleType.Crop,
					LayoutOrder = 1,
					Image = if FFlagAXAvatarWorkshopOutfitBackgrounds and props.backgroundImage
						then props.backgroundImage
						else props.image,
					testId = FFlagAXAvatarWorkshopOutfitBackgrounds
						and props.backgroundImage
						and "--avatar-workshop-itemcard-background"
						or nil,
				},
				{
					Foreground = if FFlagAXAvatarWorkshopOutfitBackgrounds and props.backgroundImage
						then React.createElement(Image, {
							tag = "size-full",
							ScaleType = Enum.ScaleType.Crop,
							Image = props.image,
							ZIndex = 0,
						})
						else nil,

					DetailsOverlay = if props.showDetails
						then React.createElement(
							Foundation.View,
							{ tag = "size-full padding-xxsmall" },
							{
								DetailsButton = React.createElement(Foundation.Button, {
									AnchorPoint = Vector2.new(0.5, 1),
									Position = UDim2.fromScale(0.5, 1),
									fillBehavior = FillBehavior.Fill,
									size = InputSize.XSmall,
									text = localization.detailsText,

									variant = ButtonVariant.OverMedia,
									onActivated = props.onDetailsActivated or function() end,
								}),
							}
						)
						else nil,
				}
			),

			Content = if hasTitle
				then React.createElement(
					Foundation.View,
					{ tag = "col gap-xsmall size-full-0 auto-y", LayoutOrder = 2 },
					{
						Title = if props.title ~= nil
							then React.createElement(Foundation.Text, {
								tag = "size-full-0 auto-y text-title-small text-align-x-left text-truncate-end content-emphasis",
								Text = props.title,
								LayoutOrder = 1,
							})
							else nil,

						Username = if text ~= nil
							then React.createElement(Foundation.Text, {
								tag = "size-full-0 auto-y text-body-medium text-align-x-left text-truncate-end",
								Text = text,
								LayoutOrder = 2,
							})
							else nil,

						Price = if props.price ~= nil
							then React.createElement(
								Foundation.View,
								{ tag = "row align-y-center gap-xxsmall size-full-0 auto-y", LayoutOrder = 3 },
								{
									Icon = React.createElement(Foundation.Icon, {
										tag = "content-emphasis",
										name = "robux",
										size = IconSize.Small,
										LayoutOrder = 1,
									}),
									Amount = React.createElement(Foundation.Text, {
										tag = "auto-xy padding-x-xsmall text-body-medium text-align-x-left content-emphasis",
										Text = tostring(props.price),
										LayoutOrder = 2,
									}),
								}
							)
							else nil,
					}
				)
				else nil,
		}),

		CornerIcons = if cornerIcons and #cornerIcons > 0
			then React.createElement(
				Foundation.View,
				{ tag = "size-full padding-xsmall", ZIndex = 2 },
				children
			)
			else nil,
	})
end

return ItemCard