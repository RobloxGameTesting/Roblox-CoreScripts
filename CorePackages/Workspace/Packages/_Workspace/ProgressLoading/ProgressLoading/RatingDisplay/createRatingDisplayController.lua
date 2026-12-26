local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local Signals = require(parent.Signals)
local DataHydrationTypes = require(parent.DataHydration.DataHydrationTypes)
local ExperienceGuidelines = require(parent.DataHydration.ExperienceGuidelines)

local FFlagDataHydrationAccountResetGeneration = require(parent.DataHydration.FFlagDataHydrationAccountResetGeneration)

local FIntGameJoinRatingDisplayDurationMs = require(ProgressLoading.Flags.FIntGameJoinRatingDisplayDurationMs)
local FIntGameJoinRatingResolveWaitMs = require(ProgressLoading.Flags.FIntGameJoinRatingResolveWaitMs)
local FFlagIarcRejoinSkipMatureHold = require(ProgressLoading.Flags.FFlagIarcRejoinSkipMatureHold)
local FFlagIarcRejoinCheckRatingChange = require(ProgressLoading.Flags.FFlagIarcRejoinCheckRatingChange)
local RatingDisplayControllerTypes = require(script.Parent.RatingDisplayControllerTypes)

local function isShowable(displayRating): boolean -- 2 equivalent calls inferred from this helper
	return displayRating.sourceType == "RATING_SOURCE_TYPE_RA"
		and type(displayRating.rating) == "string"
		and displayRating.rating ~= ""
end

local function requiresHold(p): boolean -- 4 equivalent calls inferred from this helper
	return p.tier == "RATING_TIER_MATURE"
end

local function getDefaultUserId()
	local localPlayer = game:GetService("Players").LocalPlayer
	if localPlayer then
		return localPlayer.UserId
	end
	local success, result = pcall(function()
		return game:GetService("AppStorageService"):GetItem("UserId")
	end)
	return success and tonumber(result) or 0
end

local function createRatingDisplayController(p, data)
	local getAndFetchRatingDisplay, accountResetGeneration

	if data and data.getAndFetchRatingDisplay then
		getAndFetchRatingDisplay = data.getAndFetchRatingDisplay
		accountResetGeneration = data.getAccountResetGeneration
	else
		local experienceGuidelinesStore = ExperienceGuidelines.getExperienceGuidelinesStore()
		getAndFetchRatingDisplay = experienceGuidelinesStore.getAndFetchRatingDisplay
		accountResetGeneration = experienceGuidelinesStore.getRatingDisplayAccountResetGeneration
	end
	local userId = if data and data.getUserId then data.getUserId else getDefaultUserId

	local fn = if data and data.getNowSec
		then data.getNowSec
		else function(): number
			return os.time()
		end
	local FIntGameJoinRatingDisplayDurationMs2 = FIntGameJoinRatingDisplayDurationMs
	local FIntGameJoinRatingResolveWaitMs2 = FIntGameJoinRatingResolveWaitMs

	local signal, fn2 = Signals.createSignal(p.showedMaturityRating and "Suppressed" or "Resolving")

	local signal2, fn3 = Signals.createSignal(nil)
	local signal3, fn4 = Signals.createSignal(false)

	local signal4, fn5 = Signals.createSignal(false)

	local computed = Signals.createComputed(function(p)
		local result = signal2(p)
		return if result then result.displayRating else nil
	end)
	local computed2 = Signals.createComputed(function(p)
		if FFlagIarcRejoinSkipMatureHold then
			local result = signal2(p)
			return result ~= nil and requiresHold(result.displayRating) and not result.skipHold -- inferred equivalent call
		end
		local result = computed(p)
		return result ~= nil and requiresHold(result) -- inferred equivalent call
	end)
	local computed3 = Signals.createComputed(function(p)
		local result = signal(p)
		if result == "Resolving" then
			return signal3(p) or signal4(p)
		elseif result == "WaitingForPresentation" or result == "Displaying" then
			return not computed2(p) or signal4(p)
		end
		return true
	end)

	local flag = false
	local flag2 = false
	local flag3 = false
	local lastUniverseId
	local startTime
	local thread
	local thread2

	local function cancel(thread: thread?) -- 3 equivalent calls inferred from this helper
		if thread then
			task.cancel(thread)
		end
		return nil
	end

	local function fingerprintRating(displayRating) -- 2 equivalent calls inferred from this helper
		local success, result = pcall(function()
			return require(script.Parent.RejoinHistory).fingerprint(displayRating)
		end)
		return if success then result else nil
	end

	local function recordRejoin(universeId: number, p: string) -- 2 equivalent calls inferred from this helper
		local success, result = pcall(function()
			return require(script.Parent.RejoinHistory).record(userId(), universeId, p, fn())
		end)
		if not success or not result then
			local LoadingScreenTelemetry = require(ProgressLoading.LoadingScreenTelemetry)
			LoadingScreenTelemetry.countRatingRejoinRecordFailed()
		end
	end

	local function evaluateRejoin(universeId: number, rejoinFingerprint: string)
		local success, result = pcall(function()
			return require(script.Parent.RejoinHistory).evaluate(
				userId(),
				universeId,
				rejoinFingerprint,
				fn(),
				not FFlagIarcRejoinCheckRatingChange
			)
		end)
		return if success then result else { skip = false, reason = "StorageError" }
	end

	local function reportPresented()
		if flag or signal(false) ~= "WaitingForPresentation" then
			return
		end
		startTime = os.clock()
		fn2("Displaying")
		thread = task.delay(FIntGameJoinRatingDisplayDurationMs2 / 1000, function()
			thread = nil
			if FFlagIarcRejoinSkipMatureHold then
				local result = signal2(false)
				if result and result.rejoinFingerprint then
					recordRejoin(result.universeId, result.rejoinFingerprint) -- inferred equivalent call
				end
			end
			fn2("Complete")
		end)
	end

	local effect
	if p.showedMaturityRating and FFlagIarcRejoinSkipMatureHold then
		local lastUniverseId2
		effect = Signals.createEffect(function(p2)
			local universeId = p.getUniverseId(p2)
			if universeId <= 0 or universeId == lastUniverseId2 then
				return
			end
			if FFlagDataHydrationAccountResetGeneration and accountResetGeneration then
				accountResetGeneration(p2)
			end
			local fetchRatingDisplay = getAndFetchRatingDisplay(universeId)
			if fetchRatingDisplay.status(p2) ~= "Ready" then
				return
			end
			lastUniverseId2 = universeId
			local data = fetchRatingDisplay.data(p2)
			local displayRating = if data then data.displayRating else nil
			if displayRating and isShowable(displayRating) and requiresHold(displayRating) then -- inferred equivalent call
				local fingerprintRating2 = fingerprintRating(displayRating) -- inferred equivalent call
				if fingerprintRating2 then
					recordRejoin(universeId, fingerprintRating2) -- inferred equivalent call
				end
			end
		end)
	elseif not p.showedMaturityRating then
		effect = Signals.createEffect(function(p2)
			local universeId = p.getUniverseId(p2)
			if universeId <= 0 then
				return
			end
			if lastUniverseId ~= nil then
				if lastUniverseId == universeId then
					return
				end
				lastUniverseId = nil
				thread = cancel(thread) -- inferred equivalent call
				startTime = nil
				fn3(nil)
				fn2("Resolving")
				if flag3 then
					fn5(true)
				end
			end

			if FFlagDataHydrationAccountResetGeneration and accountResetGeneration then
				accountResetGeneration(p2)
			end
			local fetchRatingDisplay = getAndFetchRatingDisplay(universeId)
			local status = fetchRatingDisplay.status(p2)
			local isFailed = status == "Failed"
			fn4(isFailed)
			if isFailed and flag2 then
				fn5(true)
			end
			if status ~= "Ready" then
				return
			end
			lastUniverseId = universeId
			local data = fetchRatingDisplay.data(p2)
			local displayRating = if data then data.displayRating else nil
			if displayRating and isShowable(displayRating) then -- inferred equivalent call
				local state = { universeId = universeId, displayRating = displayRating }
				if FFlagIarcRejoinSkipMatureHold and requiresHold(displayRating) then -- inferred equivalent call
					local rejoinFingerprint = fingerprintRating(displayRating) -- inferred equivalent call
					local rejoin = if rejoinFingerprint then evaluateRejoin(universeId, rejoinFingerprint) else nil
					if rejoin then
						local LoadingScreenTelemetry = require(ProgressLoading.LoadingScreenTelemetry)
						LoadingScreenTelemetry.countRatingRejoinEvaluated(rejoin)
						state.skipHold = rejoin.skip
					end
					state.rejoinFingerprint = rejoinFingerprint
				end
				fn3(state)
				fn2("WaitingForPresentation")
			else
				fn2("Suppressed")
			end
		end)
	end

	local function stop(p) -- 2 equivalent calls inferred from this helper
		flag = true
		if effect then
			effect()
			effect = nil
		end
		thread = cancel(thread) -- inferred equivalent call
		thread2 = cancel(thread2) -- inferred equivalent call
		if p then
			fn2(p)
		end
	end

	return {
		getPhase = signal,
		getDisplayRating = computed,
		getRequiresHold = computed2,
		getCanDismiss = computed3,
		getRemainingMs = function()
			local result = signal(false)
			if result == "WaitingForPresentation" then
				return FIntGameJoinRatingDisplayDurationMs2
			elseif result == "Displaying" and startTime then
				return math.max(0, FIntGameJoinRatingDisplayDurationMs2 - (os.clock() - startTime) * 1000)
			end
			return 0
		end,
		setLoadingReady = function()
			if flag or flag2 then
				return
			end
			flag2 = true
			if signal3(false) then
				fn5(true)
				return
			end
			thread2 = task.delay(FIntGameJoinRatingResolveWaitMs2 / 1000, function()
				thread2 = nil
				flag3 = true
				if signal(false) == "Resolving" then
					fn5(true)
				end
			end)
		end,
		reportPresented = reportPresented,
		abort = function()
			local result = signal(false)
			stop(if result == "Complete" or result == "Suppressed" then nil else "Aborted") -- inferred equivalent call
		end,
		destroy = function()
			stop() -- inferred equivalent call
		end,
	}
end

return createRatingDisplayController