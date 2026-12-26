-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(array, start: number, deleteCount: number?, ...)
	if start > #array then
		local varargCount = select("#", ...)
		for i = 1, varargCount do
			local toInsert = select(i, ...)
			table.insert(array, toInsert)
		end
		return {}
	end
	local length = #array

	if start < 1 then
		start = math.max(length - math.abs(start), 1)
	end

	local deletedItems = {}

	local deleteCount_ = deleteCount or length
	if deleteCount_ > 0 then
		local lastIndex = math.min(length, start + math.max(0, deleteCount_ - 1))

		for i = start, lastIndex do
			local deleted = table.remove(array, start)
			table.insert(deletedItems, deleted)
		end
	end

	local varargCount = select("#", ...)

	for i = varargCount, 1, -1 do
		local toInsert = select(i, ...)
		table.insert(array, start, toInsert)
	end

	return deletedItems
end