-- 14 of 14 functions are the same as in Otter 1.3.7 (Roblox/otter, MIT) and take their names from there

local types = require(script.Parent.types)

local function linear(p: number, _): number
	return p
end

local function quad(p: number, _): number
	return p * p
end

local function cubic(p: number, _): number
	return p * p * p
end

local function quart(t: number, _s): number
	return t * t * t * t
end

local function quint(t: number, _s): number
	return t * t * t * t * t
end

local function exponential(t: number, _s): number
	return if t == 0 then 0 else math.pow(2, (t - 1) * 10)
end

local function sine(t: number, _s): number
	return 1 - math.cos(t * math.pi / 2)
end

local function elastic(t: number, _s): number
	if t == 0 then
		return 0
	elseif t == 1 then
		return 1
	end
	return -math.pow(2, t * 10 - 10) * math.sin((t * 10 - 10.75) * math.rad(120))
end

local function back(t: number, _s): number
	return t * 2.70158 * t * t - t * 1.70158 * t
end

local function easeOutBounce(t: number): number -- 1 equivalent call inferred from this helper
	if t < 4 / 11 then
		return t * 7.5625 * t
	elseif t < 8 / 11 then
		return (t - 6 / 11) * 7.5625 * (t - 6 / 11) + 0.75
	elseif t < 10 / 11 then
		return (t - 9 / 11) * 7.5625 * (t - 9 / 11) + 0.9375
	end
	return (t - 21 / 22) * 7.5625 * (t - 21 / 22) + 0.984375
end

local function bounce(t: number, _s)
	return 1 - easeOutBounce(1 - t) -- inferred equivalent call
end

local function circular(t: number, _s): number
	return -(math.sqrt(1 - t * t) - 1)
end

local function evaluateBezier(t: number, p1: number, p2: number): number -- 3 equivalent calls inferred from this helper
	local oneMinusT = 1 - t
	local oneMinusT2 = oneMinusT * oneMinusT
	local t2 = t * t

	return oneMinusT2 * 3 * t * p1 + oneMinusT * 3 * t2 * p2 + t * t2
end

local function cubicBezier(t: number, values)
	assert(typeof(values) == "table", "Expected values to be a table")
	assert(#values == 4, "Expected values to have 4 elements")

	local x1, y1, x2, y2 = table.unpack(values)

	assert(x1 >= 0 and x1 <= 1, "x1 must be between 0 and 1")
	assert(x2 >= 0 and x2 <= 1, "x2 must be between 0 and 1")

	if t <= 0 then
		return 0
	end
	if t >= 1 then
		return 1
	end

	local left = 0
	local right = 1

	local iterationCount = 0

	for _ = 1, 10 do
		iterationCount += 1
		local mid = (left + right) / 2
		local x = evaluateBezier(mid, x1, x2) -- inferred equivalent call
		local finalError = math.abs(x - t)

		if finalError < 0.0001 then
			return evaluateBezier(mid, y1, y2) -- inferred equivalent call
		elseif x < t then
			left = mid
		else
			right = mid
		end
	end

	return evaluateBezier((left + right) / 2, y1, y2) -- inferred equivalent call
end

local easingFunctions = {
	[Enum.EasingStyle.Linear] = linear,
	[Enum.EasingStyle.Quad] = quad,
	[Enum.EasingStyle.Cubic] = cubic,
	[Enum.EasingStyle.Quart] = quart,
	[Enum.EasingStyle.Quint] = quint,
	[Enum.EasingStyle.Exponential] = exponential,
	[Enum.EasingStyle.Sine] = sine,
	[Enum.EasingStyle.Back] = back,
	[Enum.EasingStyle.Bounce] = bounce,
	[Enum.EasingStyle.Elastic] = elastic,
	[Enum.EasingStyle.Circular] = circular,
}

local function ease(goalPosition: number, inputOptions)
	local duration = if inputOptions and inputOptions.duration then inputOptions.duration else 1
	local easingStyle =
		if inputOptions and inputOptions.easingStyle then inputOptions.easingStyle else Enum.EasingStyle.Linear

	local easingFunction = if typeof(easingStyle) == "EnumItem" or typeof(easingStyle) == "string"
		then easingFunctions[easingStyle]
		else cubicBezier

	local function step(state, dt: number)
		local p0 = if state.initialValue ~= nil then state.initialValue else state.value or 0
		local elapsed = (state.elapsed or 0) + dt

		if state.goal and goalPosition ~= state.goal then
			p0 = state.value
			elapsed = 0
		end

		local progress = math.min(elapsed / duration, 1)
		local easedT = easingFunction(progress, easingStyle)

		local p1 = p0 + (goalPosition - p0) * easedT
		local complete = elapsed >= duration or p0 == goalPosition

		if complete then
			p1 = goalPosition

			p0 = goalPosition
			elapsed = 0
		end

		return {
			initialValue = p0,
			goal = goalPosition,
			value = p1,
			elapsed = elapsed,
			complete = complete,
		}
	end

	return {
		step = step,
		startingValue = if inputOptions then inputOptions.startingValue else nil,
	}
end

return ease