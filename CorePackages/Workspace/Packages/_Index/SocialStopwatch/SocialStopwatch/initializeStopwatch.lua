local SocialStopwatch = script:FindFirstAncestor("SocialStopwatch")
local parent = SocialStopwatch.Parent
local HttpService = game:GetService("HttpService")

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Timers = SocialLuaAnalytics.Analytics.Timing.Timers
local Events = require(SocialStopwatch.Events)
local EventModes = require(SocialStopwatch.EventModes)
local EventRegister = require(SocialStopwatch.EventRegister)
local LoggingProtocol = require(parent.LoggingProtocol)
local StopwatchTelemetryConfig = require(SocialStopwatch.StopwatchTelemetryConfig)
local Types = require(script.Parent.Types)

return function()
	local dict = {}
	local timers = Timers()
	local default = LoggingProtocol.default

	local function fn(key) -- 2 equivalent calls inferred from this helper
		local entry = EventRegister[key]
		if not entry then
			error("Event not registered: " .. key)
		end
		return entry
	end

	local function fn2(p: string) -- 2 equivalent calls inferred from this helper
		return function(key)
			local result = fn(key) -- inferred equivalent call
			local id = dict[key]
			if not id then
				default:logRobloxTelemetryEvent(
					StopwatchTelemetryConfig,
					{ Enum.TelemetryStandardizedField.AddOsInfo },
					{
						eventName = `FailedOn{p}{key}`,
						count = 1,
					}
				)

				if result.mode == EventModes.Strict then
					error(`Cannot {p} an event that has not been started: {key}`)
				end
			end

			if id and timers.getStartTimestamp(id) then
				return {
					startTime = timers.getStartTimestamp(id),
					id = id,
					timeElapsed = timers.getTime(id),
				}
			end
			return nil
		end
	end

	local get = fn2("Get") -- inferred equivalent call
	local fn3 = fn2("Stop") -- inferred equivalent call

	return {
		start = function(guid, p)
			local result = fn(guid) -- inferred equivalent call
			local id = timers.start(HttpService:GenerateGUID(false), p)

			if dict[guid] then
				default:logRobloxTelemetryEvent(
					StopwatchTelemetryConfig,
					{ Enum.TelemetryStandardizedField.AddOsInfo },
					{
						eventName = `FailedOnStart{guid}`,
						count = 1,
					}
				)
				if result.mode == EventModes.Strict then
					error("Cannot start event twice: " .. guid)
				end
			end

			dict[guid] = id

			return {
				startTime = timers.getStartTimestamp(id),
				id = id,
			}
		end,
		get = get,
		stop = function(key)
			local result = fn3(key)
			dict[key] = nil
			return result
		end,
		_unsafeClearEventLog = function()
			dict = {}
		end,
	}
end