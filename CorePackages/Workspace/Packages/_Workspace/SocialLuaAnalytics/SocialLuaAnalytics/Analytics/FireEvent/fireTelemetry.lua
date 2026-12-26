local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent
local Cryo = require(parent.Cryo)
local Dash = require(parent.Dash)
local SupportedTelemetryBackends = require(SocialLuaAnalytics.Analytics.Enums.SupportedTelemetryBackends)

local Contexts = require(SocialLuaAnalytics.Analytics.Enums.Contexts)
local Types = require(script.Parent.Parent.Types)

local TelemetryService
local function getDefaultTelemetryService() -- 1 equivalent call inferred from this helper
	if TelemetryService == nil then
		TelemetryService = game:GetService("TelemetryService")
	end
	return TelemetryService
end

local function fn(loggerImpl, telemetryPipeline: string) -- 1 equivalent call inferred from this helper
	return function(p, value, options, ctx)
		if loggerImpl then
			local value2
			if type(value) == "string" or type(value) == "number" then
				value2 = { value = value }
			else
				value2 = value
			end

			local joined = Cryo.Dictionary.join(p, value2 or {}, options or {})

			if ctx then
				joined.ctx = ctx
			end

			joined.telemetryPipeline = telemetryPipeline

			loggerImpl:info(Dash.pretty(joined))
		end
	end
end

return function(data)
	return function(key, p, options, eventContext)
		local defaults = data.eventList.defaults
		local event = data.eventList[key]
		local shouldUseTelemetryService = data.shouldUseTelemetryService == true

		local fn2 = fn(data.loggerImpl, shouldUseTelemetryService and "TelemetryService" or "LoggingProtocol") -- inferred equivalent call

		local telemetryServiceImpl
		if shouldUseTelemetryService then
			telemetryServiceImpl = data.telemetryServiceImpl or getDefaultTelemetryService() -- inferred equivalent call
		end

		for _, backend in event.backendsList do
			local incrementValue = backend.incrementValue or 1

			local eventName = if backend.overrideName then backend.overrideName(p) else key

			local throttlingThousandths = backend.throttlingThousandths
				or event.throttlingThousandths
				or defaults.throttlingThousandths

			local state = {
				eventName = eventName,
				backends = { backend.type },
				throttlingPercentage = math.clamp(throttlingThousandths, 0, 10000),
				lastUpdated = event.lastUpdated,
				description = event.description,
				links = event.links or defaults.links,
			}

			local formatted = {}
			if data.getInfoForAllEvents then
				local info = data.getInfoForAllEvents()
				formatted = Cryo.Dictionary.join(formatted, info)
			end
			if backend.format then
				assert(backend.dynamicCustomFields == nil, "Cannot use dynamicCustomFields with format")
				assert(backend.staticCustomFields == nil, "Cannot use staticCustomFields with format")
				formatted = backend.format(p, options or {})
			else
				if backend.dynamicCustomFields and p then
					for k, dynamicCustomField in backend.dynamicCustomFields do
						if p[k] then
							formatted[k] = dynamicCustomField(p[k])
						end
					end
				end

				if backend.staticCustomFields then
					formatted = Cryo.Dictionary.join(formatted, backend.staticCustomFields)
				end
			end

			if backend.type == SupportedTelemetryBackends.Points then
				data.telemetryImpl:logRobloxTelemetryEvent(state, backend.standardizedFields, formatted)
				fn2(state, backend.standardizedFields, formatted)
			elseif backend.type == SupportedTelemetryBackends.RobloxTelemetryStat then
				if not p or not p.statValue then
					state.backends = { SupportedTelemetryBackends.RobloxTelemetryCounter }
					state.eventName = key .. "MissingStatValue"

					if shouldUseTelemetryService then
						telemetryServiceImpl:LogCounter(state, {
							standardizedFields = backend.standardizedFields,
							customFields = formatted,
						}, incrementValue)
					else
						data.telemetryImpl:logRobloxTelemetryCounter(state, incrementValue, formatted)
					end
					fn2(state, incrementValue, formatted)

					return
				end

				if shouldUseTelemetryService then
					telemetryServiceImpl:LogStat(state, {
						standardizedFields = backend.standardizedFields,
						customFields = formatted,
					}, p.statValue)
				else
					data.telemetryImpl:logRobloxTelemetryStat(
						state,
						p.statValue,
						formatted
					)
				end
				fn2(state, p.statValue, formatted)
			elseif backend.type == SupportedTelemetryBackends.RobloxTelemetryCounter then
				if shouldUseTelemetryService then
					telemetryServiceImpl:LogCounter(state, {
						standardizedFields = backend.standardizedFields,
						customFields = formatted,
					}, incrementValue)
				else
					data.telemetryImpl:logRobloxTelemetryCounter(state, incrementValue, formatted)
				end
				fn2(state, incrementValue, formatted)
			elseif backend.type == SupportedTelemetryBackends.EventIngest then
				if shouldUseTelemetryService then
					telemetryServiceImpl:LogEvent(state, {
						eventContext = eventContext or formatted.eventContext,
						standardizedFields = backend.standardizedFields,
						customFields = formatted,
					})
				else
					data.telemetryImpl:logRobloxTelemetryEvent(
						state,
						backend.standardizedFields,
						formatted,
						eventContext or formatted.eventContext
					)
				end
				fn2(state, p, formatted, eventContext or formatted.eventContext)
			end
		end
	end
end