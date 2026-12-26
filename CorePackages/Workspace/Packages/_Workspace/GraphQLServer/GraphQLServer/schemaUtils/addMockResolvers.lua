local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object

local function addMockResolvers(a, b)
	local mockResolvers = Object.assign({}, a, b)
	local query = Object.assign({}, a.Query or {}, b.Query or {})
	local mutation = Object.assign({}, a.Mutation or {}, b.Mutation or {})

	Object.assign(mockResolvers, {
		Query = query,
		Mutation = mutation,
	})

	return mockResolvers
end

return addMockResolvers