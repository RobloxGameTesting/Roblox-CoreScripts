local function getWidth(y: number): number -- 1 equivalent call inferred from this helper
	return y * (188 / 285)
end

local function getSize(vector2: Vector2, flag: boolean): Vector2
	local y = math.min(math.round(vector2.Y * 0.7), 285)
	local width = getWidth(y) -- inferred equivalent call
	if not flag then
		y *= 26 / 57
	end

	return Vector2.new(width, y)
end

return { getSize = getSize }