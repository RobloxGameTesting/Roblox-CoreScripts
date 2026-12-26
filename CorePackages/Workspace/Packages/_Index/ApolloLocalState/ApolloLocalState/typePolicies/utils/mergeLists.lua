local parent = script:FindFirstAncestor("ApolloLocalState").Parent
local Array = require(parent.LuauPolyfill).Array

return function(options, options2)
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