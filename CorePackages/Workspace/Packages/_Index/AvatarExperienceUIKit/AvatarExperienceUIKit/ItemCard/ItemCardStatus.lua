local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local function ItemCardStatus(props)
	local tokens = useTokens()
	return React.createElement(Text, {
		textStyle = tokens.Inverse.Content.Emphasis,
		fontStyle = tokens.Typography.LabelSmall,
		LayoutOrder = props.LayoutOrder,
		Text = props.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromScale(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		backgroundStyle = tokens.Color.System.Contrast,
		padding = tokens.Padding.Small,
		cornerRadius = UDim.new(0.5, 0),
	})
end

return ItemCardStatus