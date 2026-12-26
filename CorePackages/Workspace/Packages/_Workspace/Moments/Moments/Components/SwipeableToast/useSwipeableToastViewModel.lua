local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Constants = require(script.Parent.Constants)
local SwipeableToastView = require(script.Parent.SwipeableToastView)
local createSwipeMachine = require(script.Parent.createSwipeMachine)
local swipeMath = require(script.Parent.swipeMath)
local pagerPressBlockers = require(Moments.Components.VerticalPager.pagerPressBlockers)
local snapMath = require(Moments.Components.VerticalPager.snapMath)
local useTouchScrollEnabled = require(Moments.Hooks.useTouchScrollEnabled)

local usePreferences = Foundation.Hooks.usePreferences

local function isWithin(state, position: Vector3): boolean -- 1 equivalent call inferred from this helper
	local absolutePosition = state.AbsolutePosition
	local absoluteSize = state.AbsoluteSize
	return position.X >= absolutePosition.X
		and position.X <= absolutePosition.X + absoluteSize.X
		and position.Y >= absolutePosition.Y
		and position.Y <= absolutePosition.Y + absoluteSize.Y
end

local function useSwipeableToastViewModel(current)
	local reducedMotion = usePreferences().reducedMotion
	local touchScrollEnabled = useTouchScrollEnabled()

	local state, scrollerRef = React.useState(nil)
	local state2, setState = React.useState(0)

	local layout = swipeMath.createLayout(current.hostSize.X, current.width, current.restTop, state2)
	local ref = React.useRef(layout)
	ref.current = layout

	local ref2 = React.useRef(current)
	ref2.current = current

	local result = React.useState(function()
		return createSwipeMachine(reducedMotion)
	end)
	result.setReducedMotion(reducedMotion)

	local canvasY, setCanvasY = React.useBinding(0)
	local expanded, setExpanded = React.useBinding(false)
	local cardVisible, setCardVisible = React.useBinding(false)
	local state3, setState2 = React.useBinding(false)

	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(0)

	local result2 = React.useMemo(function()
		local flag = false
		local heartbeatConnection
		local thread
		local fn
		local runActions

		local function canvasFor(kind: string) -- 3 equivalent calls inferred from this helper
			local current = ref.current
			return if kind == "exit" then current.exit else current.rest
		end

		local function offsetFor(target) -- 1 equivalent call inferred from this helper
			return swipeMath.offsetForCanvas(canvasFor(target), ref.current) -- inferred equivalent call
		end

		local function stopSpring() -- 5 equivalent calls inferred from this helper
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end

		local function stopTimer() -- 3 equivalent calls inferred from this helper
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end

		local function startSpring(state, target, current: number)
			stopSpring() -- inferred equivalent call
			local y = state.CanvasPosition.Y
			local lastOffset = swipeMath.offsetForCanvas(y, ref.current)
			local v = current * swipeMath.offsetSlope(y, ref.current)
			state:ResetScrollVelocity()
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
				state:ResetScrollVelocity()
				local offset = offsetFor(target) -- inferred equivalent call
				lastOffset, v = snapMath.advanceCriticalDampedSpring(
					lastOffset,
					v,
					offset,
					math.min(dt, Constants.MAX_SPRING_DELTA),
					Constants.ANIMATION_SPEED
				)
				local flag = math.abs(offset - lastOffset) < Constants.POSITION_THRESHOLD
					and math.abs(v) < Constants.VELOCITY_THRESHOLD
				if flag then
					lastOffset = offset
				end

				local y = if flag then canvasFor(target) else swipeMath.canvasForOffset(lastOffset, ref.current) -- inferred equivalent call
				state.CanvasPosition = Vector2.new(0, y)
				setCanvasY(state.CanvasPosition.Y)
				if flag or target == "exit" and swipeMath.isOffscreen(y, ref.current) then
					stopSpring() -- inferred equivalent call
					runActions(result.settled())
				end
			end)
		end

		local function syncInteractive()
			local phase = result.getPhase()
			local isResting = phase == "resting" or phase == "dragging" or phase == "settling"
			if isResting and fn == nil and state then
				fn = pagerPressBlockers.register(state)
			elseif not isResting and fn ~= nil then
				fn()
				fn = nil
			end
			setState2(isResting)
		end

		runActions = function(items)
			if flag then
				return
			end
			for _, item in items do
				local kind = item.kind
				if kind == "expand" then
					setExpanded(true)
				elseif kind == "collapse" then
					setExpanded(false)
				elseif kind == "jump" then
					stopSpring() -- inferred equivalent call
					setCardVisible(true)
					if state then
						state:ResetScrollVelocity()
						state.CanvasPosition = Vector2.new(0, canvasFor(item.target or "rest")) -- inferred equivalent call
						setCanvasY(state.CanvasPosition.Y)
					end
				elseif kind == "spring" then
					setCardVisible(true)
					if state then
						local current = if item.carryVelocity then ref4.current else 0
						startSpring(state, item.target or "rest", current)
					end
				elseif kind == "stopSpring" then
					stopSpring() -- inferred equivalent call
				elseif kind == "dismiss" then
					ref2.current.onDismiss()
				elseif kind == "exited" then
					setCardVisible(false)
					ref2.current.onExited()
				elseif kind == "pauseTimer" then
					stopTimer() -- inferred equivalent call
				elseif kind == "restartTimer" then
					stopTimer() -- inferred equivalent call
					thread = task.delay(ref2.current.duration, function()
						thread = nil
						if not flag then
							ref2.current.onDismiss()
						end
					end)
				end
			end
			if not flag then
				syncInteractive()
			end
		end

		return {
			runActions = runActions,
			syncInteractive = syncInteractive,
			dispose = function()
				flag = true
				stopSpring() -- inferred equivalent call
				stopTimer() -- inferred equivalent call
				if fn ~= nil then
					fn()
					fn = nil
				end
			end,
		}
	end, { state, result })

	React.useEffect(function()
		result2.syncInteractive()
		return result2.dispose
	end, { result2 })

	local flag = state2 > 0
	React.useEffect(function()
		if state and flag then
			result2.runActions(result.start())
		end
	end, { result2, result, flag, state })

	React.useEffect(function()
		if current.isExiting then
			result2.runActions(result.requestExit())
		end
	end, { result2, result, current.isExiting })

	React.useEffect(function()
		local state4 = state

		if not state4 then
			return nil
		end

		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
			if
				input.UserInputType ~= Enum.UserInputType.Touch
				or ref3.current ~= nil
				or not state3:getValue()
				or not isWithin(state4, input.Position) -- inferred equivalent call
			then
				return
			end
			ref3.current = { input = input, canvasY = state4.CanvasPosition.Y }
			result2.runActions(result.press())
		end)

		local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			local current = ref3.current
			if current == nil or current.input ~= input then
				return
			end
			ref3.current = nil
			local y = state4:GetScrollVelocity().Y
			ref4.current = y
			local refCurrent = ref.current
			local y2 = state4.CanvasPosition.Y
			local offsetForCanvas = swipeMath.offsetForCanvas(y2, refCurrent)

			local product = y * swipeMath.offsetSlope(y2, refCurrent)
			result2.runActions(result.release(swipeMath.resolveRelease(offsetForCanvas, product, refCurrent.cardHeight)))
		end)

		return function()
			inputBeganConnection:Disconnect()
			inputEndedConnection:Disconnect()
			if ref3.current ~= nil then
				ref3.current = nil
				ref4.current = 0
				result2.runActions(result.release("rest"))
			end
		end
	end, { result2, result, state })

	local onCanvasPositionChanged = React.useCallback(function(scrollingFrame)
		local y = scrollingFrame.CanvasPosition.Y
		setCanvasY(y)
		local current = ref3.current
		if current ~= nil and math.abs(y - current.canvasY) > Constants.POSITION_THRESHOLD then
			result2.runActions(result.scroll())
		end
	end, { result2, result })

	local onCardSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, {})

	return {
		scrollerRef = scrollerRef,
		scrollerPosition = expanded:map(function(flag: boolean)
			return if flag then UDim2.new() else UDim2.fromOffset(layout.restLeft, layout.restTop)
		end),
		scrollerSize = expanded:map(function(flag: boolean)
			return if flag then UDim2.fromScale(1, 1) else UDim2.fromOffset(layout.width, layout.cardHeight)
		end),

		canvasSize = UDim2.new(0, 0, 1, layout.exit),
		scrollingEnabled = state3:map(function(flag: boolean)
			return flag and touchScrollEnabled
		end),
		onCanvasPositionChanged = onCanvasPositionChanged,
		cardPosition = React.joinBindings({
			canvasY = canvasY,
			expanded = expanded,
		}):map(function(value): UDim2
			local xOffset, yOffset = swipeMath.cardCanvasPosition(value.canvasY, value.expanded, layout)
			return UDim2.fromOffset(xOffset, yOffset)
		end),
		cardVisible = cardVisible,
		cardWidth = current.width,
		onCardSizeChanged = onCardSizeChanged,
		card = current.card,
		ZIndex = current.ZIndex,
	}
end

return useSwipeableToastViewModel