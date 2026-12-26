local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Button = Foundation.Button
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View

local PlayLarge = BuilderIcons.Icon.PlayLarge
local PauseLarge = BuilderIcons.Icon.PauseLarge
local Speaker = BuilderIcons.Icon.Speaker
local SpeakerSlash = BuilderIcons.Icon.SpeakerSlash

local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState
local useSignalBinding = SignalsReact.useSignalBinding

local DragHandle = require(MomentsCreation.Components.DragHandle)
local TrimTooltip = require(MomentsCreation.Components.TrimTooltip)
local useTrimDragController = require(MomentsCreation.Hooks.useTrimDragController)
local getCaptureVideoContent = require(MomentsCreation.Capture.getCaptureVideoContent)
local sampleVideoFrames = require(MomentsCreation.Capture.sampleVideoFrames)

local EnumsDragHandle = require(MomentsCreation.Enums.DragHandle)
local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function TrimmingView(p)
	local controller = p.controller
	local preview = controller.preview
	local playback = preview.playback

	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local creationFlowStrings = useCreationFlowStrings()

	local signalState = useSignalState(controller.getSelectedCapture)
	local timeLength = useSignalState(playback.getTimeLength)
	local signalState2 = useSignalState(playback.getIsPlaying)
	local signalState3 = useSignalState(playback.getIsMuted)

	local computed = useMemo(function()
		return Signals.createComputed(function(p)
			local activeSession = controller.getActiveSession(p)
			return if activeSession ~= nil then activeSession.getDraft(p) else nil
		end)
	end, { controller })
	local signalState4 = useSignalState(computed)

	local ref = useRef(false)
	local ref2 = useRef(false)
	local activeHandle, setActiveHandle = useState(nil)

	local state, setState = useState({})
	useEffect(function()
		if signalState == nil or timeLength <= 0 then
			return
		end

		local captureVideoContent = getCaptureVideoContent(signalState)
		if captureVideoContent == nil and typeof(signalState) ~= "table" then
			local success, result = pcall(Content.fromObject, signalState)
			if success then
				captureVideoContent = result
			end
		end
		if captureVideoContent ~= nil then
			sampleVideoFrames(captureVideoContent, timeLength, setState)
		end
	end, { signalState, timeLength })

	local callback = useCallback(function(p)
		ref.current = playback.getIsPlaying(false)
		ref2.current = playback.getIsMuted(false)
		playback.setMuted(true)
		playback.pause()
		setActiveHandle(p)
	end, { playback })

	local callback2 = useCallback(function()
		if ref.current then
			playback.play()
		end
		if not ref2.current then
			playback.setMuted(false)
		end
		ref.current = false
		ref2.current = false
		setActiveHandle(nil)
	end, { playback })

	local callback3 = useCallback(function(a: number?, b: number?)
		local activeSession = controller.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		local timeLength = playback.getTimeLength(false)
		local startTime = a or draft and draft.startTime or 0
		local endTime = b or draft and draft.endTime or timeLength

		activeSession.update({
			startTime = math.clamp(startTime, 0, timeLength),
			endTime = math.clamp(endTime, 0, timeLength),
		})
		playback.seek(0)
	end, { controller, playback })

	local callback4 = useCallback(function(x: number)
		playback.seek(x * playback.getDuration(false))
	end, { playback })

	local trimDragController = useTrimDragController(
		true, callback2, callback, callback3, callback4, signalState4, timeLength
	)

	local dragContainerRef = trimDragController.dragContainerRef
	local leftHandleRef = trimDragController.leftHandleRef
	local rightHandleRef = trimDragController.rightHandleRef
	local scrubberDisplayRef = trimDragController.scrubberDisplayRef
	local scrubberRef = trimDragController.scrubberRef
	local segmentRef = trimDragController.segmentRef
	local leftHandlePosition = trimDragController.leftHandlePosition
	local rightHandlePosition = trimDragController.rightHandlePosition

	local onActivated = useCallback(function()
		controller.discardActiveTool()
	end, { controller })

	local onActivated2 = useCallback(function()
		controller.commitActiveTool()
	end, { controller })

	local onActivated3 = useCallback(function()
		playback.toggle()
	end, { playback })

	local onActivated4 = useCallback(function()
		playback.toggleMute()
	end, { playback })

	local computed2 = useMemo(function()
		return Signals.createComputed(function(p): number
			local duration = playback.getDuration(p)
			if duration <= 0 then
				return 0
			end
			return math.clamp(playback.getPosition(p) / duration, 0, 1)
		end)
	end, { playback })
	local signalBinding = useSignalBinding(computed2)

	local computed3 = useMemo(function()
		return Signals.createComputed(function(p)
			return `{string.format("%.1f", math.max(0, playback.getPosition(p)))} / {string.format(
				"%.1f",
				playback.getDuration(p)
			)}`
		end)
	end, { playback })
	local text = useSignalBinding(computed3)

	local children = useMemo(function()
		local children = {}
		for i = 1, math.floor(timeLength) do
			local guiObject = state[i]
			children["frame_" .. i] = React.createElement(
				View,
				{ tag = "shrink size-full-full bg-system-neutral" },
				{
					content = React.createElement("ImageLabel", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						ImageContent = guiObject and guiObject.Image,
						ScaleType = Enum.ScaleType.Crop,
					}),
				}
			)
		end
		return children
	end, { timeLength, state })

	return React.createElement(View, {
		LayoutOrder = p.layoutOrder,
		tag = "col align-x-center align-y-bottom gap-large position-bottom-center anchor-bottom-center size-full-0 auto-y",
		padding = {
			top = UDim.new(0, tokens.Padding.Small),
			bottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Small)),
			left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
			right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
		},
	}, {
		Nav = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row flex-x-between align-x-center align-y-center gap-small size-full-0 auto-y" },
			{
				BackButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 1,
					text = creationFlowStrings.GeneralCtaBack,
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = onActivated,
					size = Foundation.Enums.InputSize.Medium,
				}),

				DoneButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 2,
					text = creationFlowStrings.GeneralCtaDone,
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = onActivated2,
					size = Foundation.Enums.InputSize.Medium,
				}),
			}
		),

		Trimmer = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "size-full-1000 padding-x-small", ZIndex = 2 },
			{
				PaddedContainer = React.createElement(View, {
					ref = dragContainerRef,
					tag = "size-full-full padding-x-medium",
					ZIndex = 2,
				}, {
					TrimmerBar = React.createElement(
						View,
						{ tag = "size-full" },
						{
							TrimTooltip = React.createElement(TrimTooltip, {
								activeHandle = activeHandle,
								leftHandlePosition = leftHandlePosition,
								rightHandlePosition = rightHandlePosition,
								timeLength = timeLength,
							}),

							LeftHandle = React.createElement(DragHandle, {
								anchorPoint = Vector2.new(1, 0.5),
								position = leftHandlePosition:map(function(xScale)
									return UDim2.fromScale(xScale, 0.5)
								end),
								dragDetectorRef = leftHandleRef,
							}),

							RightHandle = React.createElement(DragHandle, {
								anchorPoint = Vector2.new(0, 0.5),
								isFlipped = true,
								position = rightHandlePosition:map(function(xScale)
									return UDim2.fromScale(xScale, 0.5)
								end),
								dragDetectorRef = rightHandleRef,
							}),

							Outline = React.createElement(View, {
								Position = leftHandlePosition:map(function(xScale)
									return UDim2.fromScale(xScale, 0.5)
								end),
								Size = React.joinBindings({
									leftHandlePosition = leftHandlePosition,
									rightHandlePosition = rightHandlePosition,
								}):map(function(value)
									return UDim2.fromScale(value.rightHandlePosition - value.leftHandlePosition, 1)
								end),
								tag = "anchor-center-left",
								ZIndex = 2,
								stroke = {
									Color = tokens.Color.System.Contrast.Color3,
									Transparency = tokens.Color.System.Contrast.Transparency,
									Thickness = tokens.Stroke.Thicker,
								},
							}, {
								Scrubber = React.createElement(View, {
									ref = scrubberDisplayRef,
									Visible = not activeHandle or activeHandle == EnumsDragHandle.Scrubber,
									tag = "anchor-center-center size-100-1400 radius-circle bg-system-contrast",
									Position = signalBinding:map(function(xScale)
										return UDim2.fromScale(xScale, 0.5)
									end),
								}, {
									DragDetector = React.createElement("UIDragDetector", {
										DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine,
										ref = scrubberRef,
										ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomScale,
									}),
								}),

								DragDetector = React.createElement("UIDragDetector", {
									DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine,
									ref = segmentRef,
									ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomScale,
								}),
							}),

							ShadowBlockLeft = React.createElement(View, {
								backgroundStyle = tokens.Color.Extended.Black.Black_50,
								Size = leftHandlePosition:map(function(xScale)
									return UDim2.fromScale(xScale, 1)
								end),
								tag = "position-center-left anchor-center-left",
								ZIndex = 0,
							}),

							ShadowBlockRight = React.createElement(View, {
								backgroundStyle = tokens.Color.Extended.Black.Black_50,
								Size = rightHandlePosition:map(function(value)
									return UDim2.fromScale(1 - value, 1)
								end),
								tag = "position-center-right anchor-center-right",
								ZIndex = 0,
							}),
						}
					),
				}),

				Timeline = React.createElement(View, {
					tag = "size-full-full radius-medium bg-surface-100",
					ZIndex = 1,
					stroke = {
						Color = tokens.Color.Surface.Surface_100.Color3,
						Transparency = tokens.Color.Surface.Surface_100.Transparency,
						Thickness = tokens.Stroke.Thicker,
					},
				}, {
					TimelineBar = React.createElement(View, {
						layout = {
							FillDirection = Enum.FillDirection.Horizontal,
							Padding = UDim.new(0, tokens.Size.Size_50),
							SortOrder = Enum.SortOrder.LayoutOrder,
						},
						tag = "size-full-full padding-x-medium",
					}, children),
				}),
			}
		),

		VideoControls = React.createElement(
			View,
			{ LayoutOrder = 3, tag = "row flex-x-between align-x-center align-y-center gap-small size-full-0 auto-y" },
			{
				PlaybackToggle = React.createElement(IconButton, {
					LayoutOrder = 1,
					icon = if signalState2 then PauseLarge else PlayLarge,
					onActivated = onActivated3,
					size = Foundation.Enums.InputSize.Medium,
				}),

				DurationDisplay = React.createElement(Text, {
					LayoutOrder = 2,
					tag = "auto-xy text-label-medium content-default",
					Text = text,
				}),

				MuteToggle = React.createElement(IconButton, {
					LayoutOrder = 3,
					icon = if signalState3 then SpeakerSlash else Speaker,
					onActivated = onActivated4,
					size = Foundation.Enums.InputSize.Medium,
				}),
			}
		),
	})
end

return TrimmingView