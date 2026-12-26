local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Sizing = require(script.Parent.Parent.Parent.Sizing)

local function DiscussionItemFrame(props)
	local frameTag = Sizing.useSizing().discussion.frameTag
	return React.createElement(Foundation.View, { tag = frameTag }, props.children)
end

return DiscussionItemFrame