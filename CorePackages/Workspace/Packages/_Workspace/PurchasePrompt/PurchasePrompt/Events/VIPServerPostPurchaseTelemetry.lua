local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local LoggingProtocol = require(parent.LoggingProtocol)

local throttlingPercentage = game:DefineFastInt("VIPServerPostPurchaseTelemetryThrottleHundredthsPercent", 10000)

return {
	PrivateServerConfigEvent = {
		eventName = "privateServerConfig",
		backends = { LoggingProtocol.TelemetryBackends.EventIngest },
		lastUpdated = { 2026, 11, 6 },
		throttlingPercentage = throttlingPercentage,
		description = "Impressions and clicks on the in-experience private server setup and join screens.",
	},
	VIPServerTeleportFailedCounter = {
		eventName = "VIPServerPostPurchaseTeleportFailedCounter",
		backends = { LoggingProtocol.TelemetryBackends.Counter },
		lastUpdated = { 2026, 11, 6 },
		throttlingPercentage = throttlingPercentage,
		description = "Counter fired when teleporting the buyer into their new private server fails.",
	},
}