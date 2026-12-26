local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local ItemCardIcon = require(script.Parent.ItemCardIcon)

local function ItemCardBadge(props)
	local tokens = useTokens()

	local children = {
		ItemCardBadgeCornerRadius = React.createElement("UICorner", {
			CornerRadius = UDim.new(0.5, 0),
		}),
		Border = if props.displayBorder
			then React.createElement("UIStroke", {
				Color = tokens.Color.Stroke.Default.Color3,
				Transparency = tokens.Color.Stroke.Default.Transparency,
				Thickness = tokens.Stroke.Thick,
			})
			else nil,

		ItemCardBadgeLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, tokens.Gap.XSmall),
		}),
		ItemCardBadgePadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, tokens.Padding.Small),
			PaddingRight = UDim.new(0, tokens.Padding.Small),
			PaddingTop = UDim.new(0, tokens.Padding.Small),
			PaddingBottom = UDim.new(0, tokens.Padding.Small),
		}),
	}

	for layoutOrder, v in props.content do
		if v.type == "text" then
			if v.text ~= "" then
				children[v.text .. tostring(layoutOrder)] = React.createElement(Text, {
					textStyle = tokens.Color.Content.Emphasis,
					fontStyle = tokens.Typography.TitleSmall,
					LayoutOrder = layoutOrder,
					Text = v.text,
					TextXAlignment = Enum.TextXAlignment.Left,
					Size = UDim2.fromScale(0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
			end
		else
			children[v.icon .. tostring(layoutOrder)] = React.createElement(ItemCardIcon, {
				icon = v.icon,
				LayoutOrder = layoutOrder,
			})
		end
	end

	return React.createElement("Frame", {
		BackgroundColor3 = tokens.Color.OverMedia.OverMedia_100.Color3,
		BackgroundTransparency = tokens.Color.OverMedia.OverMedia_100.Transparency,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
	}, children)
end
return ItemCardBadge