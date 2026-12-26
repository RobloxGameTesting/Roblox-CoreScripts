local textBoundsRoundUp = game:GetEngineFeature("TextBoundsRoundUp")

local TextService = game:GetService("TextService")

local Text = {}

Text._TEMP_PATCHED_PADDING = Vector2.new(0, 0)

if not textBoundsRoundUp then
	Text._TEMP_PATCHED_PADDING = Vector2.new(2, 2)
end

function Text.GetTextBounds(text, font, fontSize, frameSize)
	return TextService:GetTextSize(text, fontSize, font, frameSize) + Text._TEMP_PATCHED_PADDING
end

function Text.GetTextWidth(text, font, fontSize)
	return Text.GetTextBounds(text, font, fontSize, Vector2.new(10000, 10000)).X
end

function Text.GetTextHeight(text, font, fontSize, x)
	return Text.GetTextBounds(text, font, fontSize, Vector2.new(x, 10000)).Y
end

return Text