local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local RunService = game:GetService("RunService")

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)

local Icon = Foundation.Icon
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local MomentsCommon = require(parent.MomentsCommon)
local getCropSize = MomentsCommon.Utils.getCropSize
local getFitSize = MomentsCommon.Utils.getFitSize

local Constants = require(MomentsCreation.Constants)
local getCaptureContent = require(MomentsCreation.Capture.getCaptureContent)
local getCaptureVideoContent = require(MomentsCreation.Capture.getCaptureVideoContent)
local useCreationMusicSync = require(MomentsCreation.Hooks.useCreationMusicSync)
local GetFFlagMomentsTTSAudioOverlay = require(MomentsCreation.Flags.GetFFlagMomentsTTSAudioOverlay)
local getTtsDuckScalar = require(MomentsCreation.Audio.getTtsDuckScalar)
local fadeVolume = require(MomentsCreation.Audio.fadeVolume)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function VideoPreviewSurface(props)
	local preview = props.preview
	local capture = props.capture
	local timeLength = props.timeLength
	local ref = React.useRef(nil)

	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(Vector2.new(0, 0))

	local state3, setState3 = React.useState(preview.playback.getRegion(false))
	React.useEffect(function()
		return Signals.createEffect(function(p)
			setState3(preview.playback.getRegion(p))
		end)
	end, { preview })

	local v = if state3 ~= nil then math.max(0, state3.endTime - state3.startTime) else timeLength

	local creationMusicSync = useCreationMusicSync(preview, v, props.ttsAudio)
	local audio = creationMusicSync.audio
	local music = creationMusicSync.music
	local userMuted = creationMusicSync.userMuted
	local isDucking = creationMusicSync.isDucking

	local ref2 = React.useRef(nil)
	React.useEffect(function()
		function ref2.current()
			if music ~= nil then
				audio.timeline.seek(0)
			end
		end
	end, { audio.timeline.seek, music })

	React.useEffect(function()
		local current = ref.current
		if current == nil then
			return
		end
		if not GetFFlagMomentsTTSAudioOverlay then
			current.Volume = if music ~= nil or userMuted then 0 else 1
			return
		end
		if music ~= nil or userMuted then
			fadeVolume(current, 0, true)
		else
			fadeVolume(
				current,
				if isDucking then 1 * getTtsDuckScalar() else 1
			)
		end
	end, { music, userMuted, isDucking })

	React.useEffect(function()
		local current = ref.current
		if current == nil then
			return
		end

		if typeof(capture) == "table" then
			local captureVideoContent = getCaptureVideoContent(capture)
			if captureVideoContent ~= nil then
				current.Video = captureVideoContent.Uri
			end
		else
			local success, result = pcall(Content.fromObject, capture)
			if success and result then
				current.VideoContent = result
			end
		end
		current.Looped = true

		preview.setDuration(timeLength)
		preview.setTimeLength(timeLength)
		preview.setReadiness("Ready")

		local flag = false

		preview.bindEngine({
			play = function()
				current.Playing = true
			end,
			pause = function()
				current.Playing = false
			end,
			seek = function(timePosition: number)
				current.TimePosition = timePosition
			end,
		})

		local connections = {
			current.Loaded:Connect(function()
				flag = true
				if current.TimeLength > 0 then
					preview.setDuration(current.TimeLength)
					preview.setTimeLength(current.TimeLength)
				end
				current.Playing = true
				preview.setIsPlaying(true)
			end),
			current.Played:Connect(function()
				flag = true
				preview.setIsPlaying(true)
			end),
			current.Paused:Connect(function()
				if flag then
					preview.setIsPlaying(false)
				end
			end),

			RunService.RenderStepped:Connect(function()
				preview.setPosition(current.TimePosition)

				local region = preview.playback.getRegion(false)
				if region == nil then
					return
				end
				local timePosition = current.TimePosition

				if timePosition >= region.endTime - 0.05 or timePosition < region.startTime - 0.05 then
					current.TimePosition = region.startTime
					if ref2.current ~= nil then
						ref2.current()
					end
				end
			end),
		}

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
			preview.bindEngine(nil)
		end
	end, { preview, capture, timeLength })

	return React.createElement(View, {
		tag = "size-full",
		ClipsDescendants = true,
		onAbsoluteSizeChanged = function(guiObject)
			setState(guiObject.AbsoluteSize)
		end,
	}, {
		Media = React.createElement("VideoFrame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			InternalVideoUsage = Enum.InternalVideoUsage.WatchPage,
			Looped = true,
			Position = UDim2.fromScale(0.5, 0.5),
			Size =
				if props.scaleType == Enum.ScaleType.Fit then getFitSize(state, state2) else getCropSize(state, state2),
			Visible = state2.X > 0 and state2.Y > 0,
			ref = ref,
			[React.Change.Resolution] = function(p)
				setState2(p.Resolution)
				if props.onResolutionChanged ~= nil then
					props.onResolutionChanged(p.Resolution)
				end
			end,
		}),

		Overlay = React.createElement(
			View,
			{ tag = "size-full", ZIndex = 2 },
			props.children
		),
	})
end

local function ScreenshotPreviewSurface(props)
	local preview = props.preview
	local capture = props.capture

	local creationMusicSync = useCreationMusicSync(preview, Constants.ScreenshotMusicDuration, props.ttsAudio)
	local music = creationMusicSync.music

	local elapsed = creationMusicSync.audio.timeline.elapsed

	React.useEffect(function()
		preview.bindEngine(nil)
		preview.setDuration(Constants.ScreenshotMusicDuration)
		preview.setTimeLength(Constants.ScreenshotMusicDuration)
		preview.setPosition(0)
		preview.setReadiness("Ready")
	end, { preview, capture })

	React.useEffect(function()
		preview.setPosition(if music ~= nil then math.clamp(elapsed, 0, Constants.ScreenshotMusicDuration) else 0)
	end, { preview, music, elapsed })

	return React.createElement(View, {
		tag = "size-full",
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
	}, {
		Overlay = React.createElement(React.Fragment, {}, props.children),

		Media = React.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			ImageContent = getCaptureContent(props.capture),
			ScaleType = props.scaleType,
			Size = UDim2.fromScale(1, 1),
		}),
	})
end

local function CaptureView(props)
	local tokens = useTokens()

	local capture, setCapture = React.useState(props.preview.getCapture(false))
	React.useEffect(function()
		local preview = props.preview

		local thread
		local currentCapture
		local flag = false

		local function onWindowElapsed()
			if flag then
				flag = false
				local previousCapture = currentCapture
				currentCapture = nil
				setCapture(previousCapture)
				thread = task.delay(0.2, onWindowElapsed)
			else
				thread = nil
			end
		end

		local effect = Signals.createEffect(function(p)
			local capture = preview.getCapture(p)
			if thread == nil then
				setCapture(capture)
				thread = task.delay(0.2, onWindowElapsed)
			else
				currentCapture = capture
				flag = true
			end
		end)

		return function()
			if thread ~= nil then
				task.cancel(thread)
				thread = nil
			end
			effect()
		end
	end, { props.preview })

	if capture == nil then
		return React.createElement(View, {
			tag = "size-full radius-large bg-shift-200",
			onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		}, {
			EmptyState = React.createElement(Icon, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				name = BuilderIcons.Icon.Image,
				Position = UDim2.fromScale(0.5, 0.5),
				size = tokens.Size.Size_1200,
				style = tokens.Color.Shift.Shift_400,
			}),
		})
	end

	if capture.CaptureType == Enum.CaptureType.Video then
		return React.createElement(View, {
			tag = "size-full",
			onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		}, {
			Preview = React.createElement(VideoPreviewSurface, {
				preview = props.preview,
				capture = capture,
				scaleType = props.scaleType,
				timeLength = capture.TimeLength or 0,
				onResolutionChanged = props.onResolutionChanged,
				ttsAudio = props.ttsAudio,
			}, props.children),
		})
	end

	return React.createElement(ScreenshotPreviewSurface, {
		preview = props.preview,
		capture = capture,
		scaleType = props.scaleType,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		ttsAudio = props.ttsAudio,
	}, props.children)
end

return CaptureView