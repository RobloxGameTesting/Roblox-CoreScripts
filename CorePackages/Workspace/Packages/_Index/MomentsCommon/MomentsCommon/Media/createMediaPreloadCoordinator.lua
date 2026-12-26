local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Signals = require(parent.Signals)

local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local selectPreloadPolicy = require(MomentsCommon.Media.Preload.selectPreloadPolicy)
local mediaTelemetry = require(MomentsCommon.Media.Telemetry.mediaTelemetry)
local createMomentMediaController = require(MomentsCommon.Media.createMomentMediaController)
local defaultMediaNodeRegistry = require(MomentsCommon.Media.defaultMediaNodeRegistry)
local mediaNodeRegistry = require(MomentsCommon.Media.mediaNodeRegistry)
local GetFFlagMomentsRenderPostAssets = require(MomentsCommon.Flags.GetFFlagMomentsRenderPostAssets)

local createSignal = Signals.createSignal
local createEffect = Signals.createEffect

local function indexInWindow(p: number, activeIndex: number, window): boolean -- 2 equivalent calls inferred from this helper
	return p >= activeIndex - window.back and p <= activeIndex + window.forward
end

local function createMediaPreloadCoordinator(data, data2, p, audioDeviceOutput, services, options)
	local options2 = options or {}
	local fFlagMomentsRenderPostAssets = GetFFlagMomentsRenderPostAssets()
	local now = services.now or os.clock

	local registry = options2.registry or defaultMediaNodeRegistry()

	local createController = options2.createController or function(p)
		return createMomentMediaController(p, {
			services = services,
			audioDeviceOutput = audioDeviceOutput,
			registry = registry,
			parent = options2.parent,
			masterVolume = options2.masterVolume,
		})
	end

	local states = {}

	local lastMomentId

	local currentMomentId
	local flag = false

	local signal, fn = createSignal({})

	local function publishControllerMap() -- 1 equivalent call inferred from this helper
		local controllers = {}
		for k, state in states do
			controllers[k] = state.controller
		end
		fn(controllers)
	end

	local function scheduleDecodeRetry(key: string, state) -- 1 equivalent call inferred from this helper
		if state.retryScheduled or state.decodeRetries >= data2.maxDecodeRetries then
			return
		end
		state.retryScheduled = true
		task.delay(data2.decodeRetryDelayMs / 1000, function()
			state.retryScheduled = false
			if flag or states[key] ~= state or currentMomentId ~= key or not state.decoded then
				return
			end
			if not data.getPlaybackActive(false) then
				return
			end
			local readiness = state.controller.getState(false).readiness

			if readiness == "Ready" or readiness == "Failed" then
				return
			end
			state.decodeRetries += 1

			state.controller.releaseDecoder()
			state.controller.decode()
			scheduleDecodeRetry(key, state)
		end)
	end

	local getUserMuted = options2.getUserMuted

	local function applyUserMute(p, getUserMuted, momentId: string?) -- 1 equivalent call inferred from this helper
		local state = if momentId ~= nil then states[momentId] else nil
		if state == nil then
			return
		end
		local userMuted = getUserMuted(p)
		if state.userMuted ~= userMuted then
			state.controller.audio.setMasterMuted(userMuted)
			state.userMuted = userMuted
		end
	end

	local function reconcile(p2)
		local items = data.getItems(p2)
		local activeIndex = data.getActiveIndex(p2)
		local playbackActive = data.getPlaybackActive(p2)
		local canAutoPlay = data.getCanAutoPlay(p2)
		local item = items[activeIndex]
		local momentId = if item ~= nil then item.momentId else nil
		currentMomentId = momentId

		local momentIdSet = {}
		local momentIdSet2 = {}
		local dict = {}
		for k, item2 in items do
			if indexInWindow(k, activeIndex, data2.downloadWindow) then -- inferred equivalent call
				local v = fFlagMomentsRenderPostAssets and item2.resolve ~= nil and item2.resolve(p2) or item2

				momentIdSet[v.momentId] = true
				dict[v.momentId] = v
				if indexInWindow(k, activeIndex, data2.decodeWindow) then -- inferred equivalent call
					momentIdSet2[v.momentId] = true
				end
			end
		end

		local flag2 = false

		for k, state in states do
			local entry = dict[k]

			if
				not momentIdSet[k]
				or fFlagMomentsRenderPostAssets and entry ~= nil and state.sourceKey ~= entry.sourceKey
			then
				if lastMomentId == k then
					lastMomentId = nil
				end
				state.controller.dispose()
				states[k] = nil
				flag2 = true
			end
		end

		for k in momentIdSet do
			if states[k] == nil then
				local controller = createController(dict[k])
				local state = {
					controller = controller,
					sourceKey = if fFlagMomentsRenderPostAssets then dict[k].sourceKey else nil,
					active = nil,
					userMuted = nil,
					decoded = false,
					recordedTtff = false,
					decodeStartedAt = nil,
					decodeRetries = 0,
					retryScheduled = false,
				}
				states[k] = state
				flag2 = true

				task.spawn(function()
					if flag or states[k] ~= state then
						return
					end
					controller.download()

					if not flag and states[k] == state then
						scheduleDecodeRetry(k, state) -- inferred equivalent call
					end
				end)
			end
		end

		if flag2 then
			publishControllerMap() -- inferred equivalent call
		end

		for k, state in states do
			local flag3 = momentIdSet2[k] == true
			if flag3 and not state.decoded then
				state.decodeStartedAt = now()
				state.controller.decode()
				state.decoded = true
			elseif not flag3 and state.decoded then
				state.controller.releaseDecoder()
				state.decoded = false
			end
		end

		for k, state in states do
			local active = k == momentId
			if state.active ~= active then
				state.controller.setActive(active)
				state.active = active
				if getUserMuted ~= nil then
					state.userMuted = nil
				end
			end
		end

		if getUserMuted ~= nil then
			applyUserMute(p2, getUserMuted, momentId) -- inferred equivalent call
		end

		local state = if momentId ~= nil then states[momentId] else nil
		local isReady = state ~= nil and state.controller.getState(p2).readiness == "Ready"

		if lastMomentId ~= nil and lastMomentId ~= momentId then
			if states[lastMomentId] ~= nil then
				states[lastMomentId].controller.pause()
			end
			lastMomentId = nil
		end

		local isPlaying = state ~= nil and state.controller.getState(p2).isPlaying
		if isPlaying then
			lastMomentId = momentId
		end

		if playbackActive and state ~= nil and isReady then
			if canAutoPlay and lastMomentId ~= momentId then
				if lastMomentId ~= nil and states[lastMomentId] ~= nil then
					states[lastMomentId].controller.pause()
				end

				lastMomentId = momentId
				state.controller.play()

				if not state.recordedTtff then
					state.recordedTtff = true
					local decodeStartedAt = state.decodeStartedAt
					if decodeStartedAt ~= nil and momentId ~= nil then
						p.recordTimeToFirstFrame({
							momentId = momentId,
							durationSeconds = now() - decodeStartedAt,
						})
					end
				end
			end
		elseif lastMomentId ~= nil then
			if states[lastMomentId] ~= nil then
				states[lastMomentId].controller.pause()
			end
			lastMomentId = nil
		end
	end

	local effect = createEffect(function(p)
		if flag then
			return
		end
		reconcile(p)
	end)

	local function getControllerFor(key: string)
		local state = states[key]
		return if state ~= nil then state.controller else nil
	end

	local function dispose()
		if flag then
			return
		end
		flag = true
		effect()
		for _, state in states do
			state.controller.dispose()
		end
		table.clear(states)
		lastMomentId = nil
		fn({})
	end

	return {
		getControllerFor = getControllerFor,
		getControllerMap = signal,
		dispose = dispose,
	}
end

return createMediaPreloadCoordinator