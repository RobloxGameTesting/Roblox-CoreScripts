local function truncateToMaxLength(text: string, p: number): string
	local clamped = math.max(0, math.floor(p))
	local result = utf8.len(text)
	if result == nil then
		return if clamped < #text then string.sub(text, 1, clamped) else text
	end
	if clamped >= result then
		return text
	end
	local result2 = utf8.offset(text, clamped + 1)
	return string.sub(text, 1, result2 - 1)
end

return truncateToMaxLength