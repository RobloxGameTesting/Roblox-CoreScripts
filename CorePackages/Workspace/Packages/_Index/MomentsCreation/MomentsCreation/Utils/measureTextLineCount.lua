local TextService = game:GetService("TextService")

local function measureTextLineCount(text: string, x: number, fontSize: number, font, max: number): number
	if text == "" or x <= 0 then
		return 1
	end

	local vector2 = Vector2.new(x, math.huge)
	local y = TextService:GetTextSize("M", fontSize, font, vector2).Y
	if y <= 0 then
		return 1
	end

	local y2 = TextService:GetTextSize(text, fontSize, font, vector2).Y
	local value = math.ceil(y2 / y)
	return math.clamp(value, 1, max)
end

return measureTextLineCount