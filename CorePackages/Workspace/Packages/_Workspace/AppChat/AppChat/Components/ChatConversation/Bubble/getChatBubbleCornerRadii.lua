local ChatBubbleEnum = require(script.Parent.ChatBubbleEnum)
local MessageGroupShape = require(script.Parent.Parent.Grouping.MessageGroupShape)
local getGroupCornerRadii = require(script.Parent.Parent.Grouping.getGroupCornerRadii)

local positions = {
	[ChatBubbleEnum.BUBBLE_VARIANTS.SINGLE] = MessageGroupShape.Position.Only,
	[ChatBubbleEnum.BUBBLE_VARIANTS.TOP] = MessageGroupShape.Position.First,
	[ChatBubbleEnum.BUBBLE_VARIANTS.MIDDLE] = MessageGroupShape.Position.Middle,
	[ChatBubbleEnum.BUBBLE_VARIANTS.BOTTOM] = MessageGroupShape.Position.Last,
}

local function getChatBubbleCornerRadii(key, flag: boolean, p: number)
	return getGroupCornerRadii({
		direction = if flag then MessageGroupShape.Direction.Incoming else MessageGroupShape.Direction.Outgoing,
		position = positions[key],
	}, p)
end

return getChatBubbleCornerRadii