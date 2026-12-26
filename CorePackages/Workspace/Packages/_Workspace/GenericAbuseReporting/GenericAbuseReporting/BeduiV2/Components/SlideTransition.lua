local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local SlideTransitionContext = require(GenericAbuseReporting.BeduiV2.Components.SlideTransitionContext)
local View = Foundation.View

local v = {
	stiffness = 400,
	damping = 40,
	mass = 1,
	restingPositionLimit = 0.5,
	restingVelocityLimit = 0.1,
}

local nodeTypeSet = {
	inExpChatSelection = true,
	inExpSceneSelection = true,
}

local function SlidePane(props)
	return React.createElement(View, {
		tag = "size-full",
		Position = props.position,
		testId = props.withInputSink and "SlideTransitionOutgoing" or "SlideTransitionIncoming",
	}, {
		Content = React.createElement(
			View,
			{ tag = "col size-full" },
			{ Page = props.content }
		),
		InputSink = if props.withInputSink
			then React.createElement("TextButton", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0, 0),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Selectable = false,
				Active = true,
				ZIndex = 100,
				[React.Tag] = "data-testid=SlideTransitionInputSink",
			})
			else nil,
	})
end

local function SlideTransition(props)
	local v2 = nodeTypeSet[props.nodeType] or false

	local state, setState = React.useState(false)
	local state2, setState2 = React.useBinding(false)

	local ref = React.useRef({
		prevNodeId = nil,
		prevContent = nil,
		outgoing = nil,
		direction = "forward",
		needsAnimationStart = false,
		needsAnimationCancel = false,
		transitionId = 0,
		springId = 0,
	})

	local callback = React.useCallback(function()
		local current = ref.current
		if current.springId ~= current.transitionId then
			return
		end
		current.outgoing = nil
		setState(false)
		setState2(false)
	end, {})

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(1, callback)

	local current = ref.current

	if current.prevNodeId ~= nil and current.prevNodeId ~= props.nodeId then
		local hasDirection = props.direction ~= nil
		if not v2 and current.prevContent and hasDirection then
			current.outgoing = { nodeId = current.prevNodeId, content = current.prevContent }
			current.direction = props.direction or "forward"
			current.needsAnimationStart = true
			current.needsAnimationCancel = false

			current.transitionId += 1
			current.springId = -1
		elseif not hasDirection then
			current.outgoing = nil
			current.needsAnimationStart = false
			current.transitionId += 1
			current.springId = -1
			if state then
				current.needsAnimationCancel = true
			end
		end
	end

	if not v2 then
		current.prevNodeId = props.nodeId
		current.prevContent = props.nodeContent
	end

	React.useLayoutEffect(function()
		local current = ref.current
		if current.needsAnimationCancel then
			current.needsAnimationCancel = false
			setState(false)
			setState2(false)
		end
		if current.needsAnimationStart then
			current.needsAnimationStart = false
			current.springId = current.transitionId
			setState(true)
			setState2(true)
			local clone = table.clone(v)
			clone.startingValue = 0
			fn(ReactOtter.spring(1, clone))
		end
	end, { props.nodeId })

	local children = {}

	local hasOutgoing = current.outgoing ~= nil
	local needsAnimationStart = hasOutgoing and (current.needsAnimationStart or not state)

	if current.outgoing then
		local position = if needsAnimationStart
			then UDim2.new(0, 0, 0, 0)
			else animatedBinding:map(function(value: number): UDim2
				local sign = if ref.current.direction == "forward" then -1 else 1
				return UDim2.new(value * sign, 0, 0, 0)
			end)

		children[current.outgoing.nodeId] = React.createElement(SlidePane, {
			content = current.outgoing.content,
			position = position,
			withInputSink = true,
		})
	end

	local position = if needsAnimationStart then UDim2.new(if current.direction == "forward" then 1 else -1, 0, 0, 0)
		elseif hasOutgoing then animatedBinding:map(function(value: number): UDim2
			local sign = if ref.current.direction == "forward" then 1 else -1
			return UDim2.new((1 - value) * sign, 0, 0, 0)
		end)
		else nil

	children[props.nodeId] = React.createElement(SlidePane, {
		content = props.nodeContent,
		position = position,
		withInputSink = false,
	})

	return React.createElement(
		SlideTransitionContext.Provider,
		{ value = state2 },
		React.createElement(
			View,
			{ tag = "fill size-full-0", ClipsDescendants = true },
			children
		)
	)
end

return React.memo(SlideTransition)