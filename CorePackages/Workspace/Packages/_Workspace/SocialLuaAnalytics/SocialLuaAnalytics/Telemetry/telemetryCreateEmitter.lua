local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")

local telemetryNewConfig = require(script.Parent.telemetryNewConfig)
local fireTelemetry = require(SocialLuaAnalytics.Analytics.FireEvent.fireTelemetry)

local function telemetrySetup(data)
	local shouldUseTelemetryService = data.shouldUseTelemetryService == nil or data.shouldUseTelemetryService

	local function emitTelemetry(p, p2)
		local fn = fireTelemetry({
			telemetryImpl = data.telemetryImpl,
			eventList = {
				defaults = data.defaultTelemetryConfig,
				[p.name] = p,
			},
			loggerImpl = data.loggerImpl,
			shouldUseTelemetryService = shouldUseTelemetryService,
			telemetryServiceImpl = data.telemetryServiceImpl,
		})

		return fn(
			p.name,
			p2,
			if data.getSharedInfo then data.getSharedInfo() else {},
			p.eventStreamCtx
		)
	end

	return {
		emit = emitTelemetry,
		fireAnalyticsEvent = emitTelemetry,
		getSharedInfo = data.getSharedInfo,
	}
end

return telemetrySetup