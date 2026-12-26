local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local Telemetry = require(parent.AppChat.Telemetry)
local DefaultTelemetryEvents = require(parent.AppChat.DefaultTelemetryEvents)

return {
	SuggestedUsersRendered = Telemetry.new({
		name = "chatLandingSuggestedUsersRendered",
		description = "The suggested users section showed at least one real row. Once per chat landing mount, with the row count per source.",
		lastUpdated = { 2026, 12, 8 },
		backendsList = {
			DefaultTelemetryEvents.namedCounterConfigurationAndFormat(
				"AppChat.ChatLanding.SuggestedUsers.Rendered",
				function(p)
					return {
						hasFriendRequests = p.friendRequestCount > 0,
						hasInServerUsers = p.inServerCount > 0,
					}
				end
			),
			DefaultTelemetryEvents.eventIngestWithFormatFunction(function(p)
				return {
					friendRequestCount = p.friendRequestCount,
					inServerCount = p.inServerCount,
				}
			end),
		},
	}),
}