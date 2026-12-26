local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useTokens = Foundation.Hooks.useTokens

local function AltTextCard(props)
	local tokens = useTokens()

	return React.createElement(Foundation.Text, {
		AutomaticSize = Enum.AutomaticSize.XY,
		fontStyle = {
			Font = tokens.Typography.BodyMedium.Font,
			FontSize = tokens.Typography.BodyMedium.FontSize,
		},
		padding = {
			bottom = UDim.new(0, tokens.Padding.Medium),
			left = UDim.new(0, tokens.Padding.Medium),
			right = UDim.new(0, tokens.Padding.Medium),
			top = UDim.new(0, tokens.Padding.Medium),
		},
		Text = props.altText,
		textStyle = {
			Color3 = tokens.Color.Content.Muted.Color3,
			Transparency = tokens.Color.Content.Muted.Transparency,
		},
		TextWrapped = true,
	})
end

return AltTextCard