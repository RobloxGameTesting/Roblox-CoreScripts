local defaults = table.freeze({
	jumpDistance = math.huge,
	frequency = 2.5,
	approachDistance = 1,
	landingDistance = 1,
})

local ScrollMotion = {}

ScrollMotion.defaults = defaults

function ScrollMotion.isAtRest(p: number, p2: number, velocity: number): boolean
	return math.abs(p2 - p) < 0.5 and math.abs(velocity) < 10
end

local function isFar(jumpDistance: number, value: number, p: number): boolean -- 2 equivalent calls inferred from this helper
	return math.abs(value) > jumpDistance * p
end

local function assertPositive(value: number?, p: string, label: string, flag: boolean?) -- 3 equivalent calls inferred from this helper
	assert(
		value == nil or type(value) == "number" and value > 0 and (flag or value < math.huge),
		`{label}: {p} must be a positive number`
	)
end

local function assertNonNegative(distance: number?, p: string, label: string) -- 2 equivalent calls inferred from this helper
	assert(
		distance == nil or type(distance) == "number" and distance >= 0 and distance < math.huge,
		`{label}: {p} must be a finite non-negative number`
	)
end

function ScrollMotion.validate(data, p: string)
	if data == nil then
		return
	end
	assertPositive(data.jumpDistance, "jumpDistance", p, true) -- inferred equivalent call
	assertPositive(data.frequency, "frequency", p) -- inferred equivalent call
	assertPositive(data.cruiseSpeed, "cruiseSpeed", p) -- inferred equivalent call
	assertNonNegative(data.approachDistance, "approachDistance", p) -- inferred equivalent call
	assertNonNegative(data.landingDistance, "landingDistance", p) -- inferred equivalent call
end

function ScrollMotion.resolve(a, b)
	local a2 = a or {}
	local b2 = b or {}
	local frequency = a2.frequency or b2.frequency or 2.5
	return table.freeze({
		jumpDistance = a2.jumpDistance or b2.jumpDistance or defaults.jumpDistance,
		frequency = frequency,
		approachDistance = a2.approachDistance or b2.approachDistance or defaults.approachDistance,
		cruiseSpeed = a2.cruiseSpeed or b2.cruiseSpeed or 2 * math.pi * frequency,
		landingDistance = a2.landingDistance or b2.landingDistance or defaults.landingDistance,
	})
end

function ScrollMotion.start(p: number, p2: number, p3: number, velocity: number, profile)
	return {
		phase = isFar(profile.jumpDistance, p2 - p, p3) and "approach" or "land", -- inferred equivalent call
		velocity = velocity,
		approached = 0,
		profile = profile,
		angularFrequency = 2 * math.pi * profile.frequency,
	}
end

local function land(state, p: number, p2: number, p3: number) -- 1 equivalent call inferred from this helper
	local angularFrequency = state.angularFrequency
	local difference = p - p2
	local velocity = state.velocity
	local sum = velocity + angularFrequency * difference
	local v = math.exp(-angularFrequency * p3)
	state.velocity = (velocity - angularFrequency * sum * p3) * v
	return p2 + (difference + sum * p3) * v
end

local function approach(state, p: number, p2: number, p3: number, p4: number) -- 1 equivalent call inferred from this helper
	local angularFrequency = state.angularFrequency
	local product = p2 * state.profile.cruiseSpeed * p3
	local velocity = state.velocity
	local v = math.exp(angularFrequency * -2 * p4)
	state.velocity = product + (velocity - product) * v
	local sum = product * p4 + (velocity - product) * (1 - v) / (angularFrequency * 2)
	state.approached += math.abs(sum)
	return p + sum
end

function ScrollMotion.step(self, dt: number, p: number, p2: number, p3: number)
	assert(p3 >= 0 and p3 < math.huge, "ScrollMotion: dt must be a finite non-negative number")
	local difference = p - dt
	local profile = self.profile
	if self.phase == "approach" then
		if not isFar(profile.jumpDistance, difference, p2) then -- inferred equivalent call
			self.phase = "land"
		elseif self.approached >= profile.approachDistance * p2 then
			local sign = math.sign(difference)
			local min = math.min(
				math.abs(difference),
				math.max(profile.landingDistance * p2, math.abs(self.velocity) / self.angularFrequency)
			)

			dt = p - sign * min
			self.phase = "land"
		else
			return approach(self, dt, math.sign(difference), p2, p3), false -- inferred equivalent call
		end
	end
	local land2 = land(self, dt, p, p3) -- inferred equivalent call
	if ScrollMotion.isAtRest(land2, p, self.velocity) then
		self.velocity = 0
		return p, true
	end
	return land2, false
end

return table.freeze(ScrollMotion)