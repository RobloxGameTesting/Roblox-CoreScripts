local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local ChatBubbleEnum = require(script.Parent.ChatBubbleEnum)
local Foundation = require(parent.Foundation)

local v = { isIncoming = false }

function RepliedToMarker(p)
	local union = Cryo.Dictionary.union(v, p)

	return React.createElement(Foundation.View, {
		tag = "bg-shift-400 self-stretch",
		Size = UDim2.new(0, ChatBubbleEnum.REPLIED_TO_MARKER_WIDTH, 0, 0),
		BorderSizePixel = 0,
		AnchorPoint = if union.isIncoming then Vector2.new(0, 0) else Vector2.new(1, 0),
		LayoutOrder = union.layoutOrder,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
end

return React.memo(RepliedToMarker)