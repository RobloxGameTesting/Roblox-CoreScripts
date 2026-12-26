-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(list, start_idx: number?, end_idx: number?)
	if typeof(list) ~= "table" then
		error(string.format("Array.slice called on %s", typeof(list)))
	end
	local length = #list

	local start_idx_ = start_idx or 1

	local end_idx_ = if end_idx == nil or end_idx > length + 1 then length + 1 else end_idx

	if start_idx_ > length + 1 then
		return {}
	end

	local slice = {}

	if start_idx_ < 1 then
		start_idx_ = math.max(length - math.abs(start_idx_), 1)
	end
	if end_idx_ < 1 then
		end_idx_ = math.max(length - math.abs(end_idx_), 1)
	end

	local idx = start_idx_
	local i = 1
	while end_idx_ > idx do
		slice[i] = list[idx]
		idx += 1
		i += 1
	end

	return slice
end