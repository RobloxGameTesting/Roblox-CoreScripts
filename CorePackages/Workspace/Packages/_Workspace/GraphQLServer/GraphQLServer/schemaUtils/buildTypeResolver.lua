local parent = script:FindFirstAncestor("GraphQLServer").Parent
local GraphQL = require(parent.GraphQL)
local LuauPolyfill = require(parent.LuauPolyfill)

local function buildTypeResolver(byName)
	return function(p, p2, p3, p4)
		local entry = byName[p4.name]
		if type(entry) == "table" and type(entry.__resolveType) == "function" then
			return entry.__resolveType(p, p2, p3, p4)
		end
		return p4.name
	end
end

return buildTypeResolver