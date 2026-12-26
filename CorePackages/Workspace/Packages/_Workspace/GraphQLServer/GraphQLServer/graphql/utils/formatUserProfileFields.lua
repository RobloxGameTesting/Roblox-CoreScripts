local GraphQLServer = script:FindFirstAncestor("GraphQLServer")
local parent = GraphQLServer.Parent
local GraphqlToolsUtils = require(parent.GraphqlToolsUtils)
local LuauPolyfill = require(parent.LuauPolyfill)
local collectSubFields = GraphqlToolsUtils.collectSubFields
local UserProfileNestedFields = require(GraphQLServer.graphql.enums.UserProfileNestedFields)

return function(data, p)
	local fn = p or collectSubFields
	local result = fn(
		data.schema,
		data.fragments,
		data.variableValues,
		data.returnType,
		data.fieldNodes
	)

	local result2 = {}
	local function fn2(kind: string?) -- 2 equivalent calls inferred from this helper
		return kind == nil or kind == "id" or LuauPolyfill.String.endsWith(kind, "__typename")
	end

	for _, v in result do
		local entry = v[1]

		if UserProfileNestedFields[entry] then
			local result3 = fn(
				data.schema,
				data.fragments,
				data.variableValues,
				data.returnType,
				result[entry]
			)

			for _, v2 in result3 do
				local entry2 = v2[1]
				local text = `{entry}.{entry2}`
				if not fn2(text) then -- inferred equivalent call
					table.insert(result2, text)
				end
			end
		elseif not fn2(entry) then -- inferred equivalent call
			table.insert(result2, entry)
		end
	end

	return result2
end