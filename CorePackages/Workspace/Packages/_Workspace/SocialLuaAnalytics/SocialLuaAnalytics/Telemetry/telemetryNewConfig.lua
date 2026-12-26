local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent
local Cryo = require(parent.Cryo)
local SupportedTelemetryBackends = require(SocialLuaAnalytics.Analytics.Enums.SupportedTelemetryBackends)
local formatEventStreamFields = require(SocialLuaAnalytics.Telemetry.formatEventStreamFields)
local Contexts = require(SocialLuaAnalytics.Analytics.Enums.Contexts)

local function telemetryConfig(data)
	return {
		name = data.name,
		description = data.description,
		eventStreamCtx = data.eventStreamCtx,
		lastUpdated = data.lastUpdated,
		backendsList = Cryo.List.map(data.backendsList, function(backend)
			if backend.type == "EventIngest" then
				local function format(...)
					local formatted = backend.format(...)
					return formatEventStreamFields(formatted)
				end
				return Cryo.Dictionary.join(backend, { format = format })
			end
			return backend
		end),
		throttlingThousandths = data.throttlingThousandths,
	}
end

return telemetryConfig