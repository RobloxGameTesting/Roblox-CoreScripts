local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local SduiPageAnalytics = require(SduiSharedUtilities.SduiPageAnalytics)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)

local FFlagLuaAppSduiStreamingFirstDataTiming = require(parent.SharedFlags).FFlagLuaAppSduiStreamingFirstDataTiming

local _ = {
	UiRequestSent = "UiRequestSent",
	UiRequestQueued = "UiRequestQueued",
	UiResponseReceived = "UiResponseReceived",
	UiStreamChunkReceived = "UiStreamChunkReceived",
	ResponseDecodeBegin = "ResponseDecodeBegin",
	ResponseDecodeEnd = "ResponseDecodeEnd",
	ResponseDataUpdateBegin = "ResponseDataUpdateBegin",
	ResponseDataUpdateEnd = "ResponseDataUpdateEnd",
	SduiTreeBuildBegin = "SduiTreeBuildBegin",
	SduiTreeBuildEnd = "SduiTreeBuildEnd",
	SduiClientHintsBegin = "SduiClientHintsBegin",
	SduiClientHintsEnd = "SduiClientHintsEnd",
	SduiComponentMounted = "SduiComponentMounted",
	SduiComponentReady = "SduiComponentReady",
	RefreshComplete = "RefreshComplete",
}

local function createLoadTimer(pageKey: string, callback)
	local startTime
	local now

	local nows = {}
	local v
	local kind = "NotStarted"
	local requestStatus
	local startSource

	local function calculateDuration(a: string, b: string) -- 7 equivalent calls inferred from this helper
		local now = nows[a]
		local now2 = nows[b]
		if now and now2 then
			return (now2 - now) * 1000
		end
		return nil
	end

	local function start(p: string) -- 2 equivalent calls inferred from this helper
		startTime = os.clock()
		kind = "Running"
		startSource = p
	end

	local function finish()
		if kind ~= "Running" or startTime == nil then
			return
		end

		kind = "Finished"
		now = os.clock()

		local totalDurationMs = (now - startTime) * 1000
		local uiRequestDurationMs

		if FFlagLuaAppSduiStreamingFirstDataTiming then
			local duration = calculateDuration("UiRequestQueued", "UiStreamChunkReceived") -- inferred equivalent call
			local duration2 = calculateDuration("UiRequestQueued", "UiResponseReceived") -- inferred equivalent call
			if duration and duration2 then
				uiRequestDurationMs = math.min(duration, duration2)
			else
				uiRequestDurationMs = duration or duration2
			end
		else
			uiRequestDurationMs = calculateDuration("UiRequestQueued", "UiResponseReceived") -- inferred equivalent call
		end
		local responseDecodeDurationMs = calculateDuration("ResponseDecodeBegin", "ResponseDecodeEnd") -- inferred equivalent call
		local dataUpdateDurationMs = calculateDuration("ResponseDataUpdateBegin", "ResponseDataUpdateEnd") -- inferred equivalent call
		local sduiTreeBuildDurationMs = calculateDuration("SduiTreeBuildBegin", "SduiTreeBuildEnd") -- inferred equivalent call

		local netRoundTripTimeMs = v and v.RoundTripTime and v.RoundTripTime * 1000

		local netDurationReceiveResponseMs = v and v.DurationReceiveResponse and v.DurationReceiveResponse * 1000

		local state = {
			totalDurationMs = totalDurationMs,
			uiRequestDurationMs = uiRequestDurationMs,
			responseDecodeDurationMs = responseDecodeDurationMs,
			sduiTreeBuildDurationMs = sduiTreeBuildDurationMs,
			dataUpdateDurationMs = dataUpdateDurationMs,
			netRoundTripTimeMs = netRoundTripTimeMs,
			netDurationReceiveResponseMs = netDurationReceiveResponseMs,
			requestStatus = requestStatus,
			pageKey = pageKey,
			startSource = startSource or "unknown",
		}
		state.clientHintsDurationMs = calculateDuration("SduiClientHintsBegin", "SduiClientHintsEnd") -- inferred equivalent call

		if callback then
			callback(state)
		else
			SduiPageAnalytics.sendLoadTimerEvent(state)
		end
	end

	local function logTimestamp(key: string) -- 15 equivalent calls inferred from this helper
		nows[key] = os.clock()
	end

	local function logNetRequestStats(p)
		v = p
	end

	local function logUiRequestQueued()
		if kind == "NotStarted" then
			start("UiRequestQueued") -- inferred equivalent call
		end
		logTimestamp("UiRequestQueued") -- inferred equivalent call
	end

	local function logUiRequestSent()
		if kind == "NotStarted" then
			start("UiRequestSent") -- inferred equivalent call
		end
		logTimestamp("UiRequestSent") -- inferred equivalent call
	end

	local function logUiResponseReceived()
		logTimestamp("UiResponseReceived") -- inferred equivalent call
	end

	local function logUiStreamChunkReceived()
		if FFlagLuaAppSduiStreamingFirstDataTiming and nows.UiStreamChunkReceived ~= nil then
			return
		end
		logTimestamp("UiStreamChunkReceived") -- inferred equivalent call
	end

	local function logResponseDecodeBegin()
		logTimestamp("ResponseDecodeBegin") -- inferred equivalent call
	end

	local function logResponseDecodeEnd()
		logTimestamp("ResponseDecodeEnd") -- inferred equivalent call
	end

	local function logResponseDataUpdateBegin()
		logTimestamp("ResponseDataUpdateBegin") -- inferred equivalent call
	end

	local function logResponseDataUpdateEnd()
		logTimestamp("ResponseDataUpdateEnd") -- inferred equivalent call
	end

	local function logSduiTreeBuildBegin()
		logTimestamp("SduiTreeBuildBegin") -- inferred equivalent call
	end

	local function logSduiTreeBuildEnd()
		logTimestamp("SduiTreeBuildEnd") -- inferred equivalent call
	end

	local function logSduiClientHintsBegin()
		logTimestamp("SduiClientHintsBegin") -- inferred equivalent call
	end

	local function logSduiClientHintsEnd()
		logTimestamp("SduiClientHintsEnd") -- inferred equivalent call
	end

	local function logComponentMounted()
		logTimestamp("SduiComponentMounted") -- inferred equivalent call
	end

	local function logComponentReady()
		logTimestamp("SduiComponentReady") -- inferred equivalent call
		if kind == "Running" then
			finish()
		end
	end

	local function logRefreshComplete()
		logTimestamp("RefreshComplete") -- inferred equivalent call
		if kind == "Running" then
			finish()
		end
	end

	local function updateRequestStatus(p)
		requestStatus = p
	end

	return {
		start = start,
		logUiRequestQueued = logUiRequestQueued,
		logUiRequestSent = logUiRequestSent,
		logUiResponseReceived = logUiResponseReceived,
		logUiStreamChunkReceived = logUiStreamChunkReceived,
		logResponseDecodeBegin = logResponseDecodeBegin,
		logResponseDecodeEnd = logResponseDecodeEnd,
		logResponseDataUpdateBegin = logResponseDataUpdateBegin,
		logResponseDataUpdateEnd = logResponseDataUpdateEnd,
		logSduiTreeBuildBegin = logSduiTreeBuildBegin,
		logSduiTreeBuildEnd = logSduiTreeBuildEnd,
		logSduiClientHintsBegin = logSduiClientHintsBegin,
		logSduiClientHintsEnd = logSduiClientHintsEnd,
		logComponentMounted = logComponentMounted,
		logComponentReady = logComponentReady,
		logRefreshComplete = logRefreshComplete,
		logNetRequestStats = logNetRequestStats,
		updateRequestStatus = updateRequestStatus,
		finish = finish,
	}
end

return { createLoadTimer = createLoadTimer }