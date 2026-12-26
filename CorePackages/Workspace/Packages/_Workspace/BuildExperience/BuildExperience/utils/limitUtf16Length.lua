local function limitUtf16Length(text: string, p: number): string
	if p >= #text then
		return text
	end
	local sum = 0
	for i, v in utf8.codes(text) do
		sum += v > 65535 and 2 or 1
		if sum > p then
			return string.sub(text, 1, i - 1)
		end
	end
	return text
end

return limitUtf16Length