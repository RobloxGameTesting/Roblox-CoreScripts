local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent

local fireEventStream = require(script.Parent.fireEventStream)
local fireDiag = require(script.Parent.fireDiag)
local fireTelemetry = require(script.Parent.fireTelemetry)
local Types = require(script.Parent.Parent.Types)
local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps

local function setupFireEvent(data, data2)
	local fn = if data.analytics.EventStream and data2.EventStream
		then fireEventStream({
			eventStreamImpl = data.analytics.EventStream,
			eventList = data2.EventStream,
			infoForAllEvents = data.infoForAllEvents,
			getInfoForAllEvents = data.getInfoForAllEvents,
			loggerImpl = data.loggerImpl,
			context = if FFlagPymkCarouselExtendProps then data.context else nil,
		})
		else nil

	local fn2 = if data.analytics.Diag and data2.Diag
		then fireDiag({
			diagImpl = data.analytics.Diag,
			eventList = data2.Diag,
			loggerImpl = data.loggerImpl,
		})
		else nil

	local fn3 = if data.analytics.Telemetry and data2.Telemetry
		then fireTelemetry({
			telemetryImpl = data.analytics.Telemetry,
			eventList = data2.Telemetry,
			getInfoForAllEvents = data.getInfoForAllEvents,
			loggerImpl = data.loggerImpl,
		})
		else nil

	return function(key, p)
		if fn2 and data2.Diag and data2.Diag[key] then
			fn2(key, p)
		end

		if fn and data2.EventStream and data2.EventStream[key] then
			fn(key, p)
		end

		if fn3 and data2.Telemetry and data2.Telemetry[key] then
			fn3(key, p)
		end

		return key, p
	end
end

local function createFireEvent(data)
	return function(data2)
		return setupFireEvent(data2, data)
	end
end

return createFireEvent