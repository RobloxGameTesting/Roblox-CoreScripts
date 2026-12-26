-- 4 of 4 functions are the same as in Otter 1.3.7 (Roblox/otter, MIT) and take their names from there

local Packages = script.Parent.Parent
local assign = require(Packages.Collections).Object.assign

local types = require(script.Parent.types)

local abs = math.abs
local exp = math.exp
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt

local function translateParameters(damping: number, stiffness: number, mass: number): (number, number) -- 1 equivalent call inferred from this helper
	local dampingRatio = damping / (sqrt(mass * stiffness) * 2)
	local frequency = sqrt(stiffness / mass) / 2 / math.pi
	return dampingRatio, frequency
end

local function spring(goalPosition: number, inputOptions)
	local options = {
		dampingRatio = 1,
		frequency = 1,
		restingVelocityLimit = 0.001,
		restingPositionLimit = 0.01,
	}

	if inputOptions ~= nil then
		assign(options, inputOptions)
	end

	local dampingRatio, frequency
	local velLimit = options.restingVelocityLimit
	local posLimit = options.restingPositionLimit

	local damping = options.damping
	local stiffness = options.stiffness
	local mass = options.mass

	if typeof(damping) == "number" and typeof(stiffness) == "number" and typeof(mass) == "number" then
		dampingRatio, frequency = translateParameters(damping, stiffness, mass) -- inferred equivalent call
	else
		dampingRatio = options.dampingRatio
		frequency = options.frequency
	end

	local dampingRatio2 = dampingRatio
	local f = frequency * 2 * math.pi

	assert(velLimit >= 0, "Expected restingVelocityLimit >= 0")
	assert(posLimit >= 0, "Expected restingPositionLimit >= 0")

	local function step(state, dt: number)
		local p0 = state.value
		local v0 = state.velocity or 0

		local offset = p0 - goalPosition
		local decay = exp(-dt * dampingRatio2 * f)
		local p1, v1

		if dampingRatio2 == 1 then
			p1 = (v0 * dt + offset * (f * dt + 1)) * decay + goalPosition
			v1 = (v0 - f * dt * (offset * f + v0)) * decay
		elseif dampingRatio2 < 1 then
			local remaining = sqrt(1 - dampingRatio2 * dampingRatio2)

			local cos2 = cos(f * remaining * dt)
			local sin2 = sin(f * remaining * dt)

			local z

			if remaining > 0.0001 then
				z = sin2 / remaining
			else
				local a = dt * f
				z = a
					+ (a * a * (remaining * remaining) * (remaining * remaining) / 20 - remaining * remaining)
						* (a * a * a)
						/ 6
			end

			local y

			if f * remaining > 0.0001 then
				y = sin2 / (f * remaining)
			else
				local b = f * remaining
				y = dt + (dt * dt * (b * b) * (b * b) / 20 - b * b) * (dt * dt * dt) / 6
			end

			p1 = (offset * (cos2 + dampingRatio2 * z) + v0 * y) * decay + goalPosition
			v1 = (v0 * (cos2 - z * dampingRatio2) - offset * (z * f)) * decay
		else
			local sqrt2 = sqrt(dampingRatio2 * dampingRatio2 - 1)

			local r1 = -f * (dampingRatio2 - sqrt2)
			local r2 = -f * (dampingRatio2 + sqrt2)

			local co2 = (v0 - r1 * offset) / (2 * f * sqrt2)
			local e1 = (offset - co2) * exp(r1 * dt)
			local e2 = co2 * exp(r2 * dt)

			p1 = e1 + e2 + goalPosition
			v1 = r1 * e1 + r2 * e2
		end

		local positionOffset = abs(p1 - goalPosition)
		local velocityOffset = abs(v1)

		local complete = velocityOffset < velLimit and positionOffset < posLimit

		if complete then
			p1 = goalPosition
			v1 = 0
		end

		return {
			value = p1,
			velocity = v1,
			complete = complete,
		}
	end

	return {
		step = step,
		startingValue = if inputOptions then inputOptions.startingValue else nil,
	}
end

return spring