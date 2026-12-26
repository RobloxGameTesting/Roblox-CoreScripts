local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useDesignTokens = require(parent.Style).useDesignTokens

local function InfoCarouselCell(props)
	local designTokens = useDesignTokens()
	local padding = props.padding or designTokens.Size.Size_100
	local iconSize = props.iconSize or 18

	local font = designTokens.Typography.BodyLarge.Font

	local fontSize_350 = designTokens.FontSize.FontSize_350
	local default = designTokens.Color.Content.Default
	local titleLargeFont = designTokens.Typography.TitleLarge.Font
	local fontSize = designTokens.Typography.TitleLarge.FontSize
	local emphasis = designTokens.Color.Content.Emphasis

	local bodyText = React.createElement("TextLabel", {
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = props.bodyText,
		FontFace = normalizeFontFace(titleLargeFont),
		TextSize = fontSize,
		TextColor3 = emphasis.Color3,
		TextTransparency = emphasis.Transparency,
		BackgroundTransparency = 1,
		TextYAlignment = Enum.TextYAlignment.Center,
	})

	return React.createElement("TextButton", {
		AutomaticSize = Enum.AutomaticSize.XY,
		TextTransparency = 1,
		Text = "",
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		[React.Event.Activated] = props.onActivated,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, padding),
		}),
		Header = React.createElement("TextLabel", {
			LayoutOrder = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			Text = props.headerText,
			FontFace = normalizeFontFace(font),
			TextSize = fontSize_350,
			TextColor3 = default.Color3,
			TextTransparency = default.Transparency,
			BackgroundTransparency = 1,
			TextYAlignment = Enum.TextYAlignment.Center,
		}),
		Body = if props.icon
			then React.createElement("Frame", {
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				BodyLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, designTokens.Size.Size_100),
				}),
				Icon = React.createElement(ImageSetLabel, {
					LayoutOrder = 1,
					Size = UDim2.fromOffset(iconSize, iconSize),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Image = props.icon,
					ImageColor3 = emphasis.Color3,
					ImageTransparency = emphasis.Transparency,
				}),
				BodyText = bodyText,
			})
			else bodyText,
	})
end

return InfoCarouselCell