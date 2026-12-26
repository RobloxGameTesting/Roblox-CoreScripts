local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local VerifiedBadges = require(parent.VerifiedBadges)
local FFlagAXItemCardComponentsMemo = require(parent.AvatarExperienceFlags).FFlagAXItemCardComponentsMemo

local function ItemCardCreatorName(props)
	local tokens = useTokens()
	return React.createElement(Text, {
		textStyle = tokens.Color.Content.Default,
		fontStyle = tokens.Typography.BodyMedium,
		LayoutOrder = props.LayoutOrder,
		Text = if props.hasVerifiedBadge then `{props.name}{VerifiedBadges.emoji.verified}` else props.name,
		TextXAlignment = if props.TextXAlignment then props.TextXAlignment else Enum.TextXAlignment.Left,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextTruncate = Enum.TextTruncate.SplitWord,
	})
end
return if FFlagAXItemCardComponentsMemo then React.memo(ItemCardCreatorName) else ItemCardCreatorName