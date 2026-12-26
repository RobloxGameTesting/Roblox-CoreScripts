local parent = script:FindFirstAncestor("GraphQLServer").Parent
local GraphQL = require(parent.GraphQL)
local LuauPolyfill = require(parent.LuauPolyfill)

local function getFieldResolver(p, byName)
	if
		not p
		or not p.parentType
		or not p.fieldName
		or type(p.parentType.name) ~= "string"
		or type(byName[p.parentType.name]) ~= "table"
		or type(byName[p.parentType.name][p.fieldName]) ~= "function"
	then
		return GraphQL.defaultFieldResolver
	end

	return byName[p.parentType.name][p.fieldName]
end

local function buildFieldResolver(p)
	return function(p2, p3, p4, p5)
		local fieldResolver = getFieldResolver(p5, p)
		return fieldResolver(p2, p3, p4, p5)
	end
end

return buildFieldResolver