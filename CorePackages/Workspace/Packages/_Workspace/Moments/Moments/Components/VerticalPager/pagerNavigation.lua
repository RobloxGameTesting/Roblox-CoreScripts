local v = {
	[Enum.KeyCode.Up] = "VerticalPagerPrevious",
	[Enum.KeyCode.PageUp] = "VerticalPagerPrevious",
	[Enum.KeyCode.Down] = "VerticalPagerNext",
	[Enum.KeyCode.PageDown] = "VerticalPagerNext",
}

local v2 = {
	[Enum.KeyCode.DPadUp] = "VerticalPagerPrevious",
	[Enum.KeyCode.DPadDown] = "VerticalPagerNext",
}

local function buildEventMap(flag: boolean, kind: string)
	if not flag then
		return {}
	end
	local clone = table.clone(v2)
	if kind == "focused" then
		for k, v3 in v do
			clone[k] = v3
		end
	end
	return clone
end

local function thumbstickDirection(value: number, p: number): string?
	if math.abs(value) < p then
		return nil
	end
	return value >= p and "previous" or "next"
end

local function shouldTrackDrag(flag: boolean, flag2: boolean): boolean
	if not flag then
		return true
	end
	return flag2
end

local function resolveWheelGesture(p: number, p2: number, p3: number): (boolean, number)
	return p3 <= p - p2, p
end

return {
	PREVIOUS_EVENT = "VerticalPagerPrevious",
	NEXT_EVENT = "VerticalPagerNext",
	KEYBOARD_KEY_EVENTS = v,
	DPAD_KEY_EVENTS = v2,
	buildEventMap = buildEventMap,
	thumbstickDirection = thumbstickDirection,
	shouldTrackDrag = shouldTrackDrag,
	resolveWheelGesture = resolveWheelGesture,
}