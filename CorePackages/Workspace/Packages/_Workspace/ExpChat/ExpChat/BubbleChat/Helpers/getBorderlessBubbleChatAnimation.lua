local function getBorderlessBubbleChatAnimation(x: number)
	if x < 0.5 then
		local v = math.max(x, 0) / 0.5
		return {
			scale = if v < 0.6 then v * 1.2 / 0.6 else 1.2 - (v - 0.6) * 0.19999999999999996 / 0.4,
			yOffset = 0,
			transparency = 0,
			isComplete = false,
		}
	end
	if x < 2.9 then
		local sin = math.sin((x - 0.5) * 2 * math.pi * 1.25)
		return {
			scale = 1,
			yOffset = sin * -6,
			transparency = 0,
			isComplete = false,
		}
	end

	local clamped = math.min((x - 2.9) / 0.5, 1)
	local transparency = clamped * clamped
	return {
		scale = 1,
		yOffset = transparency * -24,
		transparency = transparency,
		isComplete = x >= 3.4,
	}
end

return getBorderlessBubbleChatAnimation