local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local ScrubberBar = require(script.Parent.ScrubberBar)
local MomentContext = require(script.Parent.Parent.MomentContext)
local useMomentProgress = require(script.Parent.Parent.Hooks.useMomentProgress)
local PreviewPopover = require(script.Parent.PreviewPopover)

local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local useSignalBinding = SignalsReact.useSignalBinding

local function Scrubber(props)
	local moment = MomentContext.useMoment()

	local isHovering, setIsHovering = React.useState(false)
	local isPressed, setIsPressed = React.useState(false)
	local state, setState = React.useState(false)

	local ref = React.useRef(nil)
	local callback = React.useCallback(function(vector2: Vector2): number
		local current = ref.current
		if current == nil then
			return 0
		end

		local scrubPosition = math.clamp((vector2.X - current.AbsolutePosition.X) / current.AbsoluteSize.X, 0, 1)
		moment.store.setScrubPosition(scrubPosition)

		return scrubPosition
	end, { moment.store.setScrubPosition })

	local momentProgress = useMomentProgress()
	local signalBinding = useSignalBinding(momentProgress)
	local signalBinding2 = useSignalBinding(moment.store.getScrubPosition)

	local progress = React.joinBindings({ signalBinding2, signalBinding }):map(function(list)
		local item = list[1]
		local item2 = list[2]

		local ratio = if item ~= nil then item else item2.ratio
		return {
			time = ratio * item2.duration,
			duration = item2.duration,
			ratio = ratio,
		}
	end)

	local progressRatio = progress:map(function(value)
		return value.ratio
	end)

	return React.createElement(View, {
		tag = "size-full-300",
		LayoutOrder = props.LayoutOrder,
		stateLayer = { affordance = StateLayerAffordance.None },
		onStateChanged = function(p)
			local isHover = p == ControlState.Hover or p == ControlState.Selected
			local isPressed = p == ControlState.Pressed or p == ControlState.SelectedPressed

			setIsHovering(isHover)
			setIsPressed(isPressed)
		end,
	}, {
		DragContainer = React.createElement(View, {
			tag = "size-full",
			ZIndex = 2,
			ref = ref,
		}, {
			DragDetector = React.createElement("UIDragDetector", {
				CursorIcon = "",
				DragAxis = Vector2.new(1, 0),
				DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
				ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomScale,
				[React.Event.DragStart] = function(_, vector2: Vector2)
					setState(true)
					if moment.controller then
						moment.controller.pause(0)
					end

					callback(vector2)
				end,
				[React.Event.DragContinue] = function(_, vector2: Vector2)
					callback(vector2)
				end,
				[React.Event.DragEnd] = function(_, vector2: Vector2)
					local result = callback(vector2)
					moment.store.setScrubPosition(nil)
					setState(false)

					if moment.controller then
						moment.controller.play()
						local duration = moment.controller.getState(false).duration
						moment.controller.seek(result * duration)
					end
				end,
			}),
		}),

		ScrubberBar = React.createElement(ScrubberBar, {
			isHovering = isHovering,
			isPressed = isPressed or state,
			progressRatio = progressRatio,
		}),

		PreviewPopover = React.createElement(PreviewPopover, {
			progress = progress,
			progressRatio = progressRatio,
		}),
	})
end

return React.memo(Scrubber)