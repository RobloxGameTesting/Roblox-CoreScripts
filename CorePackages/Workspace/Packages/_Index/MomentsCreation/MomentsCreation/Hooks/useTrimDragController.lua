local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

local useBinding = React.useBinding
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef

local validateRefs = require(MomentsCreation.Utils.validateRefs)
local DragHandle = require(MomentsCreation.Enums.DragHandle)

local MomentsTypes = require(parent.MomentsTypes)

local function initialFraction(time: number?, p: number, p2: number): number -- 2 equivalent calls inferred from this helper
	if time ~= nil and p > 0 then
		return time / p
	end
	return p2
end

local function useTrimDragController(flag: boolean, callback, callback2, callback3, callback4, p, p2: number, callback5)
	local ref = useRef(nil)
	local ref2 = useRef(nil)
	local ref3 = useRef(nil)
	local ref4 = useRef(nil)
	local ref5 = useRef(nil)
	local ref6 = useRef(nil)

	local leftHandlePosition, setLeftHandlePosition = useBinding(initialFraction(if p then p.startTime else nil, p2, 0)) -- inferred equivalent call

	local rightHandlePosition, setRightHandlePosition = useBinding(initialFraction(if p then p.endTime else nil, p2, 1)) -- inferred equivalent call

	local ref7 = useRef(nil)
	local ref8 = useRef(nil)
	local ref9 = useRef(nil)

	local ref10 = useRef(nil)

	local v = if p2 > 0 then 1 / p2 else 0

	local callback6 = useCallback(function()
		if not validateRefs({ ref2 }) or ref10.current then
			return
		end
		ref10.current = DragHandle.LeftHandle
		ref7.current = leftHandlePosition:getValue()
		callback2(DragHandle.LeftHandle)
	end, { callback2 })

	local callback7 = useCallback(function()
		if not validateRefs({ ref7, ref2 }) then
			return
		end
		local current = ref2.current

		local refCurrent = ref7.current

		local clamped = math.clamp(refCurrent + current.DragUDim2.X.Scale, 0, rightHandlePosition:getValue() - v)
		setLeftHandlePosition(clamped)
		if callback5 then
			callback5(DragHandle.LeftHandle, clamped, rightHandlePosition:getValue())
		end
	end, { v, callback5 })

	local callback8 = useCallback(function()
		if ref10.current ~= DragHandle.LeftHandle then
			return
		end
		callback3(leftHandlePosition:getValue() * p2, nil)
		ref10.current = nil
		ref7.current = nil
		callback()
	end, { callback, callback3, p2 })

	local callback9 = useCallback(function()
		if not validateRefs({ ref3 }) or ref10.current then
			return
		end
		ref10.current = DragHandle.RightHandle
		ref8.current = rightHandlePosition:getValue()
		callback2(DragHandle.RightHandle)
	end, { callback2 })

	local callback10 = useCallback(function()
		if not validateRefs({ ref8, ref3 }) then
			return
		end
		local current = ref3.current
		local refCurrent = ref8.current

		local clamped = math.clamp(refCurrent + current.DragUDim2.X.Scale, leftHandlePosition:getValue() + v, 1)
		setRightHandlePosition(clamped)
		if callback5 then
			callback5(DragHandle.RightHandle, leftHandlePosition:getValue(), clamped)
		end
	end, { v, callback5 })

	local callback11 = useCallback(function()
		if ref10.current ~= DragHandle.RightHandle then
			return
		end
		callback3(nil, rightHandlePosition:getValue() * p2)
		ref10.current = nil
		ref8.current = nil
		callback()
	end, { callback, callback3, p2 })

	local callback12 = useCallback(function()
		if not validateRefs({ ref6, ref5 }) or ref10.current then
			return
		end
		ref10.current = DragHandle.Scrubber
		ref9.current = ref5.current.Position.X.Scale
		callback2(DragHandle.Scrubber)
	end, { callback2 })

	local callback13 = useCallback(function()
		if not validateRefs({ ref9, ref6 }) then
			return
		end
		local current = ref6.current
		local refCurrent = ref9.current
		local clamped = math.clamp(refCurrent + current.DragUDim2.X.Scale, 0, 1)
		callback4(clamped)
	end, { callback4 })

	local callback14 = useCallback(function()
		if ref10.current ~= DragHandle.Scrubber then
			return
		end
		ref10.current = nil
		ref9.current = nil
		callback()
	end, { callback })

	local callback15 = useCallback(function()
		if not validateRefs({ ref4 }) or ref10.current then
			return
		end
		ref10.current = DragHandle.Segment
		ref7.current = leftHandlePosition:getValue()
		ref8.current = rightHandlePosition:getValue()
		callback2(DragHandle.Segment)
	end, { callback2 })

	local callback16 = useCallback(function()
		if not validateRefs({
			ref4,
			ref7,
			ref2,
			ref8,
			ref3,
		}) then
			return
		end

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

		setLeftHandlePosition(sum)
		setRightHandlePosition(sum2)

		callback3(sum * p2, sum2 * p2)
	end, { callback3, p2 })

	local callback17 = useCallback(function()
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
				table.insert(connections, ref2.current.DragStart:Connect(callback6))
				table.insert(connections, ref2.current.DragContinue:Connect(callback7))
				table.insert(connections, ref2.current.DragEnd:Connect(callback8))
			end

			if ref3.current then
				table.insert(connections, ref3.current.DragStart:Connect(callback9))
				table.insert(connections, ref3.current.DragContinue:Connect(callback10))
				table.insert(connections, ref3.current.DragEnd:Connect(callback11))
			end

			if ref6.current then
				table.insert(connections, ref6.current.DragStart:Connect(callback12))
				table.insert(connections, ref6.current.DragContinue:Connect(callback13))
				table.insert(connections, ref6.current.DragEnd:Connect(callback14))
			end

			if ref4.current then
				table.insert(connections, ref4.current.DragStart:Connect(callback15))
				table.insert(connections, ref4.current.DragContinue:Connect(callback16))
				table.insert(connections, ref4.current.DragEnd:Connect(callback17))
			end

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			flag,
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
			callback17,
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