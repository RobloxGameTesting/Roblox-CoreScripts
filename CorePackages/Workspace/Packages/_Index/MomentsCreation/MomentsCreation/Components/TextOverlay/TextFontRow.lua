local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local Constants = require(MomentsCreation.Constants)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local useTextFontRowState = require(MomentsCreation.Components.TextOverlay.useTextFontRowState)
local FFlagMomentsTextOverlayColorPickerIcon = require(MomentsCreation.Flags.FFlagMomentsTextOverlayColorPickerIcon)

local list = {
	{ font = Enum.Font.BuilderSansMedium, label = "Builder" },
	{ font = Enum.Font.SourceSans, label = "Source Sans" },
	{ font = Enum.Font.LuckiestGuy, label = "Luckiest Guy" },
	{ font = Enum.Font.Bangers, label = "Bangers" },
	{ font = Enum.Font.PermanentMarker, label = "Permanent Marker" },
	{ font = Enum.Font.Creepster, label = "Creepster" },
	{ font = Enum.Font.Arcade, label = "Arcade" },
	{ font = Enum.Font.SciFi, label = "Sci-Fi" },
	{ font = Enum.Font.IndieFlower, label = "Indie Flower" },
	{ font = Enum.Font.GrenzeGotisch, label = "Grenze Gotisch" },
	{ font = Enum.Font.SpecialElite, label = "Special Elite" },
}

local v = { Color3 = Color3.fromRGB(32, 34, 39), Transparency = 0 }

local function TextFontRow(props)
	local tokens = useTokens()
	local textFontRowState = useTextFontRowState(props.controller)

	local children = {}
	for layoutOrder, item in list do
		local flag = textFontRowState.font == item.font
		children["Chip" .. layoutOrder] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			tag = "row align-x-center align-y-center size-0-800 auto-x radius-circle clip",
			padding = {
				left = UDim.new(0, tokens.Padding.Medium),
				right = UDim.new(0, tokens.Padding.Medium),

				top = if FFlagMomentsTextOverlayColorPickerIcon and item.font == Enum.Font.LuckiestGuy
					then UDim.new(0, tokens.Size.Size_100)
					else nil,
			},

			backgroundStyle = if flag then tokens.Inverse.Surface.Surface_0 else tokens.Color.ActionStandard.Background,
			onActivated = function()
				textFontRowState.onChipActivated(item.font, layoutOrder)
			end,
		}, {
			Label = React.createElement(Text, {
				Text = item.label,
				tag = "shrink auto-x text-label-medium text-truncate-end",
				fontStyle = { Font = item.font },
				textStyle = if flag then v else tokens.Color.ActionStandard.Foreground,
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, Constants.TextOverlay.PickerRowHeight),
	}, {
		Scroll = React.createElement(Foundation.ScrollView, {
			Size = UDim2.new(1, 0, 1, 0),
			scrollingFrameRef = textFontRowState.scrollingFrameRef,
			onCanvasPositionChanged = textFontRowState.onScrollViewportChanged,
			onAbsoluteCanvasSizeChanged = textFontRowState.onScrollViewportChanged,
			onAbsoluteWindowSizeChanged = textFontRowState.onScrollViewportChanged,
			scroll = {
				scrollBarVisibility = Foundation.Enums.Visibility.None,
				ScrollingDirection = Enum.ScrollingDirection.X,
				AutomaticCanvasSize = Enum.AutomaticSize.X,
			},
		}, {
			Row = React.createElement(
				View,
				{ tag = "row align-y-center gap-medium size-0-full auto-x padding-x-large" },
				children
			),
		}),

		LeftChevron = if textFontRowState.showLeftChevron
			then React.createElement(
				View,
				{ ZIndex = 2, tag = "position-center-left anchor-center-left auto-xy" },
				{
					Icon = React.createElement(IconButton, {
						icon = BuilderIcons.Icon.ChevronSmallLeft,
						onActivated = textFontRowState.onLeftChevronActivated,
						size = Foundation.Enums.InputSize.Medium,
					}),
				}
			)
			else nil,

		RightChevron = if textFontRowState.showRightChevron
			then React.createElement(
				View,
				{ ZIndex = 2, tag = "position-center-right anchor-center-right auto-xy" },
				{
					Icon = React.createElement(IconButton, {
						icon = BuilderIcons.Icon.ChevronSmallRight,
						onActivated = textFontRowState.onRightChevronActivated,
						size = Foundation.Enums.InputSize.Medium,
					}),
				}
			)
			else nil,
	})
end

return TextFontRow