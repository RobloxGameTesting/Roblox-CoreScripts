local HttpService = game:GetService("HttpService")

local defineFastFlag = game:DefineFastFlag("DebugMyStatsExperienceStats", false)

local now
local timeline
local startTime

local function roundSec(elapsed: number): number -- 2 equivalent calls inferred from this helper
	return math.floor(elapsed * 1000 + 0.5) / 1000
end

local function isEnabled() -- 1 equivalent call inferred from this helper
	return defineFastFlag
end

local function resetTimeline(p: string?)
	now = os.clock()
	timeline = p
	startTime = nil
end

local function timelineFields()
	local now2 = os.clock()
	local v = {
		tSec = roundSec(now2 - (now or now2)), -- inferred equivalent call
	}
	if timeline ~= nil then
		v.timeline = timeline
	end
	if startTime ~= nil then
		v.dtSec = roundSec(now2 - startTime) -- inferred equivalent call
	end
	startTime = now2
	return v
end

local function mergeTimeline(detail)
	local timelineFields2 = timelineFields()
	if detail == nil then
		return timelineFields2
	end
	if typeof(detail) ~= "table" then
		return {
			detail = detail,
			tSec = timelineFields2.tSec,
			dtSec = timelineFields2.dtSec,
			timeline = timelineFields2.timeline,
		}
	end
	local clone = table.clone(detail)
	for k, timelineField in timelineFields2 do
		clone[k] = timelineField
	end
	return clone
end

local function encode(mergedTimeline) -- 1 equivalent call inferred from this helper
	local success, result = pcall(HttpService.JSONEncode, HttpService, mergedTimeline)
	if success and typeof(result) == "string" then
		return result
	end
	return tostring(mergedTimeline)
end

local function previewString(text, value: number?) -- 3 equivalent calls inferred from this helper
	if typeof(text) ~= "string" then
		return nil
	end
	local v = value or 120
	if v >= #text then
		return text
	end
	return string.sub(text, 1, v) .. "..."
end

local function log(kind: string, p: string, detail)
	if not isEnabled() then -- inferred equivalent call
		return
	end
	local text = ` | {encode(mergeTimeline(detail))}` -- inferred equivalent call
	if kind == "warn" then
		warn(`[MyStats] {p}{text}`)
	else
		print(`[MyStats] {p}{text}`)
	end
end

local function formatStudioAskUserQuestions(raw)
	if typeof(raw) ~= "table" then
		return { raw = tostring(raw) }
	end

	local questionCount = 0
	local totalOptionCount = 0
	local firstQuestion
	local firstOption

	for _, value in raw do
		if typeof(value) == "table" then
			questionCount += 1
			if firstQuestion == nil then
				firstQuestion = previewString(value.question) -- inferred equivalent call
			end

			local options = value.options
			if typeof(options) == "table" then
				for _, option in options do
					totalOptionCount += 1
					if firstOption == nil and typeof(option) == "table" then
						firstOption = previewString(option.title) -- inferred equivalent call
					end
				end
			end
		end
	end

	return {
		questionCount = questionCount,
		totalOptionCount = totalOptionCount,
		firstQuestion = firstQuestion,
		firstOption = firstOption,
	}
end

local function formatToolResultPayload(raw)
	if typeof(raw) ~= "table" then
		return { raw = tostring(raw) }
	end

	local content = raw.content
	local text = if typeof(content) == "table" then content.text else nil
	return {
		sessionId = raw.sessionId,
		turnId = raw.turnId,
		referenceId = raw.referenceId,
		isError = raw.isError,
		textLength = if typeof(text) == "string" then #text else nil,
		textPreview = previewString(text, 160), -- inferred equivalent call
	}
end

local function formatRequestState(raw)
	if typeof(raw) ~= "table" then
		return { raw = tostring(raw) }
	end
	return {
		status = raw.status,
		error = raw.error,
		errorCode = raw.errorCode,
		result = raw.result,
	}
end

local function formatTurnState(raw)
	if typeof(raw) ~= "table" then
		return { raw = tostring(raw) }
	end
	return {
		status = raw.status,
		isDone = raw.isDone,
		error = raw.error,
		errorCode = raw.errorCode,
		stopReason = raw.stopReason,
		assistantTextLength = if typeof(raw.assistantText) == "string" then #raw.assistantText else nil,
		toolCallCount = raw.toolCallCount,
		sessionId = raw.sessionId,
	}
end

local function rpcFailureMessage(p: string, raw): string
	local formattedRequestState = formatRequestState(raw)
	local status = formattedRequestState.status
	if status == "failed" then
		local errorCode = formattedRequestState.errorCode
		local err = formattedRequestState.error or "unknown error"
		if errorCode ~= nil then
			return `{p} failed ({errorCode}): {err}`
		end
		return `{p} failed: {err}`
	end
	if status == "pending" then
		return `{p} timed out (still pending)`
	end
	return `{p} ended with unexpected state (status={tostring(status)})`
end

return {
	isEnabled = isEnabled,
	log = log,
	resetTimeline = resetTimeline,
	timelineFields = timelineFields,
	formatStudioAskUserQuestions = formatStudioAskUserQuestions,
	formatToolResultPayload = formatToolResultPayload,
	formatRequestState = formatRequestState,
	formatTurnState = formatTurnState,
	rpcFailureMessage = rpcFailureMessage,
	LOG_PREFIX = "[MyStats]",
}