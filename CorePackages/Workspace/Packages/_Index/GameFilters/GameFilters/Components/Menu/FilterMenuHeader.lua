local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local Foundation = require(parent.Foundation)
local IconButton = Foundation.IconButton
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local FFlagLuaAppChartsFilterOptionTextTag = require(parent.SharedFlags).FFlagLuaAppChartsFilterOptionTextTag

local function FilterMenuHeader(props)
	local tokens = useTokens()
	local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional

	local headingSmall = tokens.Typography.HeadingSmall
	local emphasis = tokens.Color.Content.Emphasis

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = if FFlagLuaAppChartsFilterOptionTextTag then nil else UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.LayoutOrder,
		[React.Change.AbsoluteSize] = function(guiObject)
			props.onHeightChanged(guiObject.AbsoluteSize.Y)
		end,
	}, {
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tokens.Padding.Medium),
			PaddingBottom = UDim.new(0, tokens.Padding.Medium),
			PaddingLeft = UDim.new(0, tokens.Padding.XXLarge),
			PaddingRight = UDim.new(0, tokens.Padding.XXLarge),
		}),
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Title = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			LayoutOrder = 1,
			Text = props.title,
			FontFace = normalizeFontFace(headingSmall.Font),
			TextSize = headingSmall.FontSize,
			TextColor3 = emphasis.Color3,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = true,
		}),
		CloseButton = if isDirectional
			then nil
			else React.createElement(IconButton, {
				LayoutOrder = 2,
				icon = "icons/navigation/close",
				size = IconSize.Small,
				onActivated = props.onCloseButtonActivated,
			}),
	})
end

return FilterMenuHeader