local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View

local useEffect = React.useEffect
local useMemo = React.useMemo
local useState = React.useState
local useTokens = Foundation.Hooks.useTokens
local useSignalBinding = SignalsReact.useSignalBinding
local useSignalState = SignalsReact.useSignalState

local getCaptureVideoContent = require(MomentsCreation.Capture.getCaptureVideoContent)
local sampleVideoFrames = require(MomentsCreation.Capture.sampleVideoFrames)
local useTimelineSeekController = require(MomentsCreation.Hooks.useTimelineSeekController)
local FFlagMomentsTTSScrubberDragInOverlay = require(MomentsCreation.Flags.FFlagMomentsTTSScrubberDragInOverlay)
local FFlagMomentsScrubberSeekOnRelease = require(MomentsCreation.Flags.FFlagMomentsScrubberSeekOnRelease)

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function VideoTimeline(props)
	local playback = props.playback
	local tokens = useTokens()
	local height = props.height or 50
	local interactive = props.interactive ~= nil and props.interactive

	local signalState = useSignalState(playback.getDuration)
	local signalState2 = useSignalState(playback.getRegion)

	local timelineSeekController = useTimelineSeekController(
		playback,
		props.onSeek,
		interactive,
		props.dragOnly == true
	)
	local containerRef = timelineSeekController.containerRef
	local dragDetectorRef = timelineSeekController.dragDetectorRef
	local playheadDragDetectorRef = timelineSeekController.playheadDragDetectorRef

	local state, setState = useState({})
	useEffect(function()
		if props.capture == nil or signalState <= 0 then
			return
		end
		local captureVideoContent = getCaptureVideoContent(props.capture)
		if captureVideoContent == nil and typeof(props.capture) ~= "table" then
			local success, result = pcall(Content.fromObject, props.capture)
			if success then
				captureVideoContent = result
			end
		end
		if captureVideoContent ~= nil then
			local startTime = if signalState2 ~= nil then signalState2.startTime else 0
			sampleVideoFrames(captureVideoContent, signalState, setState, startTime)
		end
	end, { props.capture, signalState, signalState2 })

	local children = useMemo(function()
		local children = {}
		for i = 1, math.max(1, math.floor(signalState)) do
			local guiObject = state[i]
			children["frame_" .. i] = React.createElement(View, {
				LayoutOrder = i,
				tag = "shrink size-full-full bg-system-neutral",
			}, {
				content = React.createElement("ImageLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ImageContent = guiObject and guiObject.Image,
					ScaleType = Enum.ScaleType.Crop,
				}),
			})
		end
		return children
	end, { signalState, state })

	local computed = useMemo(function()
		return Signals.createComputed(function(p): number
			if FFlagMomentsScrubberSeekOnRelease and timelineSeekController.getDragFraction ~= nil then
				local dragFraction = timelineSeekController.getDragFraction(p)
				if dragFraction ~= nil then
					return math.clamp(dragFraction, 0, 1)
				end
			end
			local duration = playback.getDuration(p)
			if duration <= 0 then
				return 0
			end
			return math.clamp(playback.getPosition(p) / duration, 0, 1)
		end)
	end, { playback, timelineSeekController.getDragFraction })
	local signalBinding = useSignalBinding(computed)
	local position = if props.playheadPosition ~= nil
		then UDim2.fromScale(if signalState > 0 then math.clamp(props.playheadPosition / signalState, 0, 1) else 0, 0.5)
		else signalBinding:map(function(xScale)
			return UDim2.fromScale(xScale, 0.5)
		end)

	return React.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		ref = containerRef,
	}, {
		DragDetector = if interactive
			then React.createElement("UIDragDetector", {
				DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine,
				ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomScale,
				ref = dragDetectorRef,
			})
			else nil,

		FilmStrip = React.createElement("CanvasGroup", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Medium),
			}),
			FrameLayout = React.createElement(View, {
				layout = {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, tokens.Size.Size_50),
					SortOrder = Enum.SortOrder.LayoutOrder,
				},
				tag = "size-full-full",
			}, children),
		}),

		Overlays = if props.children then React.createElement(React.Fragment, nil, props.children) else nil,

		Playhead = React.createElement(View, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = position,
			Size = UDim2.new(0, 4, 1, 20),
			ZIndex = 3,
			cornerRadius = UDim.new(0, 2),
			backgroundStyle = tokens.Color.System.Contrast,
		}),

		PlayheadDragHandle = if interactive and FFlagMomentsTTSScrubberDragInOverlay
			then React.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = position,
				Size = UDim2.new(0, 24, 1, 20),
				ZIndex = 3,
			}, {
				DragDetector = React.createElement("UIDragDetector", {
					DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine,
					ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomScale,
					ref = playheadDragDetectorRef,
				}),
			})
			else nil,
	})
end

return VideoTimeline