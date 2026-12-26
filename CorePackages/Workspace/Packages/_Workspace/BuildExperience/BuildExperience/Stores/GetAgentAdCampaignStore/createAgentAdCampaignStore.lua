local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpService = game:GetService("HttpService")
local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local createAdCampaignCardStorage = require(BuildExperience.Storage.createAdCampaignCardStorage)
local FFlagBuildAgentAdCampaignRefreshEligibility = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignRefreshEligibility)
local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError

local function hasToolCallIdempotency(p): boolean -- 4 equivalent calls inferred from this helper
	return p.idempotencyKey == p.toolCallId
end

local function isWithinReplayWindow(data): boolean -- 3 equivalent calls inferred from this helper
	local elapsed = DateTime.now().UnixTimestampMillis - (data.attemptStartedAtMs or 0)
	return elapsed >= 0 and elapsed < 82_800_000
end

local function isDefinitiveFailure(data): boolean -- 3 equivalent calls inferred from this helper
	return not data.isPending
		and data.hasAmbiguousFailure == false
		and data.failureKind ~= nil
		and data.failureKind ~= "unknown"
end

local function canReplaceRejectedAttempt(data) -- 2 equivalent calls inferred from this helper
	return isDefinitiveFailure(data) and data.failureKind ~= "payment_required" -- inferred equivalent call
end

local function getRetrySelection(data, runStartTimeMs: number)
	if hasToolCallIdempotency(data) then -- inferred equivalent call
		local now = DateTime.now()
		local localTime = now:ToLocalTime()
		local localTime2 = DateTime.fromUnixTimestampMillis(data.runStartTimeMs):ToLocalTime()
		if
			localTime2.Year == localTime.Year
			and localTime2.Month == localTime.Month
			and localTime2.Day == localTime.Day
		then
			return data
		end
		local localTime3 = DateTime.fromUnixTimestampMillis(runStartTimeMs):ToLocalTime()
		local clone = table.clone(data)
		if
			localTime3.Year == localTime.Year
			and localTime3.Month == localTime.Month
			and localTime3.Day == localTime.Day
		then
			clone.runStartTimeMs = runStartTimeMs
		else
			clone.runStartTimeMs = now.UnixTimestampMillis
		end
		return clone
	elseif isWithinReplayWindow(data) or not isDefinitiveFailure(data) then -- inferred equivalent call
		return data
	end

	local clone = table.clone(data)
	local unixTimestampMillis = DateTime.now().UnixTimestampMillis
	local difference = unixTimestampMillis - runStartTimeMs
	clone.runStartTimeMs = if difference >= 0 and difference < 82_800_000 then runStartTimeMs else unixTimestampMillis
	return clone
end

local function getRetryOffers(data, dict)
	if canReplaceRejectedAttempt(data) then -- inferred equivalent call
		return dict
	end

	local campaignOption = data.selectedOption.campaignOption
	local offer = data.offers[campaignOption]
	local entry = dict[campaignOption]
	if
		offer == nil
		or entry == nil
		or entry.fundingType ~= data.selectedOption.paymentType
		or entry.durationDays ~= offer.durationDays
		or entry.priceRobux ~= offer.priceRobux
	then
		return nil
	end
	return { [campaignOption] = entry }
end

local function toRecord(data)
	local selectedOption = data.selectedOption
	local v = if selectedOption.campaignOption == "feedback" then data.offers.feedback else data.offers.plays
	assert(v ~= nil, "A submitted campaign must have an offer")
	return {
		sessionId = data.sessionId,
		universeId = data.universeId,
		toolCallId = data.toolCallId,
		idempotencyKey = data.idempotencyKey,
		userId = data.userId,
		attemptStartedAtMs = data.attemptStartedAtMs,
		hasAmbiguousFailure = data.hasAmbiguousFailure,
		campaignOption = selectedOption.campaignOption,
		fundingType = selectedOption.paymentType,
		durationDays = v.durationDays,
		displayAmountRobux = v.priceRobux,
		phase = data.isPending and "creating"
			or (data.hasAmbiguousFailure or data.failureKind == nil or data.failureKind == "unknown")
				and "outcome_unknown"
			or data.failureKind == "payment_required" and "payment_required"
			or "failed",

		lastErrorCode = data.failureKind,
		createdAtMs = data.runStartTimeMs,
		updatedAtMs = math.max(data.runStartTimeMs, DateTime.now().UnixTimestampMillis),
	}
end

local function createAgentAdCampaignStore()
	local sessionScopedSignal, fn = SignalsUtils.createSessionScopedSignal({})

	local sessionScopedSignal2, fn2 = SignalsUtils.createSessionScopedSignal({})

	local function start(data, selectedOption, userId: number?, flag: boolean?)
		local result = sessionScopedSignal(false)
		local entry = result[data.toolCallId]
		local flag2 = not flag
			and entry ~= nil
			and entry.selectedOption.campaignOption == selectedOption.campaignOption
			and entry.selectedOption.paymentType == selectedOption.paymentType
		if
			entry ~= nil
			and (
				entry.isPending
				or entry.universeId ~= data.universeId
				or entry.sessionId ~= data.sessionId
				or entry.toolCallId ~= data.toolCallId
				or not flag2 and (entry.failureKind == nil or entry.failureKind == "unknown")
			)
		then
			return nil
		end

		local v = if entry ~= nil and flag2 then entry else data
		local v2 = {
			universeId = v.universeId,
			sessionId = v.sessionId,
			toolCallId = v.toolCallId,
			offers = {
				feedback = if v.offers.feedback ~= nil then table.clone(v.offers.feedback) else nil,
				plays = if v.offers.plays ~= nil then table.clone(v.offers.plays) else nil,
			},
			runStartTimeMs = v.runStartTimeMs,
			selectedOption = table.clone(selectedOption),

			idempotencyKey = if entry ~= nil and (flag2 or hasToolCallIdempotency(entry)) -- inferred equivalent call
				then entry.idempotencyKey
				elseif entry == nil and userId ~= nil then data.toolCallId
				else HttpService:GenerateGUID(false),
			isPending = true,
			failureKind = nil,
			userId = userId,
			attemptStartedAtMs = if userId ~= nil
				then (if entry ~= nil and flag2 then entry.attemptStartedAtMs else DateTime.now().UnixTimestampMillis)
				else nil,

			hasAmbiguousFailure =
				if userId ~= nil then entry ~= nil and flag2 and entry.hasAmbiguousFailure == true else nil,
		}

		local clone = table.clone(result)
		clone[data.toolCallId] = v2
		fn(clone)
		return v2
	end

	local function finish(p, flag: boolean, failureKind, hasAmbiguousFailure: boolean?): boolean -- 3 equivalent calls inferred from this helper
		local result = sessionScopedSignal(false)
		if result[p.toolCallId] ~= p then
			return false
		end
		local clone = table.clone(result)
		if flag then
			clone[p.toolCallId] = nil
		else
			local clone2 = table.clone(p)
			clone2.isPending = false
			clone2.failureKind = failureKind
			if hasAmbiguousFailure ~= nil then
				clone2.hasAmbiguousFailure = hasAmbiguousFailure
			end
			clone[p.toolCallId] = clone2
		end
		fn(clone)
		return true
	end

	local function restore(data, userId: number, p): boolean
		local result = p.get(data.sessionId, data.toolCallId)
		if not result.isAvailable then
			return false
		end
		local entry = sessionScopedSignal(false)[data.toolCallId]
		if
			entry ~= nil
			and (entry.userId ~= userId or entry.sessionId ~= data.sessionId or entry.universeId ~= data.universeId)
		then
			return false
		end

		local record = result.record
		if record == nil then
			return true
		end

		if
			record.campaignId ~= nil
			or record.userId ~= userId
			or record.universeId ~= data.universeId
			or type(record.attemptStartedAtMs) ~= "number"
			or type(record.hasAmbiguousFailure) ~= "boolean"
			or record.campaignOption ~= "feedback" and record.campaignOption ~= "plays"
			or record.durationDays == nil
			or record.displayAmountRobux == nil
		then
			return false
		end
		if entry ~= nil and entry.idempotencyKey == record.idempotencyKey then
			return true
		end
		if entry ~= nil and entry.isPending then
			return false
		end
		local clone = table.clone(data.offers)
		clone[record.campaignOption] = {
			campaignOption = record.campaignOption,
			fundingType = record.fundingType,
			durationDays = record.durationDays,
			priceRobux = record.displayAmountRobux,
		}
		local failureKind = "unknown"
		if not record.hasAmbiguousFailure and (record.phase == "failed" or record.phase == "payment_required") then
			local lastErrorCode = record.lastErrorCode
			if
				lastErrorCode == "payment_required"
				or lastErrorCode == "ineligible"
				or lastErrorCode == "missing_thumbnail"
				or lastErrorCode == "invalid_offer"
			then
				failureKind = lastErrorCode
			end
		end

		local v = {
			universeId = record.universeId,
			sessionId = record.sessionId,
			toolCallId = record.toolCallId,
			offers = clone,
			runStartTimeMs = record.createdAtMs,
			selectedOption = { campaignOption = record.campaignOption, paymentType = record.fundingType },
			idempotencyKey = record.idempotencyKey,
			isPending = false,
			failureKind = failureKind,
			userId = userId,
			attemptStartedAtMs = record.attemptStartedAtMs,
			hasAmbiguousFailure = failureKind == "unknown",
		}
		local clone2 = table.clone(sessionScopedSignal(false))
		clone2[data.toolCallId] = v
		fn(clone2)
		return true
	end

	local function startDurable(data, selectedOption, userId: number, p)
		if not restore(data, userId, p) then
			return nil
		end
		local data2 = sessionScopedSignal(false)[data.toolCallId]
		local flag = false
		if data2 ~= nil then
			local result = false
			local hasAmbiguousFailure = data2.hasAmbiguousFailure
			if FFlagBuildAgentAdCampaignRefreshEligibility then
				result = canReplaceRejectedAttempt(data2) -- inferred equivalent call
				hasAmbiguousFailure = not result
			end
			if not hasToolCallIdempotency(data2) and not isWithinReplayWindow(data2) then -- inferred equivalent call
				if not isDefinitiveFailure(data2) then -- inferred equivalent call
					return nil
				end
				if data.runStartTimeMs ~= getRetrySelection(data2, data.runStartTimeMs).runStartTimeMs then
					return nil
				end

				flag = true
			end
			if
				hasAmbiguousFailure
				and (
					data2.selectedOption.campaignOption ~= selectedOption.campaignOption
					or data2.selectedOption.paymentType ~= selectedOption.paymentType
				)
			then
				return nil
			end

			if result then
				flag = true
			end
		end

		local data3 = start(data, selectedOption, userId, flag)
		if data3 == nil then
			return nil
		end
		if not p.save(toRecord(data3), if data2 ~= nil then data2.idempotencyKey else nil) then
			if sessionScopedSignal(false)[data3.toolCallId] == data3 then
				local clone = table.clone(sessionScopedSignal(false))
				clone[data3.toolCallId] = data2
				fn(clone)
			end
			return nil
		end
		if sessionScopedSignal(false)[data3.toolCallId] ~= data3 then
			return nil
		elseif not hasToolCallIdempotency(data3) and not isWithinReplayWindow(data3) then -- inferred equivalent call
			finish(data3, nil, "unknown", true) -- inferred equivalent call
			return nil
		end
		return data3
	end

	local function finishDurable(data, failureKind, p)
		if sessionScopedSignal(false)[data.toolCallId] ~= data then
			return false
		end
		local clone = table.clone(data)
		clone.isPending = false
		clone.failureKind = failureKind
		clone.hasAmbiguousFailure = data.hasAmbiguousFailure == true or failureKind == nil or failureKind == "unknown"
		if FFlagBuildAdsFundedNotCreatedError and failureKind == "funded_not_created" then
			clone.hasAmbiguousFailure = true
		end

		p.save(toRecord(clone), data.idempotencyKey)
		return finish(data, nil, failureKind, clone.hasAmbiguousFailure) -- inferred equivalent call
	end

	local function completeDurable(data)
		local entry = sessionScopedSignal(false)[data.toolCallId]
		if
			entry ~= nil
			and entry.userId == data.userId
			and entry.sessionId == data.sessionId
			and entry.universeId == data.universeId
			and entry.idempotencyKey == data.idempotencyKey
		then
			finish(entry, true) -- inferred equivalent call
		end
	end

	return {
		getAttempts = sessionScopedSignal,
		getRetrySelection = getRetrySelection,
		getRetryOffers = getRetryOffers,
		canReplaceRejectedAttempt = canReplaceRejectedAttempt,
		start = start,
		finish = finish,
		restore = restore,
		startDurable = startDurable,
		finishDurable = finishDurable,
		completeDurable = completeDurable,
		toRecord = toRecord,
		markImpressed = function(key: string, key2: string): boolean
			local result = sessionScopedSignal2(false)
			if result[key] ~= nil and result[key][key2] then
				return false
			end
			local clone = table.clone(result)
			clone[key] = table.clone(result[key] or {})
			clone[key][key2] = true
			fn2(clone)
			return true
		end,
		reset = function()
			fn({})
			fn2({})
		end,
	}
end

return createAgentAdCampaignStore