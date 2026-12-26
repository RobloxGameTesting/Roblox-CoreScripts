local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)
local LoggingProtocol = require(parent.LoggingProtocol)
local TelemetryConfigs = require(parent.AuthAnalytics).TelemetryConfigs
local waitForBrowserTrackerIxp = require(script.Parent.waitForBrowserTrackerIxp)

local defineFastInt = game:DefineFastInt("WaitForBtidIxpBeforeAuthEntryTimeoutMs", 3000)

local defineFastInt2 = game:DefineFastInt("AuthEntryIxpUnheldWaitWindowMs", 10000)

local AuthEntryIxpGate = {}

function AuthEntryIxpGate.wait(seconds, object)
	local startTime = os.clock()
	local flag = object == nil
	local v = 0
	if object then
		local function recordConcurrentGate()
			flag = true
			v = (os.clock() - startTime) * 1000
		end
		object:andThen(recordConcurrentGate, recordConcurrentGate)
	end

	return Promise.new(function(resolve)
		local function settle(data)
			resolve({
				ready = data.ready,
				outcome = data.outcome,
				initialStatus = data.initialStatus,
				elapsedMs = data.elapsedMs,
				heldMs = if flag then math.max(0, math.floor(data.elapsedMs - v)) else 0,
			})
		end

		local function settleAfterFailure() -- 1 equivalent call inferred from this helper
			settle({
				ready = false,
				outcome = "waitFailed",
				initialStatus = "Unknown",
				elapsedMs = math.floor((os.clock() - startTime) * 1000),
			})
		end

		local success, result = pcall(waitForBrowserTrackerIxp, seconds, defineFastInt / 1000)
		if success then
			result:andThen(settle, settleAfterFailure)
		else
			settleAfterFailure() -- inferred equivalent call
		end
	end)
end

function AuthEntryIxpGate.logNavigation(object, surface: string, data)
	pcall(function()
		local default = LoggingProtocol.default
		default:logRobloxTelemetryCounter(TelemetryConfigs.AuthEntryIxpStatusConfig, 1, {
			surface = surface,
			status = object:GetBrowserTrackerLayerLoadingStatus().Name,
			waited = tostring(data ~= nil),
		})
		if data then
			default:logRobloxTelemetryStat(TelemetryConfigs.AuthEntryIxpWaitStatConfig, data.heldMs, {
				surface = surface,
				outcome = data.outcome,
				mode = "held",
			})

			default:logRobloxTelemetryStat(TelemetryConfigs.AuthEntryIxpWaitStatConfig, data.elapsedMs, {
				surface = surface,
				outcome = data.outcome,
				mode = "heldElapsed",
			})
		end
	end)
end

function AuthEntryIxpGate.measureUnheldWait(p, surface: string)
	pcall(function()
		waitForBrowserTrackerIxp(p, defineFastInt2 / 1000):andThen(function(p)
			LoggingProtocol.default:logRobloxTelemetryStat(TelemetryConfigs.AuthEntryIxpWaitStatConfig, p.elapsedMs, {
				surface = surface,
				outcome = p.outcome,
				mode = "unheld",
			})
		end)
	end)
end

return AuthEntryIxpGate