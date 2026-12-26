local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local LoggingProtocol = require(parent.LoggingProtocol)

local FIntFeedItemRowDataCounterThrottle = require(script.Parent.FIntFeedItemRowDataCounterThrottle)

return {
	eventName = "feedItemRowDataMissingCounter",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	throttlingPercentage = FIntFeedItemRowDataCounterThrottle,
	lastUpdated = { 24, 5, 29 },
	description = "Count the number of times feed item data is missing when game impression is sent",
}