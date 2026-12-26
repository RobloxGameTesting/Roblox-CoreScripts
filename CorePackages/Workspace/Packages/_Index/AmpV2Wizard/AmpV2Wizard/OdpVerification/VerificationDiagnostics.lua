local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Types = require(script.Parent.Types)

local function boundedIdentifier(text) -- 4 equivalent calls inferred from this helper
	return if typeof(text) == "string" and #text <= 128 and string.match(text, "^[%w_%-]+$") then text else nil
end

local function boundedMessage(text) -- 1 equivalent call inferred from this helper
	if typeof(text) ~= "string" or text == "" then
		return nil, nil
	end
	if #text <= 2048 then
		return text, false
	end

	local result = utf8.offset(text, 0, 2049)
	return string.sub(text, 1, result - 1), true
end

local function beginAttempt(text: string, method, presentation: string, text2: string?, text3: string?)
	local localPlayer = Players.LocalPlayer
	return {
		schemaVersion = 1,
		attemptId = HttpService:GenerateGUID(false),
		flowId = boundedIdentifier(text2), -- inferred equivalent call
		analyticsSessionId = boundedIdentifier(text3), -- inferred equivalent call
		odpSessionId = boundedIdentifier(text), -- inferred equivalent call
		childUserIdAtStart = if localPlayer and localPlayer.UserId > 0 then localPlayer.UserId else nil,
		method = method,
		presentation = presentation,
	}
end

local function completeFailure(p, failureOrigin: string, text: string?, p2: number?, p3, text2)
	local clone = table.clone(p)
	clone.clientOccurredAtMs = DateTime.now().UnixTimestampMillis
	clone.failureOrigin = failureOrigin
	clone.inquiryId = boundedIdentifier(text) -- inferred equivalent call
	if p2 then
		clone.elapsedSinceNativeLaunchMs = math.max(0, math.floor((os.clock() - p2) * 1000))
	end
	if typeof(p3) == "EnumItem" then
		clone.nativeResultType = p3.Name
	end

	clone.debugMessage, clone.debugMessageTruncated = boundedMessage(text2) -- inferred equivalent call

	return clone
end

return {
	beginAttempt = beginAttempt,
	completeFailure = completeFailure,
}