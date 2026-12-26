local RealtimeDelivery = script:FindFirstAncestor("RealtimeDelivery")
local parent = RealtimeDelivery.Parent
local React = require(parent.React)

local RealtimeContext = require(script.Parent.RealtimeContext)

local function RealtimeProvider(props)
	return React.createElement(RealtimeContext.Provider, { value = props.realtime }, props.children)
end

return RealtimeProvider