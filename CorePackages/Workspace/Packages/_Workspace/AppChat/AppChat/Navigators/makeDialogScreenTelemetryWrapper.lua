local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ChatDialogTelemetryLayer = require(AppChat.Telemetry.Layers.ChatDialogTelemetryLayer)
local React = require(parent.React)

local function makeDialogScreenTelemetryWrapper(props)
	local function fn(props2)
		local param = if props2.navigation then props2.navigation.getParam("conversationId") else nil

		local value = React.useMemo(function()
			return { conversationId = param }
		end, { param })
		return React.createElement(
			ChatDialogTelemetryLayer.Provider,
			{ value = value },
			React.createElement(props, props2)
		)
	end

	return fn
end

return makeDialogScreenTelemetryWrapper