local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local mediaNodeRegistry = require(MomentsCommon.Media.mediaNodeRegistry)
local getFitSize = require(MomentsCommon.Utils.getFitSize)
local FFlagMomentsPreloadVideoPlayerInstance = require(MomentsCommon.Flags.FFlagMomentsPreloadVideoPlayerInstance)
local FFlagMomentsVideoPermissionContextFix = require(MomentsCommon.Flags.FFlagMomentsVideoPermissionContextFix)
local FFlagMomentsVideoLoadAsyncLoadingFix = require(MomentsCommon.Flags.FFlagMomentsVideoLoadAsyncLoadingFix)
local FFlagMomentsOptimisticProfilePending = require(parent.SharedFlags).FFlagMomentsOptimisticProfilePending

local useSignalState = SignalsReact.useSignalState
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local signal = createSignal(Enum.ScaleType.Crop)

local function VideoSurface(props)
	local signalState = useSignalState(props.getItemSize)

	local getResolution = props.getResolution
	local computed = React.useMemo(function()
		return createComputed(function(p)
			return getResolution(p)
		end)
	end, { getResolution })
	local signalState2 = useSignalState(computed)
	local signalState3 = useSignalState(props.getScaleType or signal)

	local size = UDim2.fromScale(1, 1)
	local scaleType = Enum.ScaleType.Stretch
	if signalState3 ~= Enum.ScaleType.Fit then
		scaleType = Enum.ScaleType.Crop
	elseif signalState2 ~= nil and signalState2.X > 0 and signalState2.Y > 0 then
		size = getFitSize(signalState, signalState2)
	end

	return React.createElement("VideoDisplay", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = size,
		BackgroundTransparency = 1,
		ScaleType = scaleType,
		ZIndex = props.zIndex,
		ref = props.setSurface,
	}, {
		Corner = if props.cornerRadius ~= nil
			then React.createElement("UICorner", {
				CornerRadius = UDim.new(0, props.cornerRadius),
			})
			elseif props.surfaceCornerRadius ~= nil
			then React.createElement("UICorner", { CornerRadius = props.surfaceCornerRadius })
			else nil,
	})
end

local function defaultObserveLoaded(instance)
	return {
		getIsLoaded = function()
			return instance.IsLoaded
		end,
		connect = function(callback)
			local isLoadedChangedConnection = instance:GetPropertyChangedSignal("IsLoaded"):Connect(function()
				callback(instance.IsLoaded)
			end)
			return function()
				isLoadedChangedConnection:Disconnect()
			end
		end,
	}
end

local function createVideoNode(data, data2)
	local id = data.id
	local content = data.content
	local currentContent = content
	if FFlagMomentsVideoPermissionContextFix then
		currentContent = data.preloadContent or content
	end

	local signal, fn = createSignal(data.region)
	local parent = data.parent
	local zIndex = data.zIndex or 0
	local cornerRadius = data.cornerRadius

	local runService = data2.runService
	local contentProvider = data2.contentProvider

	local observeLoaded = data2.observeLoaded or defaultObserveLoaded

	local loadVideo = data2.loadVideo or function(object)
		return object:LoadAsync()
	end

	local function getRegionStart() -- 5 equivalent calls inferred from this helper
		local result = signal(false)
		return if result ~= nil then result.startTime else 0
	end

	local signal2, fn2 = createSignal(false)
	local signal3, fn3 = createSignal(false)
	local signal4, fn4 = createSignal(false)

	local signal5, fn5 = createSignal(false)

	local signal6, fn6 = createSignal(nil)
	local signal7, fn7 = createSignal(nil)
	local signal8, fn8 = createSignal(0)
	local signal9, fn9 = createSignal(0)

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
		local result = signal(p)
		if result ~= nil then
			return result.endTime - result.startTime
		end
		return signal8(p)
	end)

	local currentVideoPlayer
	local currentWire
	local lastSurface
	local connections = {}
	local v
	local fn10
	local renderSteppedConnection
	local currentLooping = false
	local debounce = false
	local flag = false
	local flag2 = false
	local debounce2 = false
	local flag3 = false
	local flag4 = false
	local currentValue
	local flag5 = false
	local flag6 = false

	local count = 0
	local flag7 = false

	local function regionEnd() -- 3 equivalent calls inferred from this helper
		local result = signal(false)
		return if result ~= nil then result.endTime else signal8(false)
	end

	local function applyLoopingMode() -- 3 equivalent calls inferred from this helper
		local currentVideoPlayer2 = currentVideoPlayer
		if not currentVideoPlayer2 then
			return
		end
		local result = signal(false)
		local result2 = signal8(false)
		local looping = result == nil or result2 > 0 and result.startTime <= 0.05 and result.endTime >= result2 - 0.05
		currentLooping = looping
		currentVideoPlayer2.Looping = looping
	end

	local function ensureWire() -- 2 equivalent calls inferred from this helper
		local sourceInstance = currentVideoPlayer
		local targetInstance = lastSurface
		if not debounce or not sourceInstance or not targetInstance or currentWire then
			return
		end

		local wire = Instance.new("Wire")
		wire.SourceInstance = sourceInstance
		wire.TargetInstance = targetInstance
		wire.Parent = sourceInstance
		currentWire = wire
	end

	local function tearWire() -- 3 equivalent calls inferred from this helper
		if currentWire then
			currentWire:Destroy()
			currentWire = nil
		end
	end

	local function onStep()
		local currentVideoPlayer2 = currentVideoPlayer
		if not currentVideoPlayer2 then
			return
		end
		local regionStart = getRegionStart() -- inferred equivalent call
		local timePosition = currentVideoPlayer2.TimePosition
		if not currentLooping and timePosition >= regionEnd() - 0.05 then -- inferred equivalent call
			timePosition = regionStart
			currentVideoPlayer2.TimePosition = regionStart
		end
		fn9(timePosition - regionStart)
	end

	local function startPlaybackLoop() -- 2 equivalent calls inferred from this helper
		if renderSteppedConnection then
			return
		end
		renderSteppedConnection = runService.RenderStepped:Connect(onStep)
	end

	local function stopPlaybackLoop() -- 3 equivalent calls inferred from this helper
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end

	local function startPlayerPlaybackIfReady()
		local currentVideoPlayer2 = currentVideoPlayer

		if
			not flag4
			or signal4(false)
			or not debounce
			or currentVideoPlayer2 == nil
			or FFlagMomentsPreloadVideoPlayerInstance and not flag3 and not signal5(false)
		then
			return
		end
		currentVideoPlayer2:Play()
		fn4(true)
		startPlaybackLoop() -- inferred equivalent call
	end

	local function assets()
		return { currentContent }
	end

	local function createPlayer() -- 2 equivalent calls inferred from this helper
		local videoPlayer = Instance.new("VideoPlayer")
		videoPlayer.Name = "VideoPlayer"
		videoPlayer.Looping = false
		videoPlayer.InternalVideoUsage = Enum.InternalVideoUsage.WatchPage
		videoPlayer.VideoContent = content
		if FFlagMomentsPreloadVideoPlayerInstance then
			videoPlayer.TimePosition = getRegionStart() -- inferred equivalent call
		end
		videoPlayer.Parent = parent
		currentVideoPlayer = videoPlayer
		return videoPlayer
	end

	local function runLoad(p, p2, flag8: boolean)
		if flag7 or currentVideoPlayer ~= p or not debounce then
			return
		end
		local success, result = pcall(loadVideo, p)
		if flag7 or currentVideoPlayer ~= p or not debounce then
			return
		end
		if not success then
			fn6(`video load errored: {tostring(result)}`)
			return
		end

		if result == Enum.AssetFetchStatus.Success then
			flag3 = true
			fn5(p2.getIsLoaded())
			fn6(nil)
			startPlayerPlaybackIfReady()
		elseif FFlagMomentsVideoLoadAsyncLoadingFix and result == Enum.AssetFetchStatus.Loading and not flag8 then
			fn5(p2.getIsLoaded())
			if flag and not flag2 then
				flag6 = true
			else
				runLoad(p, p2, true)
			end
		else
			fn6(`video load failed: {result.Name}`)
		end
	end

	local function startLoadIfReady()
		local thisInstance = currentVideoPlayer
		local thisValue = v
		if flag7 or not debounce or debounce2 or thisInstance == nil or thisValue == nil then
			return
		end

		if FFlagMomentsPreloadVideoPlayerInstance and flag and not flag2 and not flag5 then
			if currentValue == nil then
				currentValue = thisValue

				task.delay(2, function()
					if currentValue ~= thisValue then
						return
					end
					currentValue = nil
					if flag7 or not debounce or currentVideoPlayer ~= thisInstance or v ~= thisValue then
						return
					end
					flag5 = true
					startLoadIfReady()
				end)
			end
			return
		end
		currentValue = nil
		debounce2 = true
		flag3 = false

		task.spawn(runLoad, thisInstance, thisValue, false)
	end

	local function download()
		local thisCount = count
		if FFlagMomentsPreloadVideoPlayerInstance then
			local v2 = currentVideoPlayer or createPlayer() -- inferred equivalent call
			flag = true

			pcall(function()
				contentProvider:PreloadAsync({ v2 })
			end)
			if flag7 or thisCount ~= count or currentVideoPlayer ~= v2 then
				return
			end
			flag2 = true
			if FFlagMomentsVideoLoadAsyncLoadingFix and flag6 then
				flag6 = false
				local v3 = v
				if debounce and v3 ~= nil and not v3.getIsLoaded() then
					task.spawn(runLoad, v2, v3, true)
				end
			end
		elseif not FFlagMomentsOptimisticProfilePending or currentContent.Uri ~= nil then
			contentProvider:PreloadAsync({ currentContent.Uri })
		end
		if flag7 or thisCount ~= count then
			return
		end
		fn2(true)
		startLoadIfReady()
	end

	local function decode()
		if flag7 or debounce then
			return
		end
		fn6(nil)
		local sound = currentVideoPlayer or createPlayer() -- inferred equivalent call
		local result = observeLoaded(sound)
		v = result
		fn5(result.getIsLoaded())
		fn10 = result.connect(function(p)
			fn5(p)
			if p then
				startPlayerPlaybackIfReady()
			end
		end)

		local function readResolution() -- 1 equivalent call inferred from this helper
			local resolution = sound.Resolution
			fn7(if resolution.X > 0 and resolution.Y > 0 then resolution else nil)
		end
		readResolution() -- inferred equivalent call
		table.insert(connections, sound:GetPropertyChangedSignal("Resolution"):Connect(readResolution))

		fn8(sound.TimeLength)
		table.insert(
			connections,
			sound:GetPropertyChangedSignal("TimeLength"):Connect(function()
				fn8(sound.TimeLength)
				applyLoopingMode() -- inferred equivalent call
			end)
		)

		debounce = true
		applyLoopingMode() -- inferred equivalent call
		ensureWire() -- inferred equivalent call
		startLoadIfReady()
		fn3(true)
	end

	local function releaseDecoder()
		local previousVideoPlayer = currentVideoPlayer
		if not previousVideoPlayer or not debounce then
			return
		end

		debounce = false
		currentValue = nil
		flag6 = false
		flag4 = false
		stopPlaybackLoop() -- inferred equivalent call
		fn4(false)
		tearWire() -- inferred equivalent call

		if fn10 then
			fn10()
			fn10 = nil
		end
		v = nil
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)

		local v2 = FFlagMomentsPreloadVideoPlayerInstance and flag and not flag2 and not debounce2
		if not v2 then
			currentVideoPlayer = nil
			previousVideoPlayer:Destroy()
		end
		debounce2 = false
		flag3 = false

		fn3(false)
		fn5(false)
		fn6(nil)
		fn9(0)
	end

	local function play()
		local currentVideoPlayer2 = currentVideoPlayer
		if not currentVideoPlayer2 or not debounce then
			return
		end

		currentVideoPlayer2.TimePosition = getRegionStart() -- inferred equivalent call
		fn9(0)
		if FFlagMomentsPreloadVideoPlayerInstance then
			flag4 = true
			startPlayerPlaybackIfReady()
			return
		end
		currentVideoPlayer2:Play()
		fn4(true)
		startPlaybackLoop() -- inferred equivalent call
	end

	local function pause()
		local currentVideoPlayer2 = currentVideoPlayer
		if FFlagMomentsPreloadVideoPlayerInstance then
			flag4 = false
		end
		if not currentVideoPlayer2 or not debounce then
			return
		end
		if FFlagMomentsPreloadVideoPlayerInstance then
			if signal4(false) then
				currentVideoPlayer2:Pause()
			end
		else
			currentVideoPlayer2:Pause()
		end
		fn4(false)
		stopPlaybackLoop() -- inferred equivalent call
	end

	local function seek(x: number)
		local currentVideoPlayer2 = currentVideoPlayer
		if not currentVideoPlayer2 then
			return
		end
		local regionStart = getRegionStart() -- inferred equivalent call
		local timePosition = math.clamp(regionStart + x, regionStart, regionEnd()) -- inferred equivalent call
		currentVideoPlayer2.TimePosition = timePosition
		fn9(timePosition - regionStart)
	end

	local function setRegion(region)
		fn(region)
		applyLoopingMode() -- inferred equivalent call
		local currentVideoPlayer2 = currentVideoPlayer
		if currentVideoPlayer2 ~= nil then
			local regionStart = getRegionStart() -- inferred equivalent call
			local timePosition = math.clamp(currentVideoPlayer2.TimePosition, regionStart, regionEnd()) -- inferred equivalent call
			currentVideoPlayer2.TimePosition = timePosition
			fn9(timePosition - regionStart)
		end
	end

	local function getAudioSource()
		local audioSource = currentVideoPlayer
		assert(audioSource and debounce, "createVideoNode: getAudioSource() requires decode() first")
		return audioSource
	end

	local function isPlaybackReady()
		return not FFlagMomentsPreloadVideoPlayerInstance or signal5(false)
	end

	local function setSurface(surface)
		if surface == lastSurface then
			return
		end
		tearWire() -- inferred equivalent call
		lastSurface = surface
		ensureWire() -- inferred equivalent call
	end

	local function render(props)
		return React.createElement(VideoSurface, {
			getItemSize = props.getItemSize,
			getResolution = props.getResolution,
			getScaleType = props.getScaleType,
			setSurface = props.setSurface,
			zIndex = zIndex,
			cornerRadius = cornerRadius,
			surfaceCornerRadius = props.cornerRadius,
		})
	end

	local function dispose()
		if flag7 then
			return
		end
		flag7 = true
		count += 1
		debounce = false
		currentValue = nil
		flag6 = false
		debounce2 = false
		flag3 = false
		flag4 = false
		stopPlaybackLoop() -- inferred equivalent call
		tearWire() -- inferred equivalent call

		if fn10 then
			fn10()
			fn10 = nil
		end
		v = nil
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		if currentVideoPlayer then
			currentVideoPlayer:Destroy()
			currentVideoPlayer = nil
		end

		lastSurface = nil
	end

	return {
		id = id,
		kind = "video",
		usesDecoder = true,
		zIndex = zIndex,
		audioStem = { stemId = id, defaultVolume = 1 },

		assets = assets,
		download = download,
		decode = decode,
		releaseDecoder = releaseDecoder,
		getResourceLevel = computed,
		getAudioSource = getAudioSource,
		render = render,
		play = play,
		pause = pause,
		seek = seek,
		setRegion = setRegion,
		dispose = dispose,
		getIsLoaded = signal5,
		getFailureReason = signal6,
		getResolution = signal7,
		getTimeLength = signal8,
		getDuration = computed2,
		getPosition = signal9,
		isPlaybackReady = isPlaybackReady,
		setSurface = setSurface,
	}
end

return {
	kind = "video",
	create = createVideoNode,
}