local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local Types = require(ChatUIPrimitives.Types)

local function BubbleEntry(_)
	return nil
end

return React.memo(BubbleEntry)