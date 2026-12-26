local parent = script:FindFirstAncestor("ApolloLocalState").Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local function mergeArrays(_, options, options2)
	options = options or {}
	options2 = options2 or {}
	if #options2 == 0 then
		return options
	end
	if #options == 0 then
		return options2
	end

	return Array.concat(table.clone(options), options2)
end

return mergeArrays