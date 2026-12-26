-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

return setmetatable(
	{ __NULL_IDENTIFIER__ = "__GRAPHQL_NULL_OBJECT__" },
	{
		__newindex = function(self, key, value)
			local message = ("%q (%s) is not a valid member of %s"):format(
				tostring(key),
				typeof(key),
				"null"
			)

			error(message, 2)
		end,
		__metatable = false,
		__tostring = function(): string
			return "null"
		end,
	}
)