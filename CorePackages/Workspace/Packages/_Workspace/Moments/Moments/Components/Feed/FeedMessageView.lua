local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local FFlagMomentsParentTimeLimit = MomentsCommon.Flags.FFlagMomentsParentTimeLimit

local Button = Foundation.Button
local Icon = Foundation.Icon
local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize

local useFormFactor = MomentsCommon.Hooks.useFormFactor
local useTokens = Foundation.Hooks.useTokens
local FormFactor = MomentsCommon.Enums.FormFactor

local function renderGraphic(props, emphasis)
	if props.pictogram ~= nil then
		local asset = FoundationCloudAssets.Assets[props.pictogram]
		return React.createElement(Image, {
			LayoutOrder = 1,

			Image = asset.assetId,
			aspectRatio = asset.size.X / asset.size.Y,
			imageStyle = emphasis,
			tag = "size-full-0",
			Size = UDim2.new(1, 0, 0, 199),
			testId = "--moments-feed-message--pictogram",
		})
	end

	local iconName = props.iconName
	if iconName == nil then
		return nil
	end

	local glyph = React.createElement(Icon, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		name = iconName,
		size = props.iconSize or IconSize.Large,
		style = emphasis,
		testId = "--moments-feed-message--icon",
		ZIndex = 2,
	})

	local frameRadiusTag = FFlagMomentsParentTimeLimit and props.frameRadiusTag or "radius-large"

	return React.createElement(View, {
		LayoutOrder = 1,
		tag = "size-full-0",
		Size = UDim2.new(1, 0, 0, if props.tilted then 180 else 140),
	}, {
		Cluster = if props.tilted
			then React.createElement(View, {
				tag = "position-center-center anchor-center-center",
				Size = UDim2.fromOffset(94, 94),
			}, {
				TiltFrame = React.createElement(View, {
					tag = `position-center-center anchor-center-center stroke-standard stroke-default {frameRadiusTag}`,
					Size = UDim2.fromOffset(115, 115),
					Rotation = -15,
					testId = "--moments-feed-message--tilt-frame",
					ZIndex = 1,
				}),
				Glyph = glyph,
			})
			else glyph,
	})
end

local function FeedMessageView(props)
	local tokens = useTokens()
	local isWide = useFormFactor() == FormFactor.Wide
	local primaryAction = props.primaryAction

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col align-x-center gap-xxlarge size-full-0 auto-y",
		sizeConstraint = {
			MaxSize = if isWide then Vector2.new(420, math.huge) else nil,
		},
		testId = props.testId or "--moments-feed-message",
	}, {
		TextBlock = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col align-x-center gap-medium size-full-0 auto-y" },
			{
				Graphic = renderGraphic(props, tokens.Color.Content.Emphasis),
				Title = React.createElement(Text, {
					LayoutOrder = 2,
					Text = props.title,
					tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-center content-emphasis",
				}),
				Description = React.createElement(Text, {
					LayoutOrder = 3,
					Text = props.description,
					tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
				}),
			}
		),
		ButtonGroup = if primaryAction ~= nil
			then React.createElement(
				View,
				{ LayoutOrder = 2, tag = "row align-x-center gap-small auto-xy" },
				{
					Primary = React.createElement(Button, {
						LayoutOrder = 1,
						onActivated = primaryAction.onActivated,
						size = InputSize.Medium,
						text = primaryAction.text,
						testId = primaryAction.testId or "--moments-feed-message--primary",
						variant = ButtonVariant.Emphasis,
					}),
				}
			)
			else nil,
	})
end

return FeedMessageView