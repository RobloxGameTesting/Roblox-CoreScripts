local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local useAnimatedBinding = ReactOtter.useAnimatedBinding
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef

local validateRefs = require(MomentsCreationFlow.Utils.validateRefs)

local DragHandle = require(MomentsCreationFlow.Enums.DragHandle)

local function useTrimDragController(flag: boolean, callback, callback2, callback3, callback4, p, p2: number)
	local ref = useRef(nil)
	local ref2 = useRef(nil)
	local ref3 = useRef(nil)
	local ref4 = useRef(nil)
	local ref5 = useRef(nil)
	local ref6 = useRef(nil)

	local leftHandlePosition, fn = useAnimatedBinding(p and p.startTime / p2 or 0)

	local rightHandlePosition, fn2 = useAnimatedBinding(p and p.endTime / p2 or 1)

	local ref7 = useRef(nil)
	local ref8 = useRef(nil)
	local ref9 = useRef(nil)

	local ref10 = useRef(nil)

	local callback5 = useCallback(function()
		if not validateRefs({ ref2 }) or ref10.current then
			return
		end
		assert(ref2.current ~= nil, "Left handle ref is nil")

		ref10.current = DragHandle.LeftHandle
		ref7.current = leftHandlePosition:getValue()
		callback2(DragHandle.LeftHandle)
	end, { callback2 })

	local callback6 = useCallback(function()
		if not validateRefs({ ref7, ref2 }) then
			return
		end
		assert(ref7.current ~= nil, "Left handle initial position ref is nil")
		assert(ref2.current ~= nil, "Left handle ref is nil")

		local current = ref2.current
		local refCurrent = ref7.current
		local clamped = math.clamp(
			refCurrent + current.DragUDim2.X.Scale,
			0,
			rightHandlePosition:getValue() - MomentsCommon.Constants.MinimumVideoLength / p2
		)

		fn(ReactOtter.instant(clamped))
	end, { p2 })

	local callback7 = useCallback(function()
		if ref10.current ~= DragHandle.LeftHandle then
			return
		end

		callback3(leftHandlePosition:getValue() * p2, nil)
		ref10.current = nil
		ref7.current = nil
		callback()
	end, { callback, callback3, p2 })

	local callback8 = useCallback(function()
		if not validateRefs({ ref3 }) or ref10.current then
			return
		end
		assert(ref3.current ~= nil, "Right handle ref is nil")

		ref10.current = DragHandle.RightHandle
		ref8.current = rightHandlePosition:getValue()
		callback2(DragHandle.RightHandle)
	end, { callback2 })

	local callback9 = useCallback(function()
		if not validateRefs({ ref8, ref3 }) then
			return
		end
		assert(ref3.current ~= nil, "Right handle ref is nil")

		local current = ref3.current
		local refCurrent = ref8.current
		local clamped = math.clamp(
			refCurrent + current.DragUDim2.X.Scale,
			leftHandlePosition:getValue() + MomentsCommon.Constants.MinimumVideoLength / p2,
			1
		)

		fn2(ReactOtter.instant(clamped))
	end, { p2 })

	local callback10 = useCallback(function()
		if ref10.current ~= DragHandle.RightHandle then
			return
		end

		callback3(nil, rightHandlePosition:getValue() * p2)
		ref10.current = nil
		ref8.current = nil
		callback()
	end, { callback, callback3, p2 })

	local callback11 = useCallback(function()
		if not validateRefs({ ref6, ref5 }) or ref10.current then
			return
		end
		assert(ref6.current ~= nil, "Scrubber ref is nil")
		assert(ref5.current ~= nil, "Scrubber display ref is nil")

		ref10.current = DragHandle.Scrubber
		ref9.current = ref5.current.Position.X.Scale
		callback2(DragHandle.Scrubber)
	end, { callback2 })

	local callback12 = useCallback(function()
		if not validateRefs({ ref9, ref6 }) then
			return
		end
		assert(ref9.current ~= nil, "Scrubber initial position ref is nil")
		assert(ref6.current ~= nil, "Scrubber ref is nil")

		local current = ref6.current
		local refCurrent = ref9.current
		local clamped = math.clamp(refCurrent + current.DragUDim2.X.Scale, 0, 1)
		callback4(clamped)
	end, { callback4 })

	local callback13 = useCallback(function()
		if ref10.current ~= DragHandle.Scrubber then
			return
		end

		ref10.current = nil
		ref9.current = nil
		callback()
	end, { callback })

	local callback14 = useCallback(function()
		if not validateRefs({ ref4 }) or ref10.current then
			return
		end
		assert(ref4.current ~= nil, "Selected outline ref is nil")

		ref10.current = DragHandle.Segment
		ref7.current = leftHandlePosition:getValue()
		ref8.current = rightHandlePosition:getValue()
		callback2(DragHandle.Segment)
	end, { callback2 })

	local callback15 = useCallback(function()
		if not validateRefs({
			ref4,
			ref7,
			ref2,
			ref8,
			ref3,
		}) then
			return
		end

		assert(ref4.current ~= nil, "Selected outline ref is nil")
		assert(ref7.current ~= nil, "Left handle initial position ref is nil")
		assert(ref2.current ~= nil, "Left handle ref is nil")
		assert(ref8.current ~= nil, "Right handle initial position ref is nil")
		assert(ref3.current ~= nil, "Right handle ref is nil")

		local current = ref4.current
		local scale = current.DragUDim2.X.Scale

		local refCurrent = ref7.current
		local current2 = ref8.current

		if refCurrent <= 0 and current2 >= 1 then
			return
		end

		local clampedScale = math.clamp(scale, -refCurrent, 1 - current2)
		local sum = refCurrent + clampedScale
		local sum2 = current2 + clampedScale

		fn(ReactOtter.instant(sum))
		fn2(ReactOtter.instant(sum2))

		callback3(sum * p2, sum2 * p2)
	end, { callback3, p2 })

	local callback16 = useCallback(function()
		if ref10.current ~= DragHandle.Segment then
			return
		end
		ref10.current = nil
		ref7.current = nil
		ref8.current = nil
		callback()
	end, { callback })

	useEffect(
		function()
			if not flag then
				return
			end

			local connections = {}

			if ref2.current then
				table.insert(connections, ref2.current.DragStart:Connect(callback5))
				table.insert(connections, ref2.current.DragContinue:Connect(callback6))
				table.insert(connections, ref2.current.DragEnd:Connect(callback7))
			end

			if ref3.current then
				table.insert(connections, ref3.current.DragStart:Connect(callback8))
				table.insert(connections, ref3.current.DragContinue:Connect(callback9))
				table.insert(connections, ref3.current.DragEnd:Connect(callback10))
			end

			if ref6.current then
				table.insert(connections, ref6.current.DragStart:Connect(callback11))
				table.insert(connections, ref6.current.DragContinue:Connect(callback12))
				table.insert(connections, ref6.current.DragEnd:Connect(callback13))
			end

			if ref4.current then
				table.insert(connections, ref4.current.DragStart:Connect(callback14))
				table.insert(connections, ref4.current.DragContinue:Connect(callback15))
				table.insert(connections, ref4.current.DragEnd:Connect(callback16))
			end

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			flag,
			callback5,
			callback6,
			callback7,
			callback8,
			callback9,
			callback10,
			callback11,
			callback12,
			callback13,
			callback14,
			callback15,
			callback16,
		}
	)

	return {
		dragContainerRef = ref,
		leftHandleRef = ref2,
		rightHandleRef = ref3,
		scrubberDisplayRef = ref5,
		scrubberRef = ref6,
		segmentRef = ref4,
		leftHandlePosition = leftHandlePosition,
		rightHandlePosition = rightHandlePosition,
	}
end

return useTrimDragController