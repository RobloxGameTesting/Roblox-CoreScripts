local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object

local function buildRootValue(options)
	local query = options.Query or {}
	local mutation = options.Mutation or {}
	local rootValue = Object.assign({}, query, mutation)
	return rootValue
end

return buildRootValue