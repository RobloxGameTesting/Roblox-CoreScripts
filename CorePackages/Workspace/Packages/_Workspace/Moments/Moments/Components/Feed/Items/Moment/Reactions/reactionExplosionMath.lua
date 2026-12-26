local function clamp(value: number, low: number, high: number): number -- 2 equivalent calls inferred from this helper
	return math.max(low, math.min(high, value))
end

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function easeOutQuint(t: number): number -- 1 equivalent call inferred from this helper
	return 1 - (1 - t) ^ 5
end

local function easeOutQuad(t: number): number -- 1 equivalent call inferred from this helper
	return 1 - (1 - t) ^ 2
end

local function easeInQuad(t: number): number -- 1 equivalent call inferred from this helper
	return t * t
end

local function popScale(t: number) -- 1 equivalent call inferred from this helper
	if t <= 0 then
		return 0
	elseif t < 0.15 then
		local easeOutQuad2 = easeOutQuad(t / 0.15) -- inferred equivalent call
		return easeOutQuad2 * 1.15 + 0
	elseif t < 0.35 then
		local v = (t - 0.15) / 0.19999999999999998
		return v * -0.1499999999999999 + 1.15
	end

	return 1
end

local function fadeTransparency(t: number) -- 1 equivalent call inferred from this helper
	if t <= 0.55 then
		return 0
	end

	return clamp(easeInQuad((t - 0.55) / 0.44999999999999996), 0, 1) -- inferred equivalent call
end

local function solveParticle(p: number, data)
	local t = clamp(p, 0, 1) -- inferred equivalent call
	local product = data.reach * easeOutQuint(t) -- inferred equivalent call
	local product2 = t * 170 * t
	local product3 = math.sin(data.angle) * product

	local v = if product3 >= 0 then 1.5 else 0.6
	return {
		x = math.cos(data.angle) * product * 1.4,
		y = product3 * v + product2,
		rotation = data.spin * t,
		scale = data.sizeScale * popScale(t), -- inferred equivalent call
		transparency = fadeTransparency(t), -- inferred equivalent call
	}
end

return {
	DURATION = 0.8,
	MAX_REACH = 110,
	REACH_MIN_FACTOR = 0.7,
	REACH_RANGE = 0.3,
	GRAVITY = 170,
	X_STRETCH = 1.4,
	Y_SQUASH_UP = 0.6,
	Y_STRETCH_DOWN = 1.5,
	ANGLE_JITTER = 0.5,
	SPIN_MIN = 90,
	SPIN_RANGE = 110,
	SIZE_MIN = 0.85,
	SIZE_RANGE = 0.3,
	MIN_PARTICLES = 12,
	MAX_PARTICLES = 16,
	FADE_START = 0.55,
	OVERSHOOT = 1.15,

	solveParticle = solveParticle,
}