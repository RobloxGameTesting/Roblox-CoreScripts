-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Object = script.Parent
local Packages = Object.Parent.Parent

local ES7Types = require(Packages.ES7Types)

return function(value)
	assert(value ~= nil, "cannot get entries from a nil value")
	local valueType = typeof(value)

	local entries = {}
	if valueType == "table" then
		for key, keyValue in pairs(value) do
			table.insert(entries, { key, keyValue })
		end
	elseif valueType == "string" then
		for i = 1, string.len(value) do
			entries[i] = { tostring(i), string.sub(value, i, i) }
		end
	end

	return entries
end