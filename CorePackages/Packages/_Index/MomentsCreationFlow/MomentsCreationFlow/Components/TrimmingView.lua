local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local VideoService = game:GetService("VideoService")

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Button = Foundation.Button
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View

local PlayLarge = BuilderIcons.Icon.PlayLarge
local PauseLarge = BuilderIcons.Icon.PauseLarge
local Speaker = BuilderIcons.Icon.Speaker
local SpeakerSlash = BuilderIcons.Icon.SpeakerSlash

local DragHandle = require(MomentsCreationFlow.Components.DragHandle)
local TrimTooltip = require(MomentsCreationFlow.Components.TrimTooltip)

local useCallback = React.useCallback
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens
local useTrimDragController = require(MomentsCreationFlow.Hooks.useTrimDragController)

local CreationFlowContext = require(MomentsCreationFlow.Context.CreationFlowContext)
local getContentFromCapture = require(MomentsCreationFlow.Utils.getContentFromCapture)

local EnumsDragHandle = require(MomentsCreationFlow.Enums.DragHandle)

local CreationFlowLocalization = require(MomentsCreationFlow.Enums.CreationFlowLocalization)

local function TrimmingView(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local creationFlow = React.useContext(CreationFlowContext)

	local ref = React.useRef(false)
	local ref2 = React.useRef(false)
	local activeHandle, setActiveHandle = React.useState(nil)

	local ref3 = React.useRef(nil)
	local content = getContentFromCapture(props.selectedCapture)

	local state, setState = React.useState({})
	React.useEffect(function()
		task.spawn(function()
			local success, result = pcall(function()
				ref3.current = VideoService:CreateVideoSamplerAsync(content)
			end)

			if success then
				local list = {}
				for i = 0, math.floor(props.playbackController.timeline.timeLength) - 1 do
					table.insert(list, i)
				end

				setState(ref3.current:GetSamplesAtTimesAsync(list))
			else
				warn("Failed to create VideoSampler:", result)
			end
		end)
	end, { props.selectedCapture })

	local callback = useCallback(function(p)
		ref.current = props.playbackController.playback.isPlaying
		ref2.current = props.playbackController.volume.isMuted
		props.playbackController.volume.mute()
		props.playbackController.playback.pause()
		setActiveHandle(p)
	end, { props.playbackController.playback.isPlaying, props.playbackController.volume.isMuted })

	local callback2 = useCallback(function()
		if ref.current then
			props.playbackController.playback.play()
		end
		if not ref2.current then
			props.playbackController.volume.unmute()
		end
		ref.current = false
		ref2.current = false
		setActiveHandle(nil)
	end, {})

	local callback3 = useCallback(function(a: number?, b: number?)
		local value = a or props.trimEdit and props.trimEdit.startTime or 0

		local value2 = b or props.trimEdit and props.trimEdit.endTime or props.playbackController.timeline.timeLength

		local startTime = math.clamp(value, 0, props.playbackController.timeline.timeLength)
		local endTime = math.clamp(value2, 0, props.playbackController.timeline.timeLength)

		props.onTrimUpdate({
			startTime = startTime,
			endTime = endTime,
		})

		props.playbackController.timeline.seek(0)
	end, {
		props.onTrimUpdate,
		props.trimEdit,
		props.playbackController.timeline.timeLength,
	})

	local callback4 = useCallback(function(x: number)
		props.playbackController.timeline.seek(x * props.playbackController.timeline.duration)
	end, { props.playbackController.timeline.seek, props.playbackController.timeline.duration })

	local trimDragController = useTrimDragController(
		true,
		callback2,
		callback,
		callback3,
		callback4,
		props.trimEdit,
		props.playbackController.timeline.timeLength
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
		if props.onTrimDiscard then
			props.onTrimDiscard()
		end
	end, { props.onTrimDiscard })

	local onActivated2 = useCallback(function()
		if props.onTrimSave then
			props.onTrimSave()
		end
	end, { props.onTrimSave })

	local onActivated3 = useCallback(function()
		props.playbackController.playback.toggle()
	end, { props.playbackController })

	local onActivated4 = useCallback(function()
		props.playbackController.volume.toggle()
	end, { props.playbackController })

	local children = React.useMemo(function()
		local children = {}
		for i = 1, math.floor(props.playbackController.timeline.timeLength) do
			children[i] = React.createElement(
				View,
				{ tag = "size-full-full bg-system-neutral shrink" },
				{
					content = React.createElement("ImageLabel", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						ImageContent = state[i] and state[i].Image,
						ScaleType = Enum.ScaleType.Crop,
					}),
				}
			)
		end
		return children
	end, { props.playbackController.timeline.timeLength, state })

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "align-x-center auto-y align-y-bottom anchor-bottom-center col gap-large position-bottom-center size-full-0",
	}, {
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tokens.Padding.Small),
			PaddingBottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Small)),
			PaddingLeft = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
			PaddingRight = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
		}),

		Nav = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "align-x-center align-y-center auto-y gap-small row size-full-0 flex-x-between" },
			{
				BackButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 1,
					text = creationFlow.getLocalization(CreationFlowLocalization.GeneralCtaBack),
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = onActivated,
					size = Foundation.Enums.InputSize.Medium,
				}),

				DoneButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 2,
					text = creationFlow.getLocalization(CreationFlowLocalization.GeneralCtaDone),
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = onActivated2,
					size = Foundation.Enums.InputSize.Medium,
				}),
			}
		),

		Trimmer = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "padding-x-small size-full-1000", ZIndex = 2 },
			{
				PaddedContainer = React.createElement(View, {
					ref = dragContainerRef,
					tag = "padding-x-medium size-full-full",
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
								timeLength = props.playbackController.timeline.timeLength,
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
								}):map(function(value): UDim2
									local leftHandlePosition = value.leftHandlePosition
									local rightHandlePosition = value.rightHandlePosition
									return UDim2.fromScale(rightHandlePosition - leftHandlePosition, 1)
								end),
								tag = "anchor-center-left",
								ZIndex = 2,
							}, {
								OutlineStroke = React.createElement("UIStroke", {
									ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
									Color = tokens.Color.System.Contrast.Color3,
									Transparency = tokens.Color.System.Contrast.Transparency,
									Thickness = tokens.Stroke.Thicker,
								}),

								Scrubber = if not activeHandle or activeHandle == EnumsDragHandle.Scrubber
									then React.createElement(View, {
										ref = scrubberDisplayRef,
										tag = "anchor-center-center bg-system-contrast size-100-1400 radius-circle",
										Position = UDim2.fromScale(
											props.playbackController.timeline.elapsed
												/ props.playbackController.timeline.duration,
											0.5
										),
									}, {
										DragDetector = React.createElement("UIDragDetector", {
											DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine,
											ref = scrubberRef,
											ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomScale,
										}),
									})
									else nil,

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
								tag = "anchor-center-left position-center-left",
								ZIndex = 0,
							}),

							ShadowBlockRight = React.createElement(View, {
								backgroundStyle = tokens.Color.Extended.Black.Black_50,
								Size = rightHandlePosition:map(function(value)
									return UDim2.fromScale(1 - value, 1)
								end),
								tag = "anchor-center-right position-center-right",
								ZIndex = 0,
							}),
						}
					),
				}),

				Timeline = React.createElement(
					View,
					{ tag = "bg-surface-100 radius-medium size-full-full", ZIndex = 1 },
					{
						OutlineStroke = React.createElement("UIStroke", {
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							Color = tokens.Color.Surface.Surface_100.Color3,
							Transparency = tokens.Color.Surface.Surface_100.Transparency,
							Thickness = tokens.Stroke.Thicker,
						}),

						TimelineBar = React.createElement(View, {
							layout = {
								Padding = UDim.new(0, tokens.Size.Size_50),
							},
							tag = "padding-x-medium size-full-full row",
						}, children),
					}
				),
			}
		),

		VideoControls = React.createElement(
			View,
			{ LayoutOrder = 3, tag = "align-x-center align-y-center auto-y gap-small row size-full-0 flex-x-between" },
			{
				PlaybackToggle = React.createElement(IconButton, {
					LayoutOrder = 1,
					icon = props.playbackController.playback.isPlaying and PauseLarge or PlayLarge,
					onActivated = onActivated3,
					size = Foundation.Enums.InputSize.Medium,
				}),

				DurationDisplay = React.createElement(Text, {
					LayoutOrder = 2,
					tag = "auto-xy text-label-medium content-default",
					Text = `{string.format("%.1f", math.max(0, props.playbackController.timeline.elapsed))} / {string.format(
						"%.1f",
						props.playbackController.timeline.duration
					)}`,
				}),

				MuteToggle = React.createElement(IconButton, {
					LayoutOrder = 3,
					icon = props.playbackController.volume.isMuted and SpeakerSlash or Speaker,
					onActivated = onActivated4,
					size = Foundation.Enums.InputSize.Medium,
				}),
			}
		),
	})
end

return TrimmingView