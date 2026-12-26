local FriendsCommon = script:FindFirstAncestor("FriendsCommon")
local parent = FriendsCommon.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local LoggingProtocol = require(parent.LoggingProtocol)

local throttlingThousandths = game:DefineFastInt("PresenceImpressionLoggingThrottlePerMyriad", 10000)

local FFlagFriendsSignalMigrationTelemetry = require(parent.SharedFlags).FFlagFriendsSignalMigrationTelemetry

local emitter = SocialLuaAnalytics.Telemetry.createEmitter({
	telemetryImpl = LoggingProtocol.default,
	defaultTelemetryConfig = {
		throttlingThousandths = throttlingThousandths,
		links = "https://docs.google.com/document/d/1uj9vb188k-wC2u3U3-UX3fm7xLffIbbvF7BDq3hs2Ak",
	},
	getSharedInfo = function()
		return {}
	end,
})

local telemetry = SocialLuaAnalytics.Telemetry.new({
	name = "PresenceImpression",
	description = "Emitted when the presence status of a friend updates on the client",
	lastUpdated = { 2025, 4, 10 },
	backendsList = {
		{
			type = "EventIngest",
			format = function(value, _)
				return value
			end,
		},
	},
})

function areEqual(p, presence): boolean
	return p.userPresenceType == presence.userPresenceType and p.placeId == presence.placeId
end

function usePresenceImpressionEvents(items)
	local state, setState = React.useState({})

	React.useEffect(function()
		local presencesById = {}
		for _, item in pairs(items) do
			presencesById[item.id] = item.presence
		end

		local flag = false
		local joined = Cryo.Dictionary.join(state, presencesById)
		for observedUserId, v in pairs(joined) do
			if presencesById[observedUserId] == nil then
				emitter.emit(telemetry, {
					observedUserId = observedUserId,
					presenceType = "Offline",
					lastLocation = "Website",
					implementationVariant = FFlagFriendsSignalMigrationTelemetry and "UniversalAppFriendsStore"
						or "UniversalAppGraphQL",
				})

				flag = true
			elseif
				state[observedUserId] == nil
				or not areEqual(state[observedUserId], presencesById[observedUserId])
			then
				local v2 = {
					observedUserId = v.id,
					presenceType = v.userPresenceType,
					placeId = v.placeId,
					universeId = v.universeId,
					gameId = v.gameId,
					lastLocation = v.lastLocation,
					implementationVariant = FFlagFriendsSignalMigrationTelemetry and "UniversalAppFriendsStore"
						or "UniversalAppGraphQL",
				}

				emitter.emit(telemetry, v2)
				flag = true
			end
		end

		if flag then
			setState(presencesById)
		end
	end, { items })
end

return usePresenceImpressionEvents