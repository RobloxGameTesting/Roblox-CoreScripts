local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")

local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local useTextSizeOffset = Foundation.Hooks.useTextSizeOffset

local FFlagAXItemCardComponentsMemo = require(parent.AvatarExperienceFlags).FFlagAXItemCardComponentsMemo
local FFlagAXItemCardTitleMaxLines = require(parent.AvatarExperienceFlags).FFlagAXItemCardTitleMaxLines

local function ItemCardTitle(props)
	local tokens = useTokens()

	local v
	local maxLines
	local maxLines2

	if FFlagAXItemCardTitleMaxLines then
		local textSizeOffset = useTextSizeOffset()
		local v2 = if props.titleTextSize then props.titleTextSize else tokens.Typography.TitleMedium
		v = v2
		maxLines = props.maxLines
		if maxLines then
			local product = ((v2.FontSize or 0) + textSizeOffset) * (v2.LineHeight or 1)
			maxLines2 = React.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(math.huge, math.ceil(product * maxLines)),
			})
		end
	end

	local children = if FFlagAXItemCardTitleMaxLines then { MaxLines = maxLines2 } else nil

	return React.createElement(Text, {
		textStyle = tokens.Color.Content.Emphasis,
		fontStyle = if FFlagAXItemCardTitleMaxLines and props.maxLines then v
			elseif props.titleTextSize then props.titleTextSize
			else tokens.Typography.TitleMedium,
		LayoutOrder = props.LayoutOrder,
		Text = props.title,
		TextXAlignment = if props.TextXAlignment then props.TextXAlignment else Enum.TextXAlignment.Left,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = if maxLines then true else nil,
		TextTruncate = Enum.TextTruncate.SplitWord,
	}, children)
end
return if FFlagAXItemCardComponentsMemo then React.memo(ItemCardTitle) else ItemCardTitle