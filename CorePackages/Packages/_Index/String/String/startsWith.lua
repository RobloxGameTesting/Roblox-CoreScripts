-- 1 of 1 functions is the same as in String 1.2.3 (Roblox/luau-polyfill, MIT) and takes its names from there

local function startsWith(value: string, substring: string, position: number?): boolean
	if string.len(substring) == 0 then
		return true
	end

	local position_ = if position == nil or position < 1 then 1 else position

	if string.len(value) < position_ then
		return false
	end
	return value:find(substring, position_, true) == position_
end

return startsWith