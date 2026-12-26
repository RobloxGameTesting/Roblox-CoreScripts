local function charAt(text: string, p: number): string -- 2 equivalent calls inferred from this helper
	return text:sub(p, p)
end

local function truncateTextToCursor(data): string
	local cursorPosition = data.CursorPosition
	if cursorPosition == -1 then
		return ""
	end

	local text = data.Text
	local product = data.TextSize * data.LineHeight

	local v = product / 1.4
	local ratio = data.AbsoluteSize.X / v

	local position = cursorPosition + ratio
	local start = string.find(text, "\n", cursorPosition) or math.huge
	local start2 = string.find(text, "[ \t\f\11]", cursorPosition) or math.huge
	local v2 = math.min(start - 1, start2, #text)
	local match = charAt(text, cursorPosition):match("\n") -- inferred equivalent call
		and (charAt(text, cursorPosition - 1):match("\n") or cursorPosition == 1) -- inferred equivalent call

	if match then
		v2 = cursorPosition - 1
	elseif v2 > position then
		v2 = cursorPosition
	end

	return utf8.char(utf8.codepoint(text, 1, v2))
end

return truncateTextToCursor