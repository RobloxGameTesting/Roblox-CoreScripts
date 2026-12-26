-- 3 of 3 functions are the same as in Otter 0.1.4 (Roblox/otter, MIT) and take their names from there

local assign = require(script.Parent.assign)

local abs = math.abs
local exp = math.exp
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt

local function step(self, state, dt)
	local __dampingRatio = self.__dampingRatio
	local f = self.__frequency * 2 * math.pi
	local __goalPosition = self.__goalPosition
	local velLimit = self.__restingVelocityLimit
	local posLimit = self.__restingPositionLimit

	local p0 = state.value
	local v0 = state.velocity or 0

	local offset = p0 - __goalPosition
	local decay = exp(-dt * __dampingRatio * f)
	local p1, v1

	if __dampingRatio == 1 then
		p1 = (v0 * dt + offset * (f * dt + 1)) * decay + __goalPosition
		v1 = (v0 - f * dt * (offset * f + v0)) * decay
	elseif __dampingRatio < 1 then
		local remaining = sqrt(1 - __dampingRatio * __dampingRatio)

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

		p1 = (offset * (cos2 + __dampingRatio * z) + v0 * y) * decay + __goalPosition
		v1 = (v0 * (cos2 - z * __dampingRatio) - offset * (z * f)) * decay
	else
		local sqrt2 = sqrt(__dampingRatio * __dampingRatio - 1)

		local r1 = -f * (__dampingRatio - sqrt2)
		local r2 = -f * (__dampingRatio + sqrt2)

		local co2 = (v0 - r1 * offset) / (2 * f * sqrt2)
		local e1 = (offset - co2) * exp(r1 * dt)
		local e2 = co2 * exp(r2 * dt)

		p1 = e1 + e2 + __goalPosition
		v1 = r1 * e1 + r2 * e2
	end

	local positionOffset = abs(p1 - self.__goalPosition)
	local velocityOffset = abs(v1)

	local complete = velLimit > velocityOffset and posLimit > positionOffset

	if complete then
		p1 = self.__goalPosition
		v1 = 0
	end

	return {
		value = p1,
		velocity = v1,
		complete = complete,
	}
end

local function spring(goalPosition, inputOptions)
	assert(typeof(goalPosition) == "number")

	local options = {
		dampingRatio = 1,
		frequency = 1,
		restingVelocityLimit = 0.001,
		restingPositionLimit = 0.01,
	}

	if inputOptions ~= nil then
		assert(typeof(inputOptions) == "table")
		assign(options, inputOptions)
	end

	local dampingRatio = options.dampingRatio
	local frequency = options.frequency
	local restingVelocityLimit = options.restingVelocityLimit
	local restingPositionLimit = options.restingPositionLimit

	assert(typeof(dampingRatio) == "number")
	assert(typeof(frequency) == "number")
	assert(typeof(restingVelocityLimit) == "number")
	assert(typeof(restingPositionLimit) == "number")

	assert(restingVelocityLimit >= 0, "Expected restingVelocityLimit >= 0")
	assert(restingPositionLimit >= 0, "Expected restingPositionLimit >= 0")

	return {
		__dampingRatio = dampingRatio,
		__frequency = frequency,
		__restingVelocityLimit = restingVelocityLimit,
		__restingPositionLimit = restingPositionLimit,
		__goalPosition = goalPosition,
		step = step,
	}
end

return spring