local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local SignalsReact = require(parent.SignalsReact)
local MomentsCommon = require(parent.MomentsCommon)

local previewPopoverMath = require(script.Parent.previewPopoverMath)
local useMomentProgress = require(script.Parent.Parent.Hooks.useMomentProgress)
local useVideoScrubPreview = require(script.Parent.useVideoScrubPreview)
local MomentContext = require(script.Parent.Parent.MomentContext)
local TimeLabel = require(script.Parent.TimeLabel)
local VideoPreview = require(script.Parent.VideoPreview)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local useScreenSize = MomentsCommon.Hooks.useScreenSize
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useSignalState = SignalsReact.useSignalState

local SCRUB_FADE_SECONDS = MomentContext.SCRUB_FADE_SECONDS

local function PreviewPopover(props)
	local tokens = useTokens()
	local moment = MomentContext.useMoment()
	local screenSize = useScreenSize()
	local deviceInsets = useDeviceInsets()
	local nextOrder = ReactUtils.createNextOrder()

	local controller = moment.controller
	local signalState = useSignalState(moment.store.getIsScrubbing)

	local videoPreviewSource = React.useMemo(function()
		return if controller ~= nil then controller.getVideoPreviewSource() else nil
	end, { controller })
	local preview = useVideoScrubPreview(videoPreviewSource, signalState, moment.store.getScrubPosition)

	local state, setState = React.useState(false)
	React.useEffect(function()
		if signalState then
			setState(true)
			return
		end
		local flag = false
		task.delay(SCRUB_FADE_SECONDS, function()
			if not flag then
				setState(false)
			end
		end)
		return function()
			flag = true
		end
	end, { signalState })

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local state2, setState2 = React.useBinding({ position = 0, width = 0 })

	local state3, setState3 = React.useBinding(0)

	React.useEffect(function()
		local current = ref.current
		if current == nil then
			return
		end

		local function update() -- 1 equivalent call inferred from this helper
			setState2({
				position = current.AbsolutePosition.X,
				width = current.AbsoluteSize.X,
			})
		end
		update() -- inferred equivalent call

		local absolutePositionChangedConnection = current:GetPropertyChangedSignal("AbsolutePosition"):Connect(update)
		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
		return function()
			absolutePositionChangedConnection:Disconnect()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, {})

	React.useEffect(function()
		local current = ref2.current
		if current == nil then
			return
		end

		local function update() -- 1 equivalent call inferred from this helper
			setState3(current.AbsoluteSize.X)
		end
		update() -- inferred equivalent call

		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { state })

	local size_100 = tokens.Size.Size_100

	local joinedBindings = React.joinBindings({ props.progressRatio, state2, state3 })
	local position = joinedBindings:map(function(list): UDim2
		local ratio = list[1]
		local item = list[2]
		local popoverWidth = list[3]

		local centerOffsetX = previewPopoverMath.getCenterOffsetX({
			ratio = ratio,
			containerPosition = item.position,
			containerWidth = item.width,
			popoverWidth = popoverWidth,
			screenWidth = screenSize.X,
			insetLeft = deviceInsets.left,
			insetRight = deviceInsets.right,
			margin = size_100,
		})

		return UDim2.new(0, centerOffsetX, 0, -tokens.Size.Size_600)
	end)

	return React.createElement(View, {
		tag = "size-full",
		ref = ref,
	}, {
		MovingContainer = if state
			then React.createElement(View, {
				tag = "col align-x-center gap-medium anchor-bottom-center auto-xy",
				ref = ref2,
				Position = position,
			}, {
				VideoPreview = if controller ~= nil and controller.getHasVideoPreview()
					then React.createElement(VideoPreview, {
						preview = preview,
						animationRatio = moment.animationRatio,
						LayoutOrder = nextOrder(),
					})
					else nil,

				TimeLabel = React.createElement(TimeLabel, {
					progress = props.progress,
					animationRatio = moment.animationRatio,
					LayoutOrder = nextOrder(),
				}),
			})
			else nil,
	})
end

return React.memo(PreviewPopover)