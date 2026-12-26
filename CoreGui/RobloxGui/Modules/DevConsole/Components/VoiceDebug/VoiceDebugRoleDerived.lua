local ShouldShowVoiceDebugRoleViews = require(script.Parent.Parent.ShouldShowVoiceDebugRoleViews)
local VoiceDebugFieldMeta = require(script.Parent.VoiceDebugFieldMeta)
local VoiceDebugRoleConstants = require(script.Parent.VoiceDebugRoleConstants)

local QualityRating = VoiceDebugRoleConstants.QualityRating
local CandidatePath = VoiceDebugRoleConstants.CandidatePath

local set = {
	incomingLossPercent = true,
	outgoingLossPercent = true,
}

local function severityForQuality(qualityFieldKey: string, value: number?) -- 1 equivalent call inferred from this helper
	if set[qualityFieldKey] and type(value) == "number" and VoiceDebugRoleConstants.POOR_LOSS_PERCENT <= value then
		return "error"
	end
	return VoiceDebugFieldMeta.getFieldSeverity(qualityFieldKey, value)
end

local function rateConnectionQuality(data)
	if not ShouldShowVoiceDebugRoleViews() then
		return nil
	end
	local dict = {
		rttMs = data.rttMs,
		incomingLossPercent = data.incomingLossPercent,
		incomingJitterMs = data.incomingJitterMs,
		outgoingLossPercent = data.outgoingLossPercent,
		outgoingJitterMs = data.outgoingJitterMs,
	}
	local flag = false
	local flag2 = false
	for _, qualityFieldKey in VoiceDebugRoleConstants.QUALITY_FIELD_KEYS do
		local severityForQuality2 = severityForQuality(qualityFieldKey, dict[qualityFieldKey]) -- inferred equivalent call
		if severityForQuality2 == "error" then
			return QualityRating.Poor
		elseif severityForQuality2 == "warn" then
			flag2 = true
		end
		if severityForQuality2 ~= nil then
			flag = true
		end
	end
	if flag2 then
		return QualityRating.Fair
	end
	if flag then
		return QualityRating.Good
	end
	return nil
end

local function connectionStateFromIce(a: string?, b: string?)
	if not ShouldShowVoiceDebugRoleViews() then
		return nil
	end
	local v
	for _, key in { a, b } do
		local v2 = key and VoiceDebugRoleConstants.ICE_CONNECTION_STATE_MAPPING[key]
		if
			v2
			and (
				v == nil
				or VoiceDebugRoleConstants.CONNECTION_STATE_RANK[v2] > VoiceDebugRoleConstants.CONNECTION_STATE_RANK[v]
			)
		then
			v = v2
		end
	end

	return v
end

local function candidatePathFromPair(a: string?, b: string?)
	if not ShouldShowVoiceDebugRoleViews() then
		return nil
	end
	local flag = a ~= nil and a ~= ""
	local flag2 = b ~= nil and b ~= ""
	if not flag and not flag2 then
		return nil
	end
	if a == VoiceDebugRoleConstants.RELAY_CANDIDATE_TYPE or b == VoiceDebugRoleConstants.RELAY_CANDIDATE_TYPE then
		return CandidatePath.Relayed
	end
	if not flag or not flag2 then
		return nil
	end
	return CandidatePath.Direct
end

local function summarizeOperations(items, operationType: string, p: number?)
	if not ShouldShowVoiceDebugRoleViews() then
		return { count = 0, perMinute = 0 }
	end
	local maxTimestampSeconds
	local minTimestampSeconds
	for _, item in items do
		local timestampSeconds = item.timestampSeconds
		if type(timestampSeconds) == "number" then
			if maxTimestampSeconds == nil or timestampSeconds > maxTimestampSeconds then
				maxTimestampSeconds = timestampSeconds
			end
			if minTimestampSeconds == nil or timestampSeconds < minTimestampSeconds then
				minTimestampSeconds = timestampSeconds
			end
		end
	end
	local v = p or maxTimestampSeconds

	local count = 0
	local count2 = 0
	for _, item in items do
		if item.operationType == operationType then
			count += 1
			local timestampSeconds = item.timestampSeconds
			if
				v ~= nil
				and type(timestampSeconds) == "number"
				and timestampSeconds >= v - VoiceDebugRoleConstants.OPERATION_RATE_WINDOW_SECONDS
			then
				count2 += 1
			end
		end
	end

	local v2 = VoiceDebugRoleConstants.OPERATION_RATE_WINDOW_SECONDS
	if v ~= nil and minTimestampSeconds ~= nil then
		v2 = math.clamp(
			v - minTimestampSeconds,
			VoiceDebugRoleConstants.SECONDS_PER_MINUTE,
			VoiceDebugRoleConstants.OPERATION_RATE_WINDOW_SECONDS
		)
	end

	return {
		count = count,
		perMinute = count2 / (v2 / VoiceDebugRoleConstants.SECONDS_PER_MINUTE),
	}
end

return {
	rateConnectionQuality = rateConnectionQuality,
	connectionStateFromIce = connectionStateFromIce,
	candidatePathFromPair = candidatePathFromPair,
	summarizeOperations = summarizeOperations,
}