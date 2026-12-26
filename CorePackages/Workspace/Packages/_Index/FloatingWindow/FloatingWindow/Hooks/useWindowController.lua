local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local Behaviors = require(Package.Behaviors)
local Corner = require(Package.Corner)
local Edge = require(Package.Edge)
local Geometry = require(Package.Geometry)
local PlacementKind = require(Package.PlacementKind)
local Snap = require(Package.Snap)
local Stash = require(Package.Stash)
local Types = require(Package.Types)

local _ = {
	Idle = "Idle",
	Pressed = "Pressed",
	Dragging = "Dragging",
}

local udim = UDim2.fromScale(0.5, 0.5)

local v = {
	edges = { Edge.Left, Edge.Right },
	minimumHiddenFraction = 0.25,
	visiblePixels = 28,
}
local options = {
	dampingRatio = 1,
	frequency = 4,
}

local function toVector2(vector): Vector2
	return Vector2.new(vector.x, vector.y)
end

local function screenInsetOn(current, fn) -- 1 equivalent call inferred from this helper
	local parent = current.Parent
	local dx = current.AbsolutePosition.X - parent.AbsolutePosition.X
	return if fn == Edge.Left then dx else parent.AbsoluteSize.X - current.AbsoluteSize.X - dx
end

local function toPlacement(corner, edge)
	if edge ~= nil then
		return { kind = PlacementKind.Stashed, edge = edge }
	end
	if corner ~= nil then
		return { kind = PlacementKind.CornerDocked, corner = corner }
	end
	return { kind = PlacementKind.Free }
end

local function useWindowController(data)
	local behavior = data.behavior or Behaviors.Contained

	local stashOptions = if data.enableStash and data.draggable ~= false then data.stashOptions or v else nil

	local dragThreshold = data.dragThreshold or 25

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local initialized, setInitialized = React.useState(false)
	local ref3 = React.useRef({})
	local ref4 = React.useRef("Idle")
	local ref5 = React.useRef(Vector2.zero)
	local ref6 = React.useRef(Vector2.zero)

	local ref7 = React.useRef(nil)
	local ref8 = React.useRef(false)
	local ref9 = React.useRef(data.onPlacementChanged)
	ref9.current = data.onPlacementChanged

	local ref10 = React.useRef(false)
	local function setDock(corner, edge)
		local current = ref3.current
		if ref10.current and current.corner == corner and current.edge == edge then
			return
		end
		ref10.current = true
		ref3.current = { corner = corner, edge = edge }
		local refCurrent = ref9.current
		if refCurrent ~= nil then
			refCurrent(toPlacement(corner, edge))
		end
	end

	local callback = React.useCallback(function()
		ref8.current = false
	end, {})

	local state, setState = React.useBinding(Vector2.zero)
	local callback2 = React.useCallback(function(vector)
		setState(toVector2(vector))
	end, {})
	local motor = ReactOtter.useMotor({ x = 0, y = 0 }, callback2, callback)
	local position = React.useMemo(function()
		return state:map(function(vector: Vector2)
			return UDim2.fromOffset(vector.X, vector.Y)
		end)
	end, { state })

	local callback3 = React.useCallback(function(vector: Vector2)
		setState(vector)
		motor({
			x = ReactOtter.instant(vector.X),
			y = ReactOtter.instant(vector.Y),
		})
	end, {})

	local function moveTo(data, flag: boolean) -- 1 equivalent call inferred from this helper
		setDock(data.corner, data.edge)
		if flag then
			ref8.current = true
			motor({
				x = ReactOtter.spring(data.center.X, options),
				y = ReactOtter.spring(data.center.Y, options),
			})
		else
			callback3(data.center)
		end
	end

	local function jumpTo(data) -- 2 equivalent calls inferred from this helper
		moveTo(data) -- inferred equivalent call
	end

	local function animateTo(data) -- 3 equivalent calls inferred from this helper
		moveTo(data, true)
	end

	local function isMounted(): boolean -- 3 equivalent calls inferred from this helper
		return ref.current ~= nil and ref2.current ~= nil
	end

	local function placeFor(center: Vector2)
		local current = ref.current
		return {
			center = center,
			desiredCenter = ref7.current,
			boundsSize = current.AbsoluteSize,
			windowSize = ref2.current.AbsoluteSize,
			dock = ref3.current,
			screenInset = function(p)
				return screenInsetOn(current, p) -- inferred equivalent call
			end,
		}
	end

	local callback4 = React.useCallback(function()
		if not isMounted() then -- inferred equivalent call
			return
		end
		local absoluteSize = ref.current.AbsoluteSize
		local currentAbsoluteSize = ref2.current.AbsoluteSize
		if not Geometry.hasPositiveSize(absoluteSize) or not Geometry.hasPositiveSize(currentAbsoluteSize) then
			return
		end

		local flag = ref7.current == nil
		if flag then
			ref7.current = Geometry.resolveCenter(data.initialCenter or udim, absoluteSize)
		elseif ref4.current ~= "Idle" then
			return
		end

		local center = if flag then ref7.current else state:getValue()
		local place = placeFor(center)
		local rest = Snap[behavior].rest(place)
		if stashOptions ~= nil then
			rest = Stash.rest(rest, place, stashOptions)
		end
		if ref8.current then
			animateTo(rest) -- inferred equivalent call
		else
			jumpTo(rest) -- inferred equivalent call
		end

		if flag then
			setInitialized(true)
		end
	end, { behavior, data.initialCenter, stashOptions })
	local ref11 = React.useRef(callback4)
	ref11.current = callback4

	React.useLayoutEffect(function()
		callback4()
	end, { callback4 })

	React.useLayoutEffect(function()
		if ref4.current == "Idle" then
			return
		end
		ref4.current = "Idle"
		ref11.current()
	end, { data.draggable, data.dragInputTarget })

	local onDragContinue = React.useCallback(function(_, vector2: Vector2)
		if not isMounted() then -- inferred equivalent call
			return nil
		end
		local difference = vector2 - ref5.current
		local magnitude = difference.Magnitude
		if ref4.current == "Pressed" and magnitude <= dragThreshold then
			return nil
		end
		ref4.current = "Dragging"

		local clamped = math.max(magnitude - dragThreshold, 0)
		local v = if magnitude > 0 then difference.Unit * clamped else Vector2.zero
		local current = ref6.current + v
		ref7.current = current
		local place = placeFor(current)
		local v2
		if stashOptions ~= nil then
			v2 = Stash.follow(place, stashOptions)
		else
			v2 = Geometry.clampCenter(place.center, place.boundsSize, place.windowSize)
		end
		callback3(v2)
		return v2
	end, { dragThreshold, stashOptions })

	local onDragStart = React.useCallback(function(_, current: Vector2)
		ref8.current = false
		local value = state:getValue()
		callback3(value)
		ref5.current = current
		ref6.current = value
		ref4.current = "Pressed"
	end, {})

	local onDragEnd = React.useCallback(function(_, vector2: Vector2)
		if not isMounted() then -- inferred equivalent call
			ref4.current = "Idle"
			return
		end
		local center = onDragContinue(nil, vector2)
		ref4.current = "Idle"
		local entry = Snap[behavior]

		if center == nil then
			local hasEdge = ref3.current.edge ~= nil
			animateTo(entry.rest(placeFor(ref6.current))) -- inferred equivalent call
			if not hasEdge and data.onActivated ~= nil then
				data.onActivated()
			end
			return
		end

		local place = placeFor(center)
		local result = entry.release(place)
		if stashOptions ~= nil then
			result = Stash.release(result, place, stashOptions)
		end
		if result.edge ~= nil or entry.animateRelease then
			animateTo(result) -- inferred equivalent call
		else
			jumpTo(result) -- inferred equivalent call
		end
	end, { behavior, onDragContinue, data.onActivated, stashOptions })

	return {
		boundsRef = ref,
		initialized = initialized,
		onDragContinue = onDragContinue,
		onDragEnd = onDragEnd,
		onDragStart = onDragStart,
		position = position,
		refit = callback4,
		windowRef = ref2,
	}
end

return useWindowController