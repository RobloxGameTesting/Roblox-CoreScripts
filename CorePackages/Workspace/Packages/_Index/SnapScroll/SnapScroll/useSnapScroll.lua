local SnapScroll = script:FindFirstAncestor("SnapScroll")
local parent = SnapScroll.Parent

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)

local snapMath = require(SnapScroll.snapMath)
local FFlagSnapScrollInputImprovements = require(SnapScroll.Flags.FFlagSnapScrollInputImprovements)
local FFlagSnapScrollOnSnapStart = require(SnapScroll.Flags.FFlagSnapScrollOnSnapStart)
local FFlagSnapScrollInputModeSwitchFix = require(SnapScroll.Flags.FFlagSnapScrollInputModeSwitchFix)
local FFlagSnapScrollFocusNavInput = require(SnapScroll.Flags.FFlagSnapScrollFocusNavInput)

local function isShown(scrollingFrame)
	local instance = scrollingFrame
	while instance do
		if instance:IsA("GuiObject") then
			if not instance.Visible then
				return false
			end
		elseif instance:IsA("LayerCollector") then
			return instance.Enabled
		end
		instance = instance.Parent
	end
	return false
end

local function isWithinFrame(scrollingFrame, position: Vector3): boolean -- 4 equivalent calls inferred from this helper
	if not isShown(scrollingFrame) then
		return false
	end
	local absolutePosition = scrollingFrame.AbsolutePosition
	local absoluteSize = scrollingFrame.AbsoluteSize
	return position.X >= absolutePosition.X
		and position.X <= absolutePosition.X + absoluteSize.X
		and position.Y >= absolutePosition.Y
		and position.Y <= absolutePosition.Y + absoluteSize.Y
end

local function useSnapScroll(current)
	local scrollingFrame = current.scrollingFrame
	local count = current.count
	local distanceBetweenItemStarts = current.distanceBetweenItemStarts
	local nativeScrollEnabled = current.nativeScrollEnabled
	local nativeScrollFollowsTouch = FFlagSnapScrollInputModeSwitchFix and current.nativeScrollFollowsTouch == true

	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef(1)
	local ref3 = React.useRef(1)
	local ref4 = React.useRef(true)
	local ref5 = React.useRef(false)
	local ref6 = React.useRef(0)
	local ref7 = React.useRef(nil)

	local ref8 = React.useRef(nil)
	local ref9 = React.useRef(0)
	local ref10 = React.useRef(0)
	local ref11 = React.useRef(nil)

	local ref12 = React.useRef({})
	local ref13 = React.useRef(false)
	local ref14 = React.useRef(0)

	local ref15 = if FFlagSnapScrollInputImprovements
		then React.useRef({
			interruptedTarget = nil,
			interruptedFromGesture = false,
			springFromGesture = false,
		})
		else nil

	local ref16 = React.useRef(0)
	local ref17 = React.useRef(-math.huge)

	local callback = React.useCallback(function(scrollingFrame, current: number)
		ref11.current = current
		scrollingFrame.CanvasPosition = Vector2.new(scrollingFrame.CanvasPosition.X, current)
	end, {})

	local callback2 = React.useCallback(function(current: number)
		if current ~= ref3.current then
			ref3.current = current
			local onActiveIndexChanged = ref.current.onActiveIndexChanged
			if onActiveIndexChanged then
				onActiveIndexChanged(current)
			end
		end
	end, {})

	local callback3 = React.useCallback(function()
		if ref8.current then
			ref8.current:Disconnect()
			ref8.current = nil
		end
	end, {})

	local callback4 = React.useCallback(function(p: number, current: number, flag: boolean?)
		local scrollingFrame2 = scrollingFrame
		local refCurrent = ref.current
		callback3()
		if FFlagSnapScrollInputImprovements and ref15 then
			ref15.current.springFromGesture = false
		end

		ref16.current += 1
		if refCurrent.count < 1 then
			return
		end
		local current2 = snapMath.clampIndex(p, refCurrent.count)
		ref2.current = current2
		if FFlagSnapScrollOnSnapStart and refCurrent.onSnapStart then
			refCurrent.onSnapStart(current2)
		end

		if not scrollingFrame2 or refCurrent.distanceBetweenItemStarts <= 0 then
			callback2(current2)
			return
		end

		local offsetForIndex = snapMath.offsetForIndex(current2, refCurrent.distanceBetweenItemStarts)
		if flag or refCurrent.animated == false then
			scrollingFrame2:ResetScrollVelocity()
			callback(scrollingFrame2, offsetForIndex)
			callback2(current2)
			return
		end

		ref9.current = scrollingFrame2.CanvasPosition.Y
		ref10.current = current
		scrollingFrame2:ResetScrollVelocity()

		ref8.current = RunService.Heartbeat:Connect(function(dt: number)
			if not ref4.current or ref13.current then
				callback3()
				return
			end

			scrollingFrame2:ResetScrollVelocity()

			local springFrequency = ref.current.springFrequency or 3
			local current, current3 = snapMath.stepSpring(
				ref9.current,
				ref10.current,
				offsetForIndex,
				math.min(dt, 1 / 30),
				springFrequency
			)
			ref9.current = current
			ref10.current = current3

			if snapMath.isSettled(current, current3, offsetForIndex) then
				callback3()
				callback(scrollingFrame2, offsetForIndex)
				callback2(current2)
			else
				callback(scrollingFrame2, current)
			end
		end)
	end, { scrollingFrame, callback3, callback, callback2 })

	local scrollToIndex = React.useCallback(function(p: number, flag: boolean?)
		callback4(p, 0, flag)
	end, { callback4 })

	local callback5 = React.useCallback(
		function(p: number, p2: number, p3: number, p4: number?, flag: boolean?)
			local current = ref.current
			if current.distanceBetweenItemStarts <= 0 then
				return
			end
			local releaseIndex = snapMath.resolveReleaseIndex(
				p,
				p2,
				p3,
				current.distanceBetweenItemStarts,
				current.count,
				current.releaseConfig,
				p4,
				flag
			)
			callback4(releaseIndex, p3)
		end,
		{ callback4 }
	)

	React.useLayoutEffect(function()
		local flag = scrollingFrame ~= ref7.current
		if flag then
			callback3()
		end
		if count < 1 then
			callback3()
			return
		end
		if not scrollingFrame or distanceBetweenItemStarts <= 0 then
			return
		end

		if not ref5.current then
			ref5.current = true
			ref6.current = distanceBetweenItemStarts
			ref7.current = scrollingFrame

			local current = snapMath.clampIndex(ref.current.initialIndex or 1, count)

			ref3.current = current
			callback4(current, 0, true)
			return
		end

		local flag2 = distanceBetweenItemStarts ~= ref6.current
		ref6.current = distanceBetweenItemStarts
		ref7.current = scrollingFrame
		local clampedIndex = snapMath.clampIndex(ref2.current, count)

		local flag3 = ref8.current ~= nil and clampedIndex == ref2.current

		if ref13.current and not flag or flag3 and not flag2 then
			return
		end
		callback4(clampedIndex, 0, true)
	end, { scrollingFrame, distanceBetweenItemStarts, count, callback4, callback3 })

	React.useEffect(function()
		ref4.current = true
		return function()
			ref4.current = false
			ref16.current += 1
			callback3()
		end
	end, { callback3 })

	if not FFlagSnapScrollInputModeSwitchFix then
		React.useEffect(function()
			local scrollingFrame2 = scrollingFrame
			if not scrollingFrame2 or not nativeScrollEnabled then
				return
			end
			ref12.current = {}

			local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
				if
					input.UserInputType ~= Enum.UserInputType.Touch
					or not isWithinFrame(scrollingFrame2, input.Position) -- inferred equivalent call
				then
					return
				end
				local flag = next(ref12.current) == nil
				ref12.current[input] = true
				if flag then
					ref13.current = true

					ref14.current = scrollingFrame2.CanvasPosition.Y
					if FFlagSnapScrollInputImprovements and ref15 then
						local current = ref15.current
						current.interruptedTarget = if ref8.current then ref2.current else nil

						current.interruptedFromGesture = current.springFromGesture
					end
					callback3()
				end
			end)

			local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
				if not ref12.current[input] then
					return
				end
				ref12.current[input] = nil

				if next(ref12.current) ~= nil then
					return
				end
				ref13.current = false

				local v = -scrollingFrame2:GetScrollVelocity().Y
				if FFlagSnapScrollInputImprovements and ref15 then
					local current = ref15.current
					callback5(
						ref14.current,
						scrollingFrame2.CanvasPosition.Y,
						v,
						current.interruptedTarget,
						current.interruptedFromGesture
					)

					current.springFromGesture = true
				else
					callback5(ref14.current, scrollingFrame2.CanvasPosition.Y, v)
				end
			end)

			return function()
				inputBeganConnection:Disconnect()
				inputEndedConnection:Disconnect()
				ref12.current = {}
				ref13.current = false
			end
		end, { scrollingFrame, nativeScrollEnabled, callback5, callback3 })
	end

	if not FFlagSnapScrollInputModeSwitchFix then
		React.useEffect(function()
			local scrollingFrame2 = scrollingFrame
			if not scrollingFrame2 or nativeScrollEnabled then
				return
			end

			local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
				if
					input.UserInputType ~= Enum.UserInputType.MouseWheel
					or not isWithinFrame(scrollingFrame2, input.Position) -- inferred equivalent call
				then
					return
				end
				local now = os.clock()
				local flag = now - ref17.current > 0.3
				ref17.current = now

				local z = input.Position.Z
				if flag and z ~= 0 then
					callback4(ref2.current + (z > 0 and -1 or 1), 0)
				end
			end)

			return function()
				inputChangedConnection:Disconnect()
			end
		end, { scrollingFrame, nativeScrollEnabled, callback4 })
	end

	if FFlagSnapScrollInputModeSwitchFix then
		React.useEffect(function()
			local scrollingFrame2 = scrollingFrame
			if not scrollingFrame2 then
				return
			end
			ref12.current = {}

			local function isNativeScrolling() -- 3 equivalent calls inferred from this helper
				return nativeScrollEnabled or nativeScrollFollowsTouch and next(ref12.current) ~= nil
			end

			local function applyNativeScrolling() -- 4 equivalent calls inferred from this helper
				if nativeScrollFollowsTouch then
					scrollingFrame2.ScrollingEnabled = isNativeScrolling() -- inferred equivalent call
				end
			end

			applyNativeScrolling() -- inferred equivalent call

			local current = 0
			local function beginDrag() -- 1 equivalent call inferred from this helper
				ref13.current = true

				ref14.current = scrollingFrame2.CanvasPosition.Y
				current = ref16.current
				if FFlagSnapScrollInputImprovements and ref15 then
					local refCurrent = ref15.current
					refCurrent.interruptedTarget = if ref8.current then ref2.current else nil
					refCurrent.interruptedFromGesture = refCurrent.springFromGesture
				end
				callback3()
			end

			local function settleDrag(p: number) -- 1 equivalent call inferred from this helper
				if FFlagSnapScrollInputImprovements and ref15 then
					local current = ref15.current
					callback5(
						ref14.current,
						scrollingFrame2.CanvasPosition.Y,
						p,
						current.interruptedTarget,
						current.interruptedFromGesture
					)

					current.springFromGesture = true
				else
					callback5(ref14.current, scrollingFrame2.CanvasPosition.Y, p)
				end
			end

			local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
				if
					input.UserInputType ~= Enum.UserInputType.Touch
					or not isWithinFrame(scrollingFrame2, input.Position) -- inferred equivalent call
				then
					return
				end
				local flag = next(ref12.current) == nil
				ref12.current[input] = true
				applyNativeScrolling() -- inferred equivalent call

				if flag and isNativeScrolling() then -- inferred equivalent call
					beginDrag() -- inferred equivalent call
				end
			end)

			local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
				if not ref12.current[input] then
					return
				end
				ref12.current[input] = nil

				if next(ref12.current) ~= nil then
					return
				end

				local v = -scrollingFrame2:GetScrollVelocity().Y
				applyNativeScrolling() -- inferred equivalent call

				if not ref13.current then
					return
				end
				ref13.current = false

				if current ~= ref16.current then
					callback4(ref2.current, 0)
					return
				end
				settleDrag(v) -- inferred equivalent call
			end)

			local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
				if
					input.UserInputType ~= Enum.UserInputType.MouseWheel
					or not isWithinFrame(scrollingFrame2, input.Position) -- inferred equivalent call
				then
					return
				elseif isNativeScrolling() then -- inferred equivalent call
					return
				end
				local now = os.clock()
				local flag = now - ref17.current > 0.3
				ref17.current = now

				local z = input.Position.Z
				if flag and z ~= 0 then
					callback4(ref2.current + (z > 0 and -1 or 1), 0)
				end
			end)

			return function()
				inputBeganConnection:Disconnect()
				inputEndedConnection:Disconnect()
				inputChangedConnection:Disconnect()
				ref12.current = {}
				ref13.current = false
				applyNativeScrolling() -- inferred equivalent call
			end
		end, { scrollingFrame, nativeScrollEnabled, nativeScrollFollowsTouch, callback5, callback4, callback3 })
	end

	React.useEffect(function()
		local scrollingFrame2 = scrollingFrame
		if not scrollingFrame2 then
			return
		end

		local canvasPositionChangedConnection = scrollingFrame2:GetPropertyChangedSignal("CanvasPosition")
			:Connect(function()
				local current = ref11.current
				local y = scrollingFrame2.CanvasPosition.Y

				if ref13.current or ref8.current ~= nil or current ~= nil and math.abs(y - current) < 0.5 then
					return
				end

				ref16.current += 1
				local refCurrent = ref16.current
				task.delay(0.15, function()
					if refCurrent ~= ref16.current or ref13.current then
						return
					end
					local distanceBetweenItemStarts = ref.current.distanceBetweenItemStarts
					callback5(
						snapMath.offsetForIndex(ref2.current, distanceBetweenItemStarts),
						scrollingFrame2.CanvasPosition.Y,
						0
					)
				end)
			end)

		return function()
			canvasPositionChangedConnection:Disconnect()
			ref16.current += 1
		end
	end, { scrollingFrame, callback5 })

	local getActiveIndex = React.useCallback(function()
		return ref3.current
	end, {})

	local getTargetIndex = if FFlagSnapScrollFocusNavInput
		then React.useCallback(function()
			return ref2.current
		end, {})
		else nil

	return {
		getActiveIndex = getActiveIndex,
		getTargetIndex = getTargetIndex,
		scrollToIndex = scrollToIndex,
	}
end

return useSnapScroll