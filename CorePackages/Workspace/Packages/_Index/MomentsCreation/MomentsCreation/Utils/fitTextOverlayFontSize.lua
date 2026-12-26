local TextService = game:GetService("TextService")

local function wrappedHeight(text: string, fontSize: number, font, x: number) -- 2 equivalent calls inferred from this helper
	return TextService:GetTextSize(text, fontSize, font, Vector2.new(x, 1_000_000)).Y
end

local function fitTextOverlayFontSize(text: string, font, fontSize: number, x: number, p: number, p2: number)
	if text == "" or x <= 0 or p <= 0 or fontSize <= p2 then
		return fontSize
	elseif wrappedHeight(text, fontSize, font, x) <= p then -- inferred equivalent call
		return fontSize
	end

	local v = p2
	local currentFontSize = fontSize
	for _ = 1, 8 do
		local midpoint = (v + currentFontSize) / 2
		if wrappedHeight(text, midpoint, font, x) <= p then -- inferred equivalent call
			v = midpoint
		else
			currentFontSize = midpoint
		end
	end
	return v
end

return fitTextOverlayFontSize