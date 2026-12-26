local Package = script.Parent.Parent
local parent = Package.Parent

local CapturesCommon = require(parent.CapturesCommon)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local useAnimatedBinding = ReactOtter.useAnimatedBinding
local useCallback = React.useCallback
local useDeviceInsets = require(parent.Responsive).useDeviceInsets
local useEffect = React.useEffect
local useGuiInset = CapturesCommon.Hooks.useGuiInset
local useRef = React.useRef
local useState = React.useState

local CaptureControlsConfiguration = require(Package.Utils.CaptureControlsConfiguration)

local SnapDirection = require(Package.Enums.SnapDirection)
local FFlagCapturesDragAreaExpandHorizontal = require(Package.Flags.FFlagCapturesDragAreaExpandHorizontal)
local FFlagCapturesDragAreaExpandVertical = require(Package.Flags.FFlagCapturesDragAreaExpandVertical)
local FFlagCapturesEntrypointDraggedEvent = require(Package.Flags.FFlagCapturesEntrypointDraggedEvent)
local uiDragDetectorFixEventPositionEnabled = game:GetEngineFeature("UIDragDetectorFixEventPositionEnabled")

local options = { x = 0.5, y = 0.5 }
local v = { xOffset = -100, yOffset = -100 }
local vector2 = Vector2.new(1, 0.5)
local Right = SnapDirection.Right

local options2 = { duration = 0.4, easingStyle = { 0.19, 1, 0.22, 1 } }

local function validateRefs(items): boolean
	for _, item in items do
		if item.current == nil then
			return false
		end

		if item.current.AbsoluteSize.X <= 0 or item.current.AbsoluteSize.Y <= 0 then
			return false
		end
	end

	return true
end

local function clampItemPosition(
	vector2: Vector2,
	vector: Vector2,
	absolutePosition: Vector2,
	absoluteSize: Vector2,
	current: Vector2,
	rightX: number?
): Vector2
	local vector_2 = vector2 - absolutePosition
	local v = if FFlagCapturesDragAreaExpandHorizontal then 8 else 50
	local min = v
	local y = if FFlagCapturesDragAreaExpandVertical then 0 else current.Y

	local x
	if FFlagCapturesDragAreaExpandVertical and vector_2.Y < current.Y then
		local min2 = math.min(rightX or math.huge, absoluteSize.X - v)
		local flag = min2 - current.X >= vector.X

		local flag2 = rightX ~= nil and rightX < vector_2.X + vector.X
		if not flag or flag2 or vector_2.X + vector.X < current.X then
			y = current.Y
		else
			min = math.max(min, current.X)
			x = min2 - vector.X
		end
	end

	local max = x or absoluteSize.X - vector.X - v
	if FFlagCapturesDragAreaExpandHorizontal or FFlagCapturesDragAreaExpandVertical then
		max = math.max(max, min)
	end

	local x2, y2 = min, y
	if absoluteSize.X - min > vector.X then
		x2 = math.clamp(vector_2.X, min, max)
	end

	if absoluteSize.Y - y > vector.Y then
		y2 = math.clamp(vector_2.Y, y, absoluteSize.Y - vector.Y)
	end

	return Vector2.new(x2, y2)
end

local function getSnapPosition(
	vector: Vector2,
	vector_2: Vector2,
	absolutePosition: Vector2,
	absoluteSize: Vector2,
	vector_3: Vector2,
	current: Vector2,
	rightX: number?
)
	local vector2 = Vector2.new(absoluteSize.X * vector_3.X, absoluteSize.Y * vector_3.Y)

	local vector2_2 = Vector2.new(vector.X * vector_2.X, vector.Y * vector_2.Y)

	local sum = vector2 - vector2_2 + absolutePosition

	local clampedItemPosition = clampItemPosition(
		sum,
		vector,
		absolutePosition,
		absoluteSize,
		current,
		rightX
	)

	return clampedItemPosition
end

local function getSnapAnchorPoint(vector2: Vector2, absolutePosition: Vector2, absoluteSize: Vector2, current: Vector2)
	local vector = vector2 - absolutePosition

	local vectors = {
		Vector2.new(0, math.max(vector.Y, current.Y)),
		Vector2.new(absoluteSize.X, vector.Y),
		Vector2.new(math.max(vector.X, current.X), 0),
		Vector2.new(vector.X, absoluteSize.Y),
	}

	table.sort(vectors, function(a, b)
		return (a - vector).Magnitude < (b - vector).Magnitude
	end)

	local vector_2 = vectors[1]
	local distance = (vector_2 - vector).Magnitude
	return vector_2 / absoluteSize, distance
end

local function getSnapDirectionFromAnchorPoint(vector: Vector2) -- 2 equivalent calls inferred from this helper
	if vector.X == 0 then
		return SnapDirection.Left
	elseif vector.X == 1 then
		return SnapDirection.Right
	elseif vector.Y == 0 then
		return SnapDirection.Top
	end
	return SnapDirection.Bottom
end

local function getShouldRotate(isItemHorizontal: boolean, vector: Vector2) -- 2 equivalent calls inferred from this helper
	local flag = vector.X == 0 or vector.X == 1
	local flag2 = vector.Y == 0 or vector.Y == 1
	local shouldRotate = false

	if flag and flag2 then
		shouldRotate = false
	elseif flag2 and not isItemHorizontal or flag and isItemHorizontal then
		shouldRotate = true
	end

	return shouldRotate
end

local function useCaptureControlsController(flag: boolean, current: Vector2, lastRightX: number?, callback)
	local ref = useRef(current)

	local ref2 = if FFlagCapturesDragAreaExpandVertical
		then useRef({
			rightX = lastRightX,
			lastRightX = lastRightX,
			refreshPending = false,
			refreshPosition = nil,
		})
		else nil

	if ref2 then
		ref2.current.rightX = lastRightX
	end
	local ref3 = if FFlagCapturesEntrypointDraggedEvent then useRef(false) else nil
	local ref4 = useRef(nil)
	local ref5 = useRef(nil)
	local ref6 = useRef(nil)
	local ref7 = useRef(false)
	local ref8 = useRef(nil)
	local ref9 = useRef(CaptureControlsConfiguration.getStoredSnapAnchorPoint())

	local state, setState = useState(vector2)
	local state2, setState2 = useState(false)
	local isItemHorizontal, setIsItemHorizontal = useState(false)
	local snapDirection, setSnapDirection = useState(Right)

	local guiInset = useGuiInset()
	local deviceInsets = useDeviceInsets()

	local callback2 = useCallback(function()
		ref7.current = false

		if ref2 and ref2.current.refreshPending and ref2.current.refreshPosition then
			ref2.current.refreshPending = false
			ref2.current.refreshPosition()
		end
	end, {})

	local dragItemAnchorPointBinding, fn = useAnimatedBinding(options)

	local dragItemPositionBinding, fn2 = useAnimatedBinding(v, callback2)

	useEffect(
		function()
			if not flag or not validateRefs({ ref6, ref4 }) then
				return
			end

			assert(ref6.current ~= nil, "dragItemRef is nil")
			assert(ref4.current ~= nil, "dragContainerRef is nil")

			ref.current = current
			if ref2 then
				ref2.current.lastRightX = ref2.current.rightX
			end

			local refCurrent = ref9.current

			setState(refCurrent)
			setSnapDirection(getSnapDirectionFromAnchorPoint(refCurrent)) -- inferred equivalent call

			local absoluteSize = ref6.current.AbsoluteSize
			local anchorPoint = ref6.current.AnchorPoint

			if getShouldRotate(isItemHorizontal, refCurrent) then -- inferred equivalent call
				absoluteSize = Vector2.new(absoluteSize.Y, absoluteSize.X)
				anchorPoint = Vector2.new(anchorPoint.Y, anchorPoint.X)
				fn({
					x = ReactOtter.ease(anchorPoint.X, options2),
					y = ReactOtter.ease(anchorPoint.Y, options2),
				})
				setIsItemHorizontal(not isItemHorizontal)
			end

			local snapPosition = getSnapPosition(
				absoluteSize,
				anchorPoint,
				ref4.current.AbsolutePosition,
				ref4.current.AbsoluteSize,
				refCurrent,
				current,
				if ref2 then ref2.current.rightX else nil
			)

			local vector2 = Vector2.new(absoluteSize.X * anchorPoint.X, absoluteSize.Y * anchorPoint.Y)

			fn2({
				xOffset = ReactOtter.instant(snapPosition.X + vector2.X),
				yOffset = ReactOtter.instant(snapPosition.Y + vector2.Y),
			})
		end,
		{
			flag,
			current,
			fn,
			fn2,
		}
	)

	local refreshPosition = useCallback(
		function()
			if ref2 and flag and ref7.current then
				ref2.current.refreshPending = true
				return
			end

			if ref2 and state2 then
				return
			end

			if not flag or ref7.current or not validateRefs({ ref6, ref4 }) then
				return
			end

			assert(ref6.current ~= nil, "dragItemRef is nil")
			assert(ref4.current ~= nil, "dragContainerRef is nil")

			local absoluteSize = ref6.current.AbsoluteSize
			local anchorPoint = ref6.current.AnchorPoint

			local snapPosition = getSnapPosition(
				absoluteSize,
				anchorPoint,
				ref4.current.AbsolutePosition,
				ref4.current.AbsoluteSize,
				state,
				current,
				lastRightX
			)

			local vector2 = Vector2.new(absoluteSize.X * anchorPoint.X, absoluteSize.Y * anchorPoint.Y)

			fn2({
				xOffset = ReactOtter.instant(snapPosition.X + vector2.X),
				yOffset = ReactOtter.instant(snapPosition.Y + vector2.Y),
			})
		end,
		{
			flag,
			current,
			lastRightX,
			state,
			state2,
			fn2,
		}
	)

	if ref2 then
		ref2.current.refreshPosition = refreshPosition
	end

	local callback3 = useCallback(
		function(vector: Vector2)
			if not flag or state2 or not validateRefs({ ref4, ref6 }) then
				return
			end

			assert(ref6.current ~= nil, "dragItemRef is nil")
			assert(ref4.current ~= nil, "dragContainerRef is nil")

			local difference = vector - Vector2.new(guiInset.left + deviceInsets.left, guiInset.top + deviceInsets.top)
			setState2(true)
			if ref3 then
				ref3.current = false
			end

			local absoluteSize = ref6.current.AbsoluteSize
			local absolutePosition = ref6.current.AbsolutePosition
			local _anchorPoint = ref6.current.AnchorPoint

			local clampedItemPosition = clampItemPosition(
				absolutePosition,
				absoluteSize,
				ref4.current.AbsolutePosition,
				ref4.current.AbsoluteSize,
				current,
				lastRightX
			)

			local vector2 = Vector2.new(
				if isItemHorizontal then ((if uiDragDetectorFixEventPositionEnabled then vector else difference).X - absolutePosition.X) / absoluteSize.X else 0.5,
				if isItemHorizontal then 0.5 else ((if uiDragDetectorFixEventPositionEnabled then vector else difference).Y - absolutePosition.Y) / absoluteSize.Y
			)

			fn({
				x = ReactOtter.instant(vector2.X),
				y = ReactOtter.instant(vector2.Y),
			})

			local vector2_2 = Vector2.new(absoluteSize.X * vector2.X, absoluteSize.Y * vector2.Y)

			fn2({
				xOffset = ReactOtter.instant(clampedItemPosition.X + vector2_2.X),
				yOffset = ReactOtter.instant(clampedItemPosition.Y + vector2_2.Y),
			})
		end,
		{
			flag,
			current,
			lastRightX,
			clampItemPosition,
			if uiDragDetectorFixEventPositionEnabled then nil else deviceInsets,
			if uiDragDetectorFixEventPositionEnabled then nil else guiInset,
			state2,
			isItemHorizontal,
			fn2,
			fn,
		}
	)

	local callback4 = useCallback(
		function(vector: Vector2, flag: boolean)
			if not validateRefs({ ref6, ref4 }) then
				return
			end

			assert(ref6.current ~= nil, "dragItemRef is nil")
			assert(ref4.current ~= nil, "dragContainerRef is nil")

			local difference = vector - Vector2.new(guiInset.left + deviceInsets.left, guiInset.top + deviceInsets.top)

			local absolutePosition = ref4.current.AbsolutePosition
			local absoluteSize = ref4.current.AbsoluteSize

			local snapAnchorPoint, distance = getSnapAnchorPoint(
				if uiDragDetectorFixEventPositionEnabled then vector else difference,
				absolutePosition,
				absoluteSize,
				current
			)

			local flag2 = distance < 70 or not flag

			local absoluteSize2 = ref6.current.AbsoluteSize
			local anchorPoint = ref6.current.AnchorPoint

			local shouldRotate = getShouldRotate(isItemHorizontal, snapAnchorPoint) -- inferred equivalent call

			if flag2 and shouldRotate then
				absoluteSize2 = Vector2.new(absoluteSize2.Y, absoluteSize2.X)
				anchorPoint = Vector2.new(anchorPoint.Y, anchorPoint.X)
				fn({
					x = ReactOtter.instant(anchorPoint.X),
					y = ReactOtter.instant(anchorPoint.Y),
				})
				setIsItemHorizontal(not isItemHorizontal)
			end

			local vector2 = Vector2.new(absoluteSize2.X * anchorPoint.X, absoluteSize2.Y * anchorPoint.Y)

			local position
			if flag2 then
				position = getSnapPosition(
					absoluteSize2,
					anchorPoint,
					absolutePosition,
					absoluteSize,
					snapAnchorPoint,
					current,
					lastRightX
				)
			else
				position = clampItemPosition(
					(if uiDragDetectorFixEventPositionEnabled then vector else difference) - vector2,
					absoluteSize2,
					absolutePosition,
					absoluteSize,
					current,
					lastRightX
				)
			end

			if flag then
				fn2({
					xOffset = ReactOtter.instant(position.X + vector2.X),
					yOffset = ReactOtter.instant(position.Y + vector2.Y),
				})
			else
				ref7.current = true
				fn2({
					xOffset = ReactOtter.ease(position.X + vector2.X, options2),
					yOffset = ReactOtter.ease(position.Y + vector2.Y, options2),
				})

				setState(snapAnchorPoint)
				setSnapDirection(getSnapDirectionFromAnchorPoint(snapAnchorPoint)) -- inferred equivalent call

				CaptureControlsConfiguration.setStoredSnapAnchorPoint(snapAnchorPoint)
				ref9.current = snapAnchorPoint
			end
		end,
		{
			current,
			lastRightX,
			if uiDragDetectorFixEventPositionEnabled then nil else deviceInsets,
			if uiDragDetectorFixEventPositionEnabled then nil else guiInset,
			isItemHorizontal,
			fn2,
			fn,
		}
	)

	local callback5 = useCallback(function(vector2: Vector2)
		if not flag or not state2 then
			return
		end

		if ref3 then
			ref3.current = true
		end
		callback4(vector2, true)
	end, { flag, callback4, state2 })

	local callback6 = useCallback(function(vector2: Vector2)
		if not flag or not state2 then
			return
		end

		callback4(vector2, false)
		setState2(false)

		if ref3 and ref3.current and callback then
			ref3.current = false
			callback()
		end
	end, { flag, callback4, state2, if ref3 then callback else nil })

	useEffect(function()
		if not flag then
			return
		end

		if ref.current ~= current then
			ref.current = current
			refreshPosition()
		end
	end, { flag, current, refreshPosition })

	if FFlagCapturesDragAreaExpandVertical then
		useEffect(function()
			local current = assert(ref2, "rowStateRef is set when vertical expansion is enabled").current
			if not flag or current.lastRightX == lastRightX then
				return
			end

			current.lastRightX = lastRightX
			refreshPosition()
		end, { flag, lastRightX, refreshPosition })
	end

	useEffect(function()
		if not flag then
			return
		end

		local connections = {}
		if ref5.current ~= nil then
			table.insert(connections, ref5.current.DragStart:Connect(callback3))
			table.insert(connections, ref5.current.DragContinue:Connect(callback5))
			table.insert(connections, ref5.current.DragEnd:Connect(callback6))
		end

		if ref4.current ~= nil then
			table.insert(
				connections,
				ref4.current:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshPosition)
			)
		end

		if ref6.current ~= nil then
			table.insert(
				connections,
				ref6.current:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshPosition)
			)
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { flag, callback3, callback5, callback6, refreshPosition })

	return {
		dragContainerRef = ref4,
		dragDetectorRef = ref5,
		dragItemAnchorPointBinding = dragItemAnchorPointBinding,
		dragItemPositionBinding = dragItemPositionBinding,
		dragItemRef = ref6,
		isItemHorizontal = isItemHorizontal,
		screenshotButtonRef = ref8,
		snapDirection = snapDirection,
	}
end

return useCaptureControlsController