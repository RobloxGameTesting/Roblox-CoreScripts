local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Constants = require(script.Parent.Constants)
local Types = require(script.Parent.Types)
local snapMath = require(script.Parent.snapMath)
local pagerNavigation = require(script.Parent.pagerNavigation)
local createDragTravelTracker = require(script.Parent.createDragTravelTracker)
local pagerPressBlockers = require(script.Parent.pagerPressBlockers)
local FFlagMomentsEngagementToastSwipe = require(Moments.Flags.FFlagMomentsEngagementToastSwipe)
local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)

local usePreferences = Foundation.Hooks.usePreferences

local function usePagerController(data)
	local scrollingFrame = data.scrollingFrame
	local store = data.store
	local itemHeight = data.itemHeight
	local gap = data.gap
	local active = data.active
	local nativeScrollEnabled = data.nativeScrollEnabled

	local ref = React.useRef(store)
	ref.current = store
	local ref2 = React.useRef(itemHeight)
	ref2.current = itemHeight

	local ref3 = React.useRef(itemHeight + gap)
	ref3.current = itemHeight + gap
	local ref4 = React.useRef(data.snapSensitivity)
	ref4.current = data.snapSensitivity
	local ref5 = React.useRef(data.animationSpeed)
	ref5.current = data.animationSpeed
	local ref6 = React.useRef(data.analytics)
	ref6.current = data.analytics

	local ref7 = React.useRef(active)
	ref7.current = active

	local reducedMotion = usePreferences().reducedMotion
	local ref8 = React.useRef(reducedMotion)
	ref8.current = reducedMotion

	local ref9 = React.useRef(nil)
	local ref10 = React.useRef(false)
	local ref11 = React.useRef(0)

	local ref12 = React.useRef(0)
	local ref13 = React.useRef(false)

	local ref14 = React.useRef({})

	local ref15 = React.useRef(0)

	local ref16 = React.useRef(0)

	local ref17 = React.useRef(store.getCurrentIndex(false))
	local ref18 = React.useRef(0)

	local ref19 = React.useRef(0)
	local ref20 = React.useRef(false)

	local ref21 = React.useRef(true)

	local ref22 = React.useRef(nil)

	local result = React.useMemo(function()
		local signal, set = Signals.createSignal(ref.current.getCurrentIndex(false))
		return { get = signal, set = set }
	end, {})
	local result2 = React.useMemo(function()
		local signal, set = Signals.createSignal("Idle")
		return { get = signal, set = set }
	end, {})

	local result3
	if FFlagMomentsHideNavBarOnScroll then
		result3 = React.useMemo(createDragTravelTracker, {})
	end

	local callback = React.useCallback(function(p)
		if result2.get(false) == p then
			return
		end
		result2.set(p)
		local current = ref6.current
		if current and current.onScrollStateChanged then
			current.onScrollStateChanged(p)
		end
	end, { result2 })

	local callback2 = React.useCallback(function(key: number)
		if result.get(false) == key then
			return
		end
		result.set(key)
		local current = ref6.current
		if current and current.onActiveItemChanged then
			current.onActiveItemChanged(key, ref.current.getItems(false)[key])
		end
	end, { result })

	local callback3 = React.useCallback(function()
		local current = ref22.current
		if current ~= nil then
			ref22.current = nil
			ref.current.removeItem(current)
		end
	end, {})

	local callback4 = React.useCallback(function()
		if ref9.current then
			ref9.current:Disconnect()
			ref9.current = nil
		end
		ref10.current = false

		callback3()
	end, { callback3 })

	local callback5 = React.useCallback(function(current: number)
		if not scrollingFrame then
			return
		end

		callback4()
		ref10.current = true
		callback("Settling")

		ref12.current = scrollingFrame.CanvasPosition.Y
		scrollingFrame:ResetScrollVelocity()

		ref9.current = RunService.Heartbeat:Connect(function(dt)
			if not scrollingFrame or not ref10.current or ref13.current or not ref21.current then
				callback4()
				return
			end

			scrollingFrame:ResetScrollVelocity()

			local min = math.min(dt, Constants.MAX_SPRING_DELTA)
			local current2, current3 = snapMath.advanceCriticalDampedSpring(
				ref12.current,
				ref11.current,
				current,
				min,
				ref5.current
			)
			ref11.current = current3
			ref12.current = current2
			scrollingFrame.CanvasPosition = Vector2.new(0, current2)

			local flag = math.abs(current - current2) < Constants.POSITION_THRESHOLD
				and math.abs(ref11.current) < Constants.VELOCITY_THRESHOLD
			if flag then
				scrollingFrame.CanvasPosition = Vector2.new(0, current)
				ref12.current = current

				callback4()
				callback("Idle")
			end
		end)
	end, { scrollingFrame, callback4, callback })

	local callback6 = React.useCallback(
		function(p: number, current: number, flag: boolean?)
			if not scrollingFrame then
				return
			end
			local refCurrent = ref.current
			local current2 = snapMath.clampIndex(p, refCurrent.getCount(false))
			local currentIndex = refCurrent.getCurrentIndex(false)
			local current3 = ref6.current
			local onTargetCommitted =
				if current2 ~= currentIndex and current3 ~= nil then current3.onTargetCommitted else nil

			local onUserStep =
				if flag and current2 ~= currentIndex and current3 ~= nil then current3.onUserStep else nil

			local function commitTarget() -- 3 equivalent calls inferred from this helper
				if onTargetCommitted ~= nil then
					onTargetCommitted(currentIndex, current2, refCurrent.getItems(false)[current2])
				end
				if onUserStep ~= nil then
					onUserStep(currentIndex, current2)
				end
				refCurrent.goToItem(current2)
			end

			ref17.current = current2

			local current4 = ref2.current
			if current4 <= 0 then
				commitTarget() -- inferred equivalent call
				return
			end

			local y = snapMath.offsetForIndex(current2, ref3.current)
			if ref8.current then
				commitTarget() -- inferred equivalent call
				callback4()
				scrollingFrame.CanvasPosition = Vector2.new(0, y)

				callback2(current2)
				callback("Idle")
			else
				if onTargetCommitted ~= nil then
					callback("Settling")
				end
				commitTarget() -- inferred equivalent call
				ref11.current = current
				callback5(y)
			end
		end,
		{
			scrollingFrame,
			callback5,
			callback4,
			callback,
			callback2,
		}
	)

	local callback7 = React.useCallback(function(velocity: number)
		if not scrollingFrame then
			return
		end
		local current = ref.current
		local count = current.getCount(false)
		local refCurrent = ref2.current
		if count <= 0 or refCurrent <= 0 then
			return
		end

		local y = scrollingFrame.CanvasPosition.Y
		local current2 = ref3.current

		local snapIndex = snapMath.resolveSnapIndex(y, velocity, current2, count, ref4.current)

		local current3 = ref6.current
		if current3 and current3.onSnap then
			local fromIndex = snapMath.nearestIndexForOffset(y, current2, count)
			current3.onSnap({ fromIndex = fromIndex, toIndex = snapIndex, velocity = velocity })
		end

		callback6(snapIndex, -velocity, true)
	end, { scrollingFrame, callback6 })

	local scrollToIndex = React.useCallback(function(p: number)
		callback6(p, 0)
	end, { callback6 })

	local nextNode = React.useCallback(function()
		callback6(ref.current.getCurrentIndex(false) + 1, 0, true)
	end, { callback6 })

	local previous = React.useCallback(function()
		callback6(ref.current.getCurrentIndex(false) - 1, 0, true)
	end, { callback6 })

	local removeItem = React.useCallback(function(current: number)
		local refCurrent = ref.current

		if ref22.current ~= nil then
			return
		end
		local currentIndex = refCurrent.getCurrentIndex(false)
		local count = refCurrent.getCount(false)

		if current ~= currentIndex then
			refCurrent.removeItem(current)
			return
		end

		if count <= 1 then
			refCurrent.removeItem(current)
			return
		end

		local current2 = snapMath.neighborForRemoval(currentIndex, count)
		local current3 = ref2.current

		if not scrollingFrame or current3 <= 0 or ref8.current then
			refCurrent.removeItem(current)
			return
		end

		ref17.current = current2
		ref11.current = 0

		callback5(snapMath.offsetForIndex(current2, ref3.current))
		ref22.current = current
	end, { scrollingFrame, callback5 })

	React.useEffect(function()
		local scrollingFrame2 = scrollingFrame
		if not scrollingFrame2 then
			return
		end

		local canvasPositionChangedConnection = scrollingFrame2:GetPropertyChangedSignal("CanvasPosition")
			:Connect(function()
				local current = ref2.current
				if current <= 0 then
					return
				end

				local count = ref.current.getCount(false)
				callback2(snapMath.nearestIndexForOffset(scrollingFrame2.CanvasPosition.Y, ref3.current, count))

				if ref13.current or ref10.current or not active then
					return
				end

				ref19.current = os.clock()
				if ref20.current then
					return
				end
				ref20.current = true

				local function runSettle()
					if not ref21.current or ref13.current or ref10.current or not ref7.current then
						ref20.current = false
						return
					end
					if os.clock() - ref19.current < Constants.SETTLE_DEBOUNCE_SECONDS then
						task.delay(Constants.SETTLE_DEBOUNCE_SECONDS, runSettle)
						return
					end
					ref20.current = false

					local current = ref2.current
					if current <= 0 then
						return
					end
					local refCurrent = ref3.current
					local y = scrollingFrame2.CanvasPosition.Y
					local currentIndex = ref.current.getCurrentIndex(false)
					local settleIndex = snapMath.resolveSettleIndex(
						currentIndex,
						y,
						refCurrent,
						ref.current.getCount(false),
						Constants.WHEEL_PAGE_TURN_FRACTION,
						1
					)
					if
						settleIndex ~= currentIndex
						or math.abs(y - snapMath.offsetForIndex(currentIndex, refCurrent)) > Constants.POSITION_THRESHOLD
					then
						callback6(settleIndex, 0, true)
					end
				end

				task.delay(Constants.SETTLE_DEBOUNCE_SECONDS, runSettle)
			end)

		return function()
			canvasPositionChangedConnection:Disconnect()
			ref20.current = false
		end
	end, { scrollingFrame, active, callback2, callback6 })

	React.useEffect(
		function()
			local scrollingFrame2 = scrollingFrame
			if not scrollingFrame2 or not active then
				return
			end

			local function isDragInput(input): boolean -- 1 equivalent call inferred from this helper
				return input.UserInputType == Enum.UserInputType.Touch
					or input.UserInputType == Enum.UserInputType.MouseButton1
			end

			local shouldTrackDrag = pagerNavigation.shouldTrackDrag(true, nativeScrollEnabled)

			ref14.current = {}

			local function isWithinFrame(input): boolean -- 2 equivalent calls inferred from this helper
				local position = input.Position
				local absolutePosition = scrollingFrame2.AbsolutePosition
				local absoluteSize = scrollingFrame2.AbsoluteSize
				return position.X >= absolutePosition.X
					and position.X <= absolutePosition.X + absoluteSize.X
					and position.Y >= absolutePosition.Y
					and position.Y <= absolutePosition.Y + absoluteSize.Y
			end

			local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
				if FFlagMomentsEngagementToastSwipe and pagerPressBlockers.isBlocked(input.Position) then
					return
				end

				if
					not shouldTrackDrag
					or not isDragInput(input) -- inferred equivalent call
					or ref14.current[input]
					or not isWithinFrame(input) -- inferred equivalent call
				then
					return
				end

				local flag = next(ref14.current) == nil
				ref14.current[input] = true
				if flag then
					ref13.current = true
					ref15.current = scrollingFrame2.CanvasPosition.Y
					callback4()
					callback("Dragging")
					if result3 ~= nil then
						result3.began(input)
					end
				end
			end)

			local touchMovedConnection
			if result3 ~= nil then
				touchMovedConnection = UserInputService.TouchMoved:Connect(result3.moved)
			end

			local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
				if not ref14.current[input] then
					return
				end
				ref14.current[input] = nil
				if result3 ~= nil then
					result3.ended(input)
				end

				if next(ref14.current) ~= nil then
					return
				end
				ref13.current = false

				local y = scrollingFrame2:GetScrollVelocity().Y
				local flag = math.abs(scrollingFrame2.CanvasPosition.Y - ref15.current) > Constants.POSITION_THRESHOLD
				if not flag and math.abs(y) < Constants.VELOCITY_THRESHOLD then
					callback("Idle")
					return
				end
				callback7(y)
			end)

			local inputChangedConnection

			local function onWheel(x: number) -- 2 equivalent calls inferred from this helper
				local wheelGesture, current = pagerNavigation.resolveWheelGesture(
					os.clock(),
					ref16.current,
					Constants.WHEEL_COOLDOWN_SECONDS
				)
				ref16.current = current

				if wheelGesture then
					callback6(ref.current.getCurrentIndex(false) + x, 0, true)
				end
			end

			if not nativeScrollEnabled then
				inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
					if input.UserInputType ~= Enum.UserInputType.MouseWheel or not isWithinFrame(input) then -- inferred equivalent call
						return
					end

					local z = input.Position.Z
					if z > 0 then
						onWheel(-1) -- inferred equivalent call
					elseif z < 0 then
						onWheel(1) -- inferred equivalent call
					end
				end)
			end

			return function()
				inputBeganConnection:Disconnect()
				inputEndedConnection:Disconnect()
				if touchMovedConnection then
					touchMovedConnection:Disconnect()
				end
				if result3 ~= nil then
					result3.reset()
				end
				if inputChangedConnection then
					inputChangedConnection:Disconnect()
				end
			end
		end,
		{
			scrollingFrame,
			active,
			nativeScrollEnabled,
			callback4,
			callback,
			callback7,
			callback6,
			nextNode,
			previous,
			result3,
		}
	)

	local signalState = SignalsReact.useSignalState(store.getCount)
	local signalState2 = SignalsReact.useSignalState(store.getCurrentIndex)

	React.useEffect(
		function()
			local current = itemHeight + gap
			if not scrollingFrame or itemHeight <= 0 then
				ref18.current = current
				return
			end

			local current2 = snapMath.clampIndex(signalState2, signalState)

			if current ~= ref18.current or current2 ~= ref17.current then
				callback4()
				scrollingFrame.CanvasPosition = Vector2.new(0, snapMath.offsetForIndex(current2, current))
				ref17.current = current2

				callback2(current2)

				callback("Idle")
			end

			ref18.current = current
		end,
		{
			scrollingFrame,
			signalState,
			signalState2,
			itemHeight,
			gap,
			callback4,
			callback2,
			callback,
		}
	)

	React.useEffect(function()
		if not active then
			callback4()
			callback("Idle")
		end
	end, { active, callback4, callback })

	React.useEffect(function()
		ref21.current = true
		return function()
			ref21.current = false
			callback4()
		end
	end, { callback4 })

	return React.useMemo(
		function()
			return {
				getActiveIndex = result.get,
				getScrollState = result2.get,
				getDragTravel = if result3 ~= nil then result3.getTravel else nil,
				scrollToIndex = scrollToIndex,
				next = nextNode,
				previous = previous,
				removeItem = removeItem,
			}
		end,
		{
			result,
			result2,
			result3,
			scrollToIndex,
			nextNode,
			previous,
			removeItem,
		}
	)
end

return usePagerController