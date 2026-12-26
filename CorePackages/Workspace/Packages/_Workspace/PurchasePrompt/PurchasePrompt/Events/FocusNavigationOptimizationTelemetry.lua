local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local LoggingProtocol = require(parent.LoggingProtocol)

return {
	RerenderTimingStat = {
		eventName = "PurchasePromptAppRerenderTiming",
		backends = { "RobloxTelemetryStat" },
		lastUpdated = { 2025, 8, 4 },
		throttlingPercentage = 1000,
		description = "Stat for tracking re-render timing in PurchasePromptApp to detect performance issues",
		links = "https://roblox.atlassian.net/browse/APPEXP-2951",
	},
}