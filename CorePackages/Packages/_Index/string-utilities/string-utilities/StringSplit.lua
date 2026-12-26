local function StringSplit(text, pattern, depth)
	if #text == 0 then
		if string.find(text, pattern) then
			return {}
		end
		return { "" }
	end

	if not depth then
		depth = -1
	end
	if depth == 1 then
		return { text }
	end
	if not pattern then
		pattern = "%s+"
	end
	local start, finish = string.find(text, pattern)
	if not start then
		return { text }
	end

	if finish < 1 then
		start, finish = string.find(string.sub(text, 2), pattern)
		start += 1
		finish += 1
	end
	local text2 = string.sub(text, 1, start - 1)
	local text3 = string.sub(text, finish + 1)

	if #text3 == 0 and start <= finish then
		return { text2, text3 }
	end
	local stringSplit = StringSplit(text3, pattern, depth - 1)
	table.insert(stringSplit, 1, text2)
	return stringSplit
end

return StringSplit