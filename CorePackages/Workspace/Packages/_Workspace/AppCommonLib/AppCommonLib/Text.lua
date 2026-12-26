local TextService = game:GetService("TextService")

local Text = {}

Text.PADDING = Vector2.new(2, 2)

function Text.GetTextBounds(text, font, fontSize, frameSize)
	return TextService:GetTextSize(text, fontSize, font, frameSize) + Text.PADDING
end

function Text.GetTextWidth(text, font, textSize)
	return Text.GetTextBounds(text, font, textSize, Vector2.new(10000, 10000)).X
end

function Text.GetTextHeight(text, font, fontSize, x)
	return Text.GetTextBounds(text, font, fontSize, Vector2.new(x, 10000)).Y
end

function Text.Truncate(text, font, textSize, x, value: string?)
	value = value or ""

	if Text.GetTextWidth(text, font, textSize) > x then
		local foundText = ""
		for _, last in utf8.graphemes(text) do
			local text2 = string.sub(text, 1, last) .. value
			if Text.GetTextWidth(text2, font, textSize) > x then
				return foundText
			end
			foundText = text2
		end
	else
		return text
	end

	return ""
end

function Text.TruncateTextLabel(self, value)
	self.Text = Text.Truncate(self.Text, self.Font, self.TextSize, self.AbsoluteSize.X, value)
end

function Text.Trim(text): string
	if type(text) ~= "string" then
		error(string.format("Text.Trim called on non-string type %s.", type(text)), 2)
	end
	return (text:gsub("^%s*(.-)%s*$", "%1"))
end

function Text.RightTrim(text): string
	if type(text) ~= "string" then
		error(string.format("Text.RightTrim called on non-string type %s.", type(text)), 2)
	end
	return (text:gsub("%s+$", ""))
end

function Text.LeftTrim(text): string
	if type(text) ~= "string" then
		error(string.format("Text.LeftTrim called on non-string type %s.", type(text)), 2)
	end
	return (text:gsub("^%s+", ""))
end

function Text.SpaceNormalize(text): string
	if type(text) ~= "string" then
		error(string.format("Text.SpaceNormalize called on non-string type %s.", type(text)), 2)
	end
	return (text:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""))
end

function Text.Split(text, pattern)
	if type(text) ~= "string" then
		error(string.format("Text.Split called on non-string type %s.", type(text)), 2)
	elseif type(pattern) ~= "string" then
		error(string.format("Text.Split called with a pattern that is non-string type %s.", type(pattern)), 2)
	elseif pattern == "" then
		error("Text.Split called with an empty pattern.", 2)
	end

	local texts = {}
	local v = 1

	while true do
		local start, finish = string.find(text, pattern, v, true)
		if not start or not finish then
			break
		end
		table.insert(texts, string.sub(text, v, start - 1))
		v = finish + 1
	end

	table.insert(texts, string.sub(text, v, string.len(text)))

	return texts
end

return Text