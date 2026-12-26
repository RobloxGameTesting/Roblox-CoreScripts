local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local UIBlox = require(parent.UIBlox)
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Responsive = require(parent.Responsive)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Core = UIBlox.Core
local App = UIBlox.App
local useStyle = Core.Style.useStyle
local useTokens = Foundation.Hooks.useTokens
local FFlagSduiComponentsUseFoundationTokens = require(parent.SharedFlags).FFlagSduiComponentsUseFoundationTokens
local Button = UIBlox.App.Button.Button
local Images = App.ImageSet.Images
local IconButton = App.Button.IconButton
local IconSize = App.ImageSet.Enum.IconSize
local ImageSetLabel = Core.ImageSet.ImageSetLabel
local getIconSize = App.ImageSet.getIconSize

local iconsnavigationclose = Images["icons/navigation/close"]

local function InlinePrompt(props)
	local tokens = if FFlagSduiComponentsUseFoundationTokens then useTokens() else useStyle().Tokens

	local iconSize = if props.onDismiss then getIconSize(IconSize.Small) else 0
	local v = if props.iconImage then 36 else 0
	local sum = v + iconSize

	local ref = React.useRef(nil)
	local breakpointXOrSmaller = Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)

	local horizontalContent = React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, {
		UILayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment =
				if breakpointXOrSmaller then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Center,
		}),
		Icon = if props.iconImage
			then React.createElement(ImageSetLabel, {
				LayoutOrder = 1,
				Selectable = false,
				Size = UDim2.fromOffset(36, 36),
				Image = props.iconImage,
				ImageColor3 = tokens.Color.Content.Emphasis.Color3,
				ImageTransparency = tokens.Color.Content.Emphasis.Transparency,
				BackgroundTransparency = 1,
			})
			else nil,

		MiddleFrame = React.createElement("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, -sum, 0, 0),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			UILayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
			}),
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 12),
			}),
			Text = React.createElement("Frame", {
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
			}, {
				UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
				TextLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				UIPadding = React.createElement("UIPadding", { PaddingRight = UDim.new(0, 12) }),
				Title = React.createElement("TextLabel", {
					LayoutOrder = 1,
					Text = props.titleMessage,
					BackgroundTransparency = 1,
					TextColor3 = tokens.Color.Content.Emphasis.Color3,
					TextTransparency = tokens.Color.Content.Emphasis.Transparency,
					TextSize = tokens.Typography.CaptionLarge.FontSize,
					FontFace = normalizeFontFace(tokens.Typography.CaptionLarge.Font),
					TextXAlignment = Enum.TextXAlignment.Left,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					TextWrapped = true,
					TextScaled = false,
					LineHeight = tokens.LineHeight.LineHeight_140,
				}),
				Subline = if props.sublineMessage
					then React.createElement("TextLabel", {
						LayoutOrder = 2,
						Text = props.sublineMessage,
						BackgroundTransparency = 1,
						TextColor3 = tokens.Color.Content.Default.Color3,
						TextTransparency = tokens.Color.Content.Default.Transparency,
						TextSize = tokens.Typography.BodySmall.FontSize,
						FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
						TextXAlignment = Enum.TextXAlignment.Left,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						TextWrapped = true,
						TextScaled = false,
						LineHeight = 1,
					})
					else nil,
			}),

			Button = if not breakpointXOrSmaller and props.buttonProps
				then React.createElement(
					Button,
					Cryo.Dictionary.join({
						size = UDim2.new(0, 0, 0, 0),
						automaticSize = Enum.AutomaticSize.XY,
						layoutOrder = 2,
					}, props.buttonProps)
				)
				else nil,
		}),

		DismissButtonFrame = if props.onDismiss
			then React.createElement(IconButton, {
				backgroundTransparency = 1,
				icon = iconsnavigationclose,
				iconSize = IconSize.Small,
				size = UDim2.new(0, IconSize.Small, 0, IconSize.Small),
				onActivated = props.onDismiss,
				layoutOrder = 3,
			})
			else nil,
	})

	return React.createElement("Frame", {
		BackgroundTransparency = props.backgroundTransparency or tokens.Color.Surface.Surface_300.Transparency,
		BackgroundColor3 = props.backgroundColor3 or tokens.Color.Surface.Surface_300.Color3,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		ref = ref,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		ContainerRef = React.createElement(Responsive.ContainerRef.Provider, { value = ref }, {
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 12),
			}),
			UILayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 12),
			}),
			HorizontalContent = horizontalContent,
			Button = if breakpointXOrSmaller and props.buttonProps
				then React.createElement(
					Button,
					Cryo.Dictionary.join({
						size = UDim2.new(1, 0, 0, 0),
						fitContent = false,
						automaticSize = Enum.AutomaticSize.XY,
						layoutOrder = 2,
					}, props.buttonProps)
				)
				else nil,
		}),
	})
end

return InlinePrompt