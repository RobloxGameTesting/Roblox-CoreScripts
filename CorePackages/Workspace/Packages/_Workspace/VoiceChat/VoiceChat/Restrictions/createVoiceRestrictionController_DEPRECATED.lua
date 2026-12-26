local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent

local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local function createVoiceRestrictionController_DEPRECATED(data)
	local signal, fn = Signals.createSignal("normal")

	local count = 0
	local flag = false
	local currentValue
	local currentKind
	local flag2 = false
	local thread

	local function cancelExpiry() -- 5 equivalent calls inferred from this helper
		if thread then
			task.cancel(thread)
			thread = nil
		end
	end

	local function expireRestriction() -- 2 equivalent calls inferred from this helper
		if flag then
			return
		end
		cancelExpiry() -- inferred equivalent call

		count += 1
		fn("hiddenUntilRejoin")
	end

	local function scheduleExpiry(p)
		cancelExpiry() -- inferred equivalent call

		local bannedUntil = p.bannedUntil
		if not bannedUntil then
			return
		end

		local timeLeft = bannedUntil.Seconds - DateTime.now().UnixTimestamp
		if timeLeft <= 0 then
			return
		end

		thread = task.delay(timeLeft, function()
			thread = nil
			expireRestriction() -- inferred equivalent call
		end)
	end

	local function runCheck(kind: string, p, callback)
		local v = p
		if not v or v.banReason == nil then
			v = data.getSettings()
		end

		if not callback() then
			return
		end

		if not v then
			data.onError("SettingsUnavailable")
			return
		end

		if not v.isBanned then
			if kind == "micTap" then
				cancelExpiry() -- inferred equivalent call
				fn("hiddenUntilRejoin")
			else
				data.onError("PlayerModeratedBadState")
			end

			return
		end

		fn("restricted")
		scheduleExpiry(v)

		local informedOfBan = kind == "gameJoin" and data.getInformedOfBan()
		if not callback() then
			return
		end

		if informedOfBan == false then
			data.showLegacyRestriction(v, kind, callback)
		elseif flag2 then
			data.showLegacyRestriction(v, "micTap", callback)
		elseif informedOfBan == nil then
			data.onError("InformedOfBanUnavailable")
		end
	end

	local function check(kind: string, p)
		if flag then
			return Promise.resolve()
		end

		if kind == "expiry" then
			expireRestriction() -- inferred equivalent call
			return Promise.resolve()
		end

		if kind == "micTap" and currentValue then
			if currentKind == "gameJoin" then
				flag2 = true
			end
			return currentValue
		end

		if kind == "gameJoin" or kind == "removedFromVoice" then
			cancelExpiry() -- inferred equivalent call
		end

		flag2 = false
		count += 1
		local thisCount = count
		local function isCurrent(): boolean -- 1 equivalent call inferred from this helper
			return not flag and count == thisCount
		end

		if kind ~= "micTap" then
			fn("restricted")
		end

		local result = Promise.defer(function(callback)
			runCheck(kind, p, isCurrent)
			callback()
		end):catch(function()
			if isCurrent() then -- inferred equivalent call
				data.onError("RestrictionRequestFailed")
			end
		end)

		currentValue = result
		currentKind = kind
		result:finally(function()
			if currentValue == result then
				currentValue = nil
				currentKind = nil
				flag2 = false
			end
		end)

		return result
	end

	local function dispose()
		flag = true
		count += 1

		if currentValue then
			currentValue:cancel()
			currentValue = nil
			currentKind = nil
			flag2 = false
		end
		cancelExpiry() -- inferred equivalent call

		fn("normal")
	end

	return {
		getPresentationState = signal,
		check = check,
		dispose = dispose,
	}
end

return createVoiceRestrictionController_DEPRECATED