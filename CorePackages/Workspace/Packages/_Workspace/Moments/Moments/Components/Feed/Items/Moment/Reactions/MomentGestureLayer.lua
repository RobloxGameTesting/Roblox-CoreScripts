local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View
local useSignalState = SignalsReact.useSignalState

local MomentContext = require(script.Parent.Parent.MomentContext)
local useMomentGestures = require(script.Parent.useMomentGestures)
local useReactionCommit = require(script.Parent.useReactionCommit)

local function MomentGestureLayer(props)
	local moment = MomentContext.useMoment()
	local controller = moment.controller
	local store = moment.store
	local reactionCommit = useReactionCommit()

	local signalState = useSignalState(store.getIsModerated)
	local signalState2 = useSignalState(store.getIsScrubbing)

	local onSingleTapConfirmed = React.useCallback(function()
		if controller ~= nil then
			controller.toggle()
		end
	end, { controller })

	local onDoubleTap = React.useCallback(function(vector2: Vector2)
		reactionCommit("doubleTap", vector2, nil)
	end, { reactionCommit })

	local momentGestures = useMomentGestures(not signalState and not signalState2, {
		onSingleTapConfirmed = onSingleTapConfirmed,
		onDoubleTap = onDoubleTap,
	})

	return React.createElement(View, {
		ref = momentGestures.ref,
		tag = "size-full",
		Active = true,
		BackgroundTransparency = 1,

		ZIndex = props.ZIndex,
	})
end

return React.memo(MomentGestureLayer)