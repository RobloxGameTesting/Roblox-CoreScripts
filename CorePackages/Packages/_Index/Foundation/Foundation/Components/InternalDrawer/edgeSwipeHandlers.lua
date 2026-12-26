local Foundation = script:FindFirstAncestor("Foundation")

local DragIntent = require(Foundation.Enums.DragIntent)
local InternalDrawerSide = require(Foundation.Enums.InternalDrawerSide)
local gestureInput = require(script.Parent.gestureInput)
local swipeMath = require(script.Parent.swipeMath)

local function onInputBegan(state, p): boolean
	if not gestureInput.canBegin(state.gesture, p) then
		return false
	end

	local current = state.latest.current
	if current.isOpen then
		return false
	end
	local edgeRefCurrent = state.edgeRef.current
	if edgeRefCurrent == nil then
		return false
	end
	local position = p.Position
	if not gestureInput.isInside(edgeRefCurrent, position) then
		return false
	end
	if gestureInput.isForeignHit(edgeRefCurrent, gestureInput.topGuiAt(edgeRefCurrent, position), nil) then
		return false
	end

	state.gesture = gestureInput.beginGesture(p, os.clock())
	current.onPress()
	return true
end

local function onInputChanged(input, p)
	local gesture = input.gesture
	if gesture == nil or not gestureInput.matchesMove(p, gesture.input) then
		return
	end

	local current = input.latest.current
	local success, v, v2 = gestureInput.move(gesture, p, swipeMath.openSign(current.side))
	if success then
		current.onClaim()
	end
	if not v then
		return
	end

	local distanceAlong = swipeMath.distanceAlong(swipeMath.openSign(current.side), gesture.startX, v2)
	gestureInput.setProgressIfChanged(gesture, current.setDrag, swipeMath.progress(distanceAlong, current.travel))
end

local function onInputEnded(state, p): boolean
	local gesture = state.gesture
	if gesture == nil or not gestureInput.matchesRelease(p, gesture.input) then
		return false
	end

	state.gesture = nil
	local current = state.latest.current
	if gesture.intent ~= DragIntent.Claim then
		current.onPressEnd()
		return true
	end

	local shouldCommit = swipeMath.shouldCommit(
		gesture,
		swipeMath.openSign(current.side),
		current.travel,
		current.distanceFraction,
		current.velocityThreshold,
		os.clock()
	)
	if shouldCommit then
		current.onCommit()
	else
		current.onDragCancel()
	end
	return true
end

local function reset(state)
	local gesture = state.gesture
	state.gesture = nil
	if gesture == nil then
		return
	end
	local current = state.latest.current
	if gesture.intent == DragIntent.Claim then
		current.onDragCancel()
	else
		current.onPressEnd()
	end
end

return {
	onInputBegan = onInputBegan,
	onInputChanged = onInputChanged,
	onInputEnded = onInputEnded,
	reset = reset,
}