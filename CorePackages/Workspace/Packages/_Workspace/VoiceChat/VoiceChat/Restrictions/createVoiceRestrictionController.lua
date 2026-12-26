local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent

local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local FIntVoiceRestrictionExpiryGraceSeconds = require(VoiceChat.Flags.FIntVoiceRestrictionExpiryGraceSeconds)

local config = {
	UNACKNOWLEDGED_UNEXPIRED = 8,
	ACKNOWLEDGED_UNEXPIRED = 9,
	UNACKNOWLEDGED_EXPIRED = 10,
}

local function isUFRBanReason(p: number?): boolean -- 2 equivalent calls inferred from this helper
	return p == 8 or p == 9 or p == 10
end

local function isUnacknowledgedBanReason(p: number?): boolean -- 1 equivalent call inferred from this helper
	return p == 8 or p == 10
end

local function isJoinLikeTrigger(trigger: string): boolean -- 1 equivalent call inferred from this helper
	return trigger == "gameJoin" or trigger == "expiry" or trigger == "acknowledgement"
end

local function createVoiceRestrictionController(data)
	local signal, fn = Signals.createSignal("normal")

	local getNow = data.getNow

	local flag = false
	local currentState
	local thread

	local flag2 = false

	local flag3 = false
	local check

	local function hasEnded(input): boolean -- 2 equivalent calls inferred from this helper
		local bannedUntil = input.bannedUntil
		return bannedUntil ~= nil and bannedUntil.Seconds <= getNow()
	end

	local function cancelExpiry() -- 3 equivalent calls inferred from this helper
		flag3 = false
		if thread then
			task.cancel(thread)
			thread = nil
		end
	end

	local function endRestriction() -- 1 equivalent call inferred from this helper
		cancelExpiry() -- inferred equivalent call
		flag2 = false
		fn("hiddenUntilRejoin")
	end

	local function scheduleExpiryCheck(x: number) -- 2 equivalent calls inferred from this helper
		cancelExpiry() -- inferred equivalent call
		local duration = math.max(x - getNow(), 0)
		thread = task.delay(duration, function()
			thread = nil
			flag3 = false
			check("expiry")
		end)
	end

	local function scheduleExpiryAfterEnd(p: number?) -- 4 equivalent calls inferred from this helper
		if p then
			scheduleExpiryCheck(p + FIntVoiceRestrictionExpiryGraceSeconds) -- inferred equivalent call
		else
			cancelExpiry() -- inferred equivalent call
		end
	end

	local function createAcknowledgementHandler(p) -- 1 equivalent call inferred from this helper
		return function()
			if signal(false) ~= "restricted" or flag2 then
				return
			end
			local bannedUntil = p.bannedUntil
			if not bannedUntil or bannedUntil.Seconds <= getNow() then
				check("acknowledgement")
			end
		end
	end

	local function showUFRRestriction(p, p2: string) -- 5 equivalent calls inferred from this helper
		data.showUFRRestriction(p, p2, createAcknowledgementHandler(p)) -- inferred equivalent call
	end

	local function failCheck(trigger: string, p: string) -- 4 equivalent calls inferred from this helper
		if trigger == "expiry" or trigger == "acknowledgement" then
			endRestriction() -- inferred equivalent call
		else
			data.onError(p)
		end
	end

	local function showDialogIfUnseen(state, p, callback)
		local trigger = state.trigger
		local banReason = p.banReason
		local ufrBanReason = isUFRBanReason(8) -- inferred equivalent call
		if banReason ~= config.UNACKNOWLEDGED_UNEXPIRED then
			ufrBanReason = banReason == config.ACKNOWLEDGED_UNEXPIRED or banReason == config.UNACKNOWLEDGED_EXPIRED
		end

		local v

		if ufrBanReason and trigger == "removedFromVoice" then
			v = true
		elseif not isJoinLikeTrigger(trigger) then -- inferred equivalent call
			v = false
		elseif ufrBanReason then
			v = p.banReason == 9
		else
			v = data.getInformedOfBan()
			if not callback() then
				return
			end
		end

		local v2

		if v == false then
			v2 = trigger
		elseif state.micTapped then
			v2 = "micTap"
		elseif v == nil then
			data.onError("InformedOfBanUnavailable")
			return
		else
			return
		end

		if ufrBanReason then
			showUFRRestriction(p, v2) -- inferred equivalent call
		else
			data.showLegacyRestriction(p, v2, callback)
		end
	end

	local function handleEndedRestriction(state, p)
		local trigger = state.trigger
		local banReason = p.banReason
		local ufrBanReason = isUFRBanReason(8) -- inferred equivalent call
		if banReason ~= config.UNACKNOWLEDGED_UNEXPIRED then
			ufrBanReason = banReason == config.ACKNOWLEDGED_UNEXPIRED or banReason == config.UNACKNOWLEDGED_EXPIRED
		end

		if trigger == "removedFromVoice" then
			scheduleExpiryCheck(getNow() + FIntVoiceRestrictionExpiryGraceSeconds) -- inferred equivalent call
			flag3 = true
		end

		if flag3 then
			if ufrBanReason and (trigger == "micTap" or state.micTapped) then
				showUFRRestriction(p, "micTap") -- inferred equivalent call
			end
			return
		end
		failCheck("expiry") -- inferred equivalent call

		local banReason2 = p.banReason
		local unacknowledgedBanReason = isUnacknowledgedBanReason(8) -- inferred equivalent call
		if banReason2 ~= config.UNACKNOWLEDGED_UNEXPIRED then
			unacknowledgedBanReason = banReason2 == config.UNACKNOWLEDGED_EXPIRED
		end
		if unacknowledgedBanReason and trigger ~= "acknowledgement" then
			showUFRRestriction(p, trigger) -- inferred equivalent call
		end
	end

	local function runCheck(state, p)
		local function isCurrent(): boolean -- 1 equivalent call inferred from this helper
			return currentState == state
		end

		local trigger = state.trigger
		local v = p or data.getSettings()
		if not isCurrent() then -- inferred equivalent call
			return
		end

		if not v then
			failCheck(trigger, "SettingsUnavailable") -- inferred equivalent call
		elseif v.isBanned and not hasEnded(v) then -- inferred equivalent call
			flag2 = false
			fn("restricted")
			scheduleExpiryAfterEnd(if v.bannedUntil then v.bannedUntil.Seconds else nil) -- inferred equivalent call
			showDialogIfUnseen(state, v, isCurrent)
		elseif flag2 then
			if trigger == "micTap" or state.micTapped then
				showUFRRestriction(v, "micTap") -- inferred equivalent call
			end
		elseif v.isBanned or v.banReason == 10 then
			handleEndedRestriction(state, v)
		elseif trigger == "gameJoin" or trigger == "removedFromVoice" then
			data.onError("PlayerModeratedBadState")
		else
			failCheck("expiry") -- inferred equivalent call
		end
	end

	function check(trigger: string, p)
		if flag then
			return Promise.resolve()
		end

		local currentState2 = currentState
		if trigger == "micTap" and currentState2 and currentState2.promise then
			currentState2.micTapped = true
			return currentState2.promise
		end

		if trigger == "gameJoin" or trigger == "removedFromVoice" and not flag2 then
			scheduleExpiryAfterEnd() -- inferred equivalent call
		end
		if trigger == "gameJoin" or trigger == "expiry" then
			flag2 = false
		end

		local state = { trigger = trigger, micTapped = false }
		currentState = state

		local v = if p and p.banReason ~= nil then p else nil
		local ended = trigger == "gameJoin" and v ~= nil and v.isBanned and hasEnded(v) -- inferred equivalent call

		if trigger ~= "micTap" and not ended then
			fn("restricted")
		end

		local promise = Promise.defer(function(callback)
			runCheck(state, v)
			callback()
		end):catch(function()
			if currentState == state then
				failCheck(trigger, "RestrictionRequestFailed") -- inferred equivalent call
			end
		end)
		state.promise = promise
		promise:finally(function()
			state.promise = nil
		end)

		return promise
	end

	local function applyUFRTimeout(p: number?)
		if flag then
			return
		end

		currentState = nil
		flag2 = true
		fn("restricted")
		scheduleExpiryAfterEnd(p) -- inferred equivalent call
	end

	local function showPendingAcknowledgement(p)
		if flag or p.isBanned or p.banReason ~= 10 then
			return
		end

		if signal(false) ~= "normal" or currentState or flag2 then
			return
		end
		showUFRRestriction(p, "gameJoin") -- inferred equivalent call
	end

	local function dispose()
		flag = true
		if currentState and currentState.promise then
			currentState.promise:cancel()
		end
		currentState = nil
		scheduleExpiryAfterEnd() -- inferred equivalent call
		fn("normal")
	end

	return {
		getPresentationState = signal,
		check = check,
		applyUFRTimeout = applyUFRTimeout,
		showPendingAcknowledgement = showPendingAcknowledgement,
		dispose = dispose,
	}
end

return createVoiceRestrictionController