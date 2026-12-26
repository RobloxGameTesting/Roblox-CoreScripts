local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)

local MessageClockContext = require(script.Parent.Parent.Adornments.MessageClockContext)
local useMessageClock = require(script.Parent.Parent.Adornments.useMessageClock)

local function MessageListClock(props)
	local messageClock = React.useContext(MessageClockContext)
	local enabled = props.enabled and messageClock == nil
	local messageClock2 = useMessageClock({ enabled = enabled })
	return React.createElement(MessageClockContext.Provider, {
		value = if messageClock ~= nil then messageClock elseif enabled then messageClock2 else nil,
	}, props.children)
end

return MessageListClock