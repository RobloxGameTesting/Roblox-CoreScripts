local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local MomentsTypes = require(parent.MomentsTypes)
local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local createAudioGraph = require(MomentsCommon.Media.createAudioGraph)
local mediaRoot = require(MomentsCommon.Media.mediaRoot)
local mediaNodeRegistry = require(MomentsCommon.Media.mediaNodeRegistry)
local defaultMediaNodeRegistry = require(MomentsCommon.Media.defaultMediaNodeRegistry)
local preloadConstants = require(MomentsCommon.Media.Preload.preloadConstants)
local FFlagMomentsVideoPermissionContextFix = require(MomentsCommon.Flags.FFlagMomentsVideoPermissionContextFix)
local FFlagMomentsOptimisticProfilePending = require(parent.SharedFlags).FFlagMomentsOptimisticProfilePending
local FFlagMomentsRenderAvatarPostsInFeed = require(parent.SharedFlags).FFlagMomentsRenderAvatarPostsInFeed

local createVideoNode = require(MomentsCommon.Media.Nodes.createVideoNode)
local createScreenshotNode = require(MomentsCommon.Media.Nodes.createScreenshotNode)
local createMusicNode = require(MomentsCommon.Media.Nodes.createMusicNode)
local createTtsNode = require(MomentsCommon.Media.Nodes.createTtsNode)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local GetFFlagMomentsStickerButton = require(MomentsCommon.Flags.GetFFlagMomentsStickerButton)

local loopEpsilonSeconds = preloadConstants.loopEpsilonSeconds

local function createMomentMediaController(data, data2)
	local services = data2.services
	local registry = data2.registry or defaultMediaNodeRegistry()
	local isVideo = data.captureType == Enum.CaptureType.Video

	local edits = data.edits

	local ttsAudios = if edits ~= nil then edits.ttsAudios else nil

	local enableDucking = false
	if ttsAudios ~= nil then
		for _, ttsAudio in ttsAudios do
			if ttsAudio.assetId ~= nil then
				enableDucking = true
				break
			end
		end
	end
	local localTts = data.localTts
	if localTts ~= nil then
		enableDucking = true
	end

	local result = mediaRoot(data.momentId, data2.parent)
	local folder = result.folder
	local audioGraph = createAudioGraph(folder, data2.audioDeviceOutput, {
		masterVolume = data2.masterVolume,
		enableDucking = enableDucking,
	})

	local nodes = {}
	local nodesById = {}

	local function addNode(node) -- 7 equivalent calls inferred from this helper
		table.insert(nodes, node)
		nodesById[node.id] = node
	end

	local v
	local v2
	if isVideo then
		local result2 = registry.create("video", {
			id = "video",
			kind = "video",
			content = data.content,
			preloadContent = if FFlagMomentsVideoPermissionContextFix then data.preloadContent else nil,

			region = if edits ~= nil then edits.trim else nil,
			parent = folder,
			zIndex = 0,

			cornerRadius = data.cornerRadius,
		}, services)
		v = result2
		addNode(result2) -- inferred equivalent call
	else
		local result2 = registry.create("screenshot", {
			id = "screenshot",
			kind = "screenshot",
			image =
				if FFlagMomentsRenderAvatarPostsInFeed and data.isExternalBase == true then nil else data.content.Uri,
			imageContent = if FFlagMomentsRenderAvatarPostsInFeed and data.isExternalBase == true or FFlagMomentsOptimisticProfilePending
				then data.content
				else nil,

			poster = if data.posterContent ~= nil then data.posterContent.Uri else nil,
			posterContent = if FFlagMomentsOptimisticProfilePending then data.posterContent else nil,
			parent = folder,
		}, services)
		v2 = result2
		addNode(result2) -- inferred equivalent call
	end

	local v3
	if edits ~= nil and edits.music ~= nil then
		local result2 = registry.create("music", {
			id = "music",
			kind = "music",
			assetId = edits.music.assetId,
			startTime = edits.music.startTime,
			parent = folder,
		}, services)
		v3 = result2
		addNode(result2) -- inferred equivalent call
	end
	local flag = v3 ~= nil

	local list = {}
	if ttsAudios ~= nil then
		for i, ttsAudio in ttsAudios do
			if ttsAudio.assetId ~= nil then
				local result2 = registry.create("tts", {
					id = `tts:{i - 1}`,
					kind = "tts",
					assetId = ttsAudio.assetId,
					assetAccessContext = ttsAudio.assetAccessContext,
					startTime = ttsAudio.startTime,
					parent = folder,
				}, services)
				table.insert(list, result2)
				addNode(result2) -- inferred equivalent call
			end
		end
	end

	if localTts ~= nil then
		local result2 = registry.create("tts", {
			id = `tts:{#list}`,
			kind = "tts",
			text = localTts.text,
			voiceId = localTts.voiceId,
			startTime = localTts.startTime,
			parent = folder,
		}, services)
		table.insert(list, result2)
		addNode(result2) -- inferred equivalent call
	end

	if edits ~= nil and edits.textOverlays ~= nil then
		for i, overlay in edits.textOverlays do
			local id = `text:{i - 1}`
			addNode(registry.create("text", { -- inferred equivalent call
				id = id,
				kind = "text",
				overlay = overlay,
			}, services))
		end
	end

	if GetFFlagMomentsStickerButton() and edits ~= nil and edits.stickerOverlays ~= nil then
		for i, overlay in edits.stickerOverlays do
			local id = `sticker:{i - 1}`
			addNode(registry.create("sticker", { -- inferred equivalent call
				id = id,
				kind = "sticker",
				overlay = overlay,
			}, services))
		end
	end

	local list2 = {}
	for _, node in nodes do
		if node.usesDecoder then
			table.insert(list2, node)
		end
	end

	local list3 = {}
	for _, node in nodes do
		local render = node.render
		if render ~= nil then
			table.insert(list3, {
				id = node.id,
				zIndex = node.zIndex or 0,
				render = render,
			})
		end
	end
	table.sort(list3, function(a, b)
		return a.zIndex < b.zIndex
	end)

	local signal = createSignal(list3)

	local stemsByStemId = {}
	local function addStem(item) -- 2 equivalent calls inferred from this helper
		local audioStem = item.audioStem
		local getAudioSource = item.getAudioSource
		if audioStem == nil or getAudioSource == nil or stemsByStemId[audioStem.stemId] ~= nil then
			return
		end
		stemsByStemId[audioStem.stemId] = audioGraph.addStem(
			audioStem.stemId,
			getAudioSource(),
			audioStem.defaultVolume,
			audioStem.role
		)
	end
	local function removeStem(item) -- 1 equivalent call inferred from this helper
		local audioStem = item.audioStem
		if audioStem == nil then
			return
		end
		local stem = stemsByStemId[audioStem.stemId]
		if stem ~= nil then
			stem()
			stemsByStemId[audioStem.stemId] = nil
		end
	end

	for _, node in nodes do
		if node.getAudioSource ~= nil and not node.usesDecoder then
			addStem(node) -- inferred equivalent call
		end
	end

	local signal2, fn = createSignal(false)
	local signal3, fn2 = createSignal(false)
	local signal4, fn3 = createSignal(false)
	local signal5, fn4 = createSignal("Loading")
	local signal6, fn5 = createSignal(nil)

	local signal7, fn6 = createSignal(0)

	local signal8, fn7 = createSignal(false)

	local flag2 = false

	local clamped

	local getPosition = if v ~= nil then v.getPosition else v2.getPosition

	local computed = createComputed(function(p): string
		if signal4(p) then
			return "Playing"
		elseif signal3(p) then
			return "Decoded"
		elseif signal2(p) then
			return "Downloaded"
		end
		return "Idle"
	end)

	local computed2 = createComputed(function(p)
		local readiness
		local resolution
		local duration, timeLength, failureReason

		if v ~= nil then
			local failureReason2 = v.getFailureReason(p)
			readiness = failureReason2 ~= nil and "Failed"
				or v.getIsLoaded(p) and "Ready"
				or (signal3(p) or signal2(p)) and "Loading"
				or "Idle"

			failureReason = failureReason2
			resolution = v.getResolution(p)
			duration = v.getDuration(p)
			timeLength = v.getTimeLength(p)
		else
			local v4 = v2
			if FFlagMomentsRenderAvatarPostsInFeed and data.isExternalBase == true then
				readiness = signal5(p)
				failureReason = signal6(p)
			else
				local failureReason2 = v4.getFailureReason(p)
				readiness = failureReason2 ~= nil and "Failed" or v4.getIsImageLoaded(p) and "Ready" or "Loading"

				failureReason = failureReason2
			end
			duration = v4.getDuration()
			timeLength = v4.getDuration()
		end

		return {
			readiness = readiness,
			resolution = resolution,
			duration = duration,
			timeLength = timeLength,
			isPlaying = signal4(p),
			isMuted = signal8(p),
			failureReason = failureReason,
		}
	end, Cryo.Dictionary.equals)

	local renderSteppedConnection
	local position = 0
	local function startRealignLoop() -- 1 equivalent call inferred from this helper
		if renderSteppedConnection ~= nil or v3 == nil and #list == 0 then
			return
		end
		position = getPosition(false)
		renderSteppedConnection = services.runService.RenderStepped:Connect(function()
			if flag2 then
				return
			end
			local position2 = getPosition(false)
			if position2 < position - loopEpsilonSeconds then
				if v3 ~= nil then
					v3.realignToRegionStart()
				end
				for _, item in list do
					item.realignToRegionStart()
				end
			end
			for _, item in list do
				item.syncToClock(position2)
			end
			position = position2
		end)
	end
	local function stopRealignLoop() -- 2 equivalent calls inferred from this helper
		if renderSteppedConnection ~= nil then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end

	local function download()
		if flag2 then
			return
		end

		for _, node in nodes do
			node.download()
		end

		if flag2 then
			return
		end
		fn(true)
	end

	local function decode()
		if flag2 then
			return
		end

		for _, item in list2 do
			local decode2 = item.decode
			if decode2 ~= nil then
				decode2()
			end
			addStem(item) -- inferred equivalent call
		end

		if flag and stemsByStemId.video ~= nil then
			audioGraph.setMuted("video", true)
		end
		fn2(true)
	end

	local function releaseDecoder()
		if flag2 then
			return
		end
		for _, item in list2 do
			removeStem(item) -- inferred equivalent call

			local releaseDecoder2 = item.releaseDecoder
			if releaseDecoder2 ~= nil then
				releaseDecoder2()
			end
		end
		fn2(false)
		fn3(false)
	end

	local function isVideoReadyForPlayback() -- 2 equivalent calls inferred from this helper
		return v == nil or v.isPlaybackReady()
	end

	local function play()
		if flag2 or not isVideoReadyForPlayback() then -- inferred equivalent call
			return
		end

		local v = clamped
		clamped = nil

		if v3 ~= nil then
			v3.realignToRegionStart()
		end
		for _, item in list do
			item.realignToRegionStart()
		end

		if v2 ~= nil then
			v2.seek(0)
		end
		for _, node in nodes do
			local nodePlay = node.play
			if nodePlay ~= nil then
				nodePlay()
			end
		end

		if v ~= nil and v > 0 then
			for _, node in nodes do
				local seek = node.seek
				if seek ~= nil then
					seek(v)
				end
			end
		end

		for _, item in list do
			item.syncToClock(getPosition(false))
		end
		fn3(true)
		startRealignLoop() -- inferred equivalent call
	end

	local function pauseAndRemember(x: number)
		if flag2 then
			return
		end
		if v ~= nil then
			clamped = math.max(0, getPosition(false) - x)
		end
		for _, node in nodes do
			local pause = node.pause
			if pause ~= nil then
				pause()
			end
		end
		fn3(false)
		stopRealignLoop() -- inferred equivalent call
	end

	local function pause(value: number?)
		pauseAndRemember(value or 2)
	end

	local function toggle()
		if flag2 then
			return
		end

		if not signal4(false) and not isVideoReadyForPlayback() then -- inferred equivalent call
			return
		end
		if signal4(false) then
			pauseAndRemember(0)
		else
			play()
		end

		fn6(signal7(false) + 1)
	end

	local function seek(p: number)
		if flag2 then
			return
		end
		if signal4(false) then
			local duration = computed2(false).duration
			if duration > 0 and duration <= p then
				p = 0
			end
		end
		for _, node in nodes do
			local nodeSeek = node.seek
			if nodeSeek ~= nil then
				nodeSeek(p)
			end
		end
	end

	local function setRegion(region)
		if flag2 then
			return
		end
		if v ~= nil then
			v.setRegion(region)
		end
	end

	local function setMasterMuted(masterMuted: boolean) -- 1 equivalent call inferred from this helper
		if flag2 then
			return
		end
		audioGraph.setMasterMuted(masterMuted)
		fn7(masterMuted)
	end

	local function setActive(active: boolean)
		if active then
			clamped = nil
		end
		setMasterMuted(not active) -- inferred equivalent call
	end

	local function setExternalBaseReadiness(kind, externalBaseReadiness: string?)
		if flag2 or not FFlagMomentsRenderAvatarPostsInFeed or data.isExternalBase ~= true then
			return
		end
		fn5(if kind == "Failed" then externalBaseReadiness else nil)
		fn4(kind)
	end

	local function setSurface(key: string, surface)
		if flag2 then
			return
		end
		local node = nodesById[key]
		if node ~= nil and node.setSurface ~= nil then
			node.setSurface(surface)
		end
	end

	local function dispose()
		if flag2 then
			return
		end
		flag2 = true
		stopRealignLoop() -- inferred equivalent call

		for _, node in nodes do
			node.dispose()
		end
		audioGraph.dispose()
		result.dispose()
	end

	local function getVideoPreviewSource()
		if not isVideo then
			return nil
		end
		return {
			content = data.content,
			region = if edits ~= nil then edits.trim else nil,
		}
	end

	local function getHasVideoPreview(): boolean
		return isVideo
	end

	return {
		getState = computed2,
		getPosition = getPosition,
		getUserToggleNonce = signal7,
		getVisualLayers = signal,
		getResourceLevel = computed,
		audio = {
			setVolume = function(p: string, volume: number)
				if not flag2 then
					audioGraph.setVolume(p, volume)
				end
			end,
			setMuted = function(p: string, muted: boolean)
				if not flag2 then
					audioGraph.setMuted(p, muted)
				end
			end,
			setMasterMuted = setMasterMuted,
		},

		download = download,
		decode = decode,
		releaseDecoder = releaseDecoder,
		play = play,
		pause = pause,
		toggle = toggle,
		seek = seek,
		setRegion = setRegion,
		setActive = setActive,
		setExternalBaseReadiness = setExternalBaseReadiness,
		setSurface = setSurface,
		getVideoPreviewSource = getVideoPreviewSource,
		getHasVideoPreview = getHasVideoPreview,
		dispose = dispose,
	}
end

return createMomentMediaController