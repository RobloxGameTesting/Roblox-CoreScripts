local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local function ItemCardAnimationStateIndicator(props)
	local tokens = useTokens()

	local children = {
		TabsLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
			Padding = UDim.new(0, tokens.Gap.XSmall),
		}),
	}

	local text
	for layoutOrder, state in props.states do
		local v = if state.isSelected then tokens.Color.Stroke.Emphasis else tokens.Color.Stroke.Muted
		children[`{layoutOrder}-{state.text}`] = React.createElement("Frame", {
			BorderSizePixel = 0,
			BackgroundColor3 = v.Color3,
			Transparency = v.Transparency,
			Size = UDim2.new(1, 0, 0, tokens.Size.Size_150),
			LayoutOrder = layoutOrder,
		})
		if state.isSelected then
			text = state.text
		end
	end

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ZIndex = props.ZIndex,
	}, {
		ListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 0),
		}),
		Padding = if props.paddingTop or props.paddingBottom or props.paddingLeft or props.paddingRight
			then React.createElement("UIPadding", {
				PaddingTop = props.paddingTop,
				PaddingBottom = props.paddingBottom,
				PaddingLeft = props.paddingLeft,
				PaddingRight = props.paddingRight,
			})
			else nil,

		Tabs = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
		}, children),

		Label = if text
			then React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0),
				Text = text,
				FontFace = normalizeFontFace(tokens.Typography.TitleLarge.Font),
				TextSize = tokens.Typography.TitleLarge.FontSize,
				TextColor3 = tokens.Color.Content.Emphasis.Color3,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true,
				LayoutOrder = 2,
			})
			else nil,
	})
end

return ItemCardAnimationStateIndicator