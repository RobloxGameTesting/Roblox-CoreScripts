local function rescaleAxis(value: number, p: number): number -- 3 equivalent calls inferred from this helper
	return math.max(math.abs(value) - p, 0) / (1 - p) * math.sign(value)
end

local function applyStickDeadzone(vector2: Vector2, maxDistance: number): Vector2
	if vector2.Magnitude < maxDistance then
		return Vector2.zero
	end

	local angle = math.atan2(vector2.Y, vector2.X)
	local v = math.abs(math.cos(angle) * maxDistance)
	local v2 = math.abs(math.sin(angle) * maxDistance)
	return Vector2.new(rescaleAxis(vector2.X, v), rescaleAxis(vector2.Y, v2)) -- inferred equivalent call
end

local function applyTriggerDeadzone(a: number, b: number)
	if a < b then
		return 0
	end

	return rescaleAxis(a, b) -- inferred equivalent call
end

return {
	applyStickDeadzone = applyStickDeadzone,
	applyTriggerDeadzone = applyTriggerDeadzone,
}