local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent

local LoggingProtocol = require(parent.LoggingProtocol)
local Telemetry = require(parent.SocialLuaAnalytics).Telemetry

return Telemetry.createEmitter({
	telemetryImpl = LoggingProtocol.default,
	defaultTelemetryConfig = {
		throttlingThousandths = game:DefineFastInt("AppChatNetworkingTelemetryThrottlingThousandths", 800),
		links = "",
	},
	getSharedInfo = function()
		return {}
	end,
})