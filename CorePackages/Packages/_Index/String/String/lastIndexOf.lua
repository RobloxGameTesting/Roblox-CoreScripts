-- 1 of 1 functions is the same as in String 1.2.3 (Roblox/luau-polyfill, MIT) and takes its names from there

local function lastIndexOf(str: string, searchValue: string, fromIndex: number?)
	local strLength = string.len(str)
	local calculatedFromIndex = fromIndex or strLength

	if fromIndex and fromIndex < 1 then
		calculatedFromIndex = 1
	end
	if fromIndex and strLength < fromIndex then
		calculatedFromIndex = strLength
	end
	if searchValue == "" then
		return calculatedFromIndex
	end

	local foundStartIndex

	local foundEndIndex = 0
	local lastFoundStartIndex
	repeat
		lastFoundStartIndex = foundStartIndex

		foundStartIndex, foundEndIndex = string.find(str, searchValue, foundEndIndex + 1, true)
	until foundStartIndex == nil or calculatedFromIndex < foundStartIndex

	if lastFoundStartIndex == nil then
		return -1
	end

	return lastFoundStartIndex
end

return lastIndexOf