local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)

local createTelemetryEmitter = require(script.Parent.createTelemetryEmitter)

local function useTelemetry(p)
	local context = React.useContext(p)
	return createTelemetryEmitter(context)
end

return useTelemetry