local SnapScroll = script:FindFirstAncestor("SnapScroll")

local FFlagSnapScrollInputImprovements = require(SnapScroll.Flags.FFlagSnapScrollInputImprovements)

local SnapMath = {}

SnapMath.DEFAULT_RELEASE_CONFIG = table.freeze({
	flickVelocity = 400,
	distanceFraction = 0.25,
})

function SnapMath.clampIndex(p: number, max: number): number
	if max < 1 then
		return 1
	end
	return math.clamp(math.round(p), 1, max)
end

function SnapMath.offsetForIndex(p: number, p2: number): number
	return (p - 1) * p2
end

function SnapMath.resolveReleaseIndex(
	p: number,
	p2: number,
	value: number,
	p3: number,
	max: number,
	p4,
	p5: number?,
	flag: boolean?
)
	if p3 <= 0 or max < 1 then
		return 1
	end
	local v = p4 or SnapMath.DEFAULT_RELEASE_CONFIG

	local v2 = p / p3
	local rounded = math.round(v2)
	if math.abs(p - rounded * p3) < 0.5 then
		v2 = rounded
	end

	local sign = 0
	if math.abs(value) >= v.flickVelocity then
		sign = if value > 0 then 1 else -1
	else
		local difference = p2 - p
		if math.abs(difference) >= p3 * v.distanceFraction then
			sign = if difference > 0 then 1 else -1
		end
	end

	local v3
	if sign > 0 then
		v3 = math.floor(v2) + 2
	elseif sign < 0 then
		v3 = math.ceil(v2)
	else
		v3 = rounded + 1
	end
	if FFlagSnapScrollInputImprovements and p5 and sign ~= 0 then
		local product = (p5 - 1 - v2) * sign
		if product > 0 and (flag == true or product <= 1) then
			v3 = p5 + sign
		end
	end
	return SnapMath.clampIndex(v3, max)
end

function SnapMath.stepSpring(p: number, p2: number, p3: number, p4: number, dt: number): (number, number)
	local v = 2 * math.pi * dt
	local difference = p - p3
	local v2 = math.exp(-v * p4)
	local sum = p2 + v * difference

	local product = (difference + sum * p4) * v2
	local product2 = (p2 - sum * v * p4) * v2
	return p3 + product, product2
end

function SnapMath.isSettled(p: number, value: number, p2: number): boolean
	return math.abs(p - p2) < 0.5 and math.abs(value) < 1
end

return SnapMath