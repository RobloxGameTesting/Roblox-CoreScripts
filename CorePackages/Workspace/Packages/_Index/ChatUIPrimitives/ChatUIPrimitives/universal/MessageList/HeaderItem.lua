local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)

local Sizing = require(script.Parent.Parent.Sizing)
local groupMessages = require(script.Parent.groupMessages)

local context = React.createContext(nil)

local function HeaderItem(_)
	local header = React.useContext(context)
	local sizing = Sizing.useSizing()
	local tag = Foundation.Hooks.useDefaultTags(sizing.row.tag, "size-full-0 auto-y")
	return React.createElement(Foundation.View, {
		tag = tag,
		testId = "message-list-header",
	}, { Header = header })
end

return {
	Context = context,
	Component = HeaderItem,
}