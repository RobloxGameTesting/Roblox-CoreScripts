local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Sizing = require(script.Parent.Parent.Parent.Sizing)

local function BubbleItemFrame(props)
	local sizing = Sizing.useSizing()
	local tag = Foundation.Hooks.useDefaultTags(sizing.row.tag, "col size-full-0 auto-y")
	return React.createElement(Foundation.View, { tag = tag }, props.children)
end

return BubbleItemFrame